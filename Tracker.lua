local _, CD = ...

CD.Tracker = {}
local Tracker = CD.Tracker
local Core = CD.Core
local Travel = CD.Travel

-- =========================================================================
-- LIVE RUNTIME STATE (Zero CLEU; 1.0s lightweight ticker)
-- =========================================================================
local activeFlight = nil       -- { origin, dest, key, startTime, estSec, calibrated }
local pendingTaxiDest = nil    -- { origin, dest, setAt }
local wasOnTaxi = false

local lastXP = 0
local lastXPMax = 1
local lastLevel = 1
local lastMoney = 0
local lastCombatOrLootAt = 0
local stationarySec = 0
local lastZoneSeen = nil
local lastZoneChangedAt = 0

-- Rolling 15-minute XP events for responsive live XP/hr
local xpEvents = {}            -- { { t = GetTime(), xp = delta, isKill = bool } }
local recentKillXP = {}        -- last 25 kill XP values for Kills-to-Ding

-- Live session (auto-running background pace + explicit named Start/Stop sessions)
local bgPace = {
    startedAt = nil,
    activeSec = 0,
    transitSec = 0,
    townSec = 0,
    xp = 0,
    kills = 0,
    lootCopper = 0,
    coinCopper = 0,
}

local activeSession = nil      -- Explicit Start/Stop Chronometry session (saved to ChronometryDB.sessions)

-- Vendor/AH/Mail window state so we don't miscount AH/merchant gold transfers as grind loot
local function isAtMoneyVendorUI()
    if MerchantFrame and MerchantFrame:IsShown() then return true end
    if AuctionHouseFrame and AuctionHouseFrame:IsShown() then return true end
    if MailFrame and MailFrame:IsShown() then return true end
    if BankFrame and BankFrame:IsShown() then return true end
    if TradeFrame and TradeFrame:IsShown() then return true end
    return false
end

local function ensureZoneRec(zone)
    if not CD.db or type(CD.db.zoneTime) ~= "table" or not zone or zone == "" or zone == "Azeroth" then
        return nil
    end
    local r = CD.db.zoneTime[zone]
    if type(r) ~= "table" then
        r = { total = 0, active = 0, transit = 0, town = 0, xp = 0, kills = 0 }
        CD.db.zoneTime[zone] = r
    end
    return r
end

-- =========================================================================
-- 1. FLIGHT PATH TIMING & LIVE ETA ENGINE
-- =========================================================================
local function cleanTaxiName(raw)
    if type(raw) ~= "string" then return "" end
    local short = raw:match("^([^,]+)") or raw
    return short:match("^%s*(.-)%s*$") or ""
end

local function estimateFlightDuration(originName, destName)
    if not originName or originName == "" or not destName or destName == "" then
        return nil, false
    end
    local k1 = Core.NormKey(originName) .. ">" .. Core.NormKey(destName)
    local rec = CD.db and CD.db.flightTimes and CD.db.flightTimes[k1]
    if type(rec) == "table" and (rec.sec or 0) > 5 then
        return math.floor(rec.sec + 0.5), true
    end
    local k2 = Core.NormKey(destName) .. ">" .. Core.NormKey(originName)
    local rec2 = CD.db and CD.db.flightTimes and CD.db.flightTimes[k2]
    if type(rec2) == "table" and (rec2.sec or 0) > 5 then
        return math.floor(rec2.sec + 0.5), true
    end
    -- Fallback to Dijkstra graph estimate
    local fac = Core.GetPlayerFaction()
    local hA = Travel.ResolveHub(originName, fac)
    local hB = Travel.ResolveHub(destName, fac)
    if hA and hB and hA ~= hB then
        local path = Travel.ComputeShortestPath(hA, hB, fac)
        if path and path.totalSec > 0 then
            return path.totalSec, false
        end
    end
    return nil, false
end

local function onTakeTaxiNode(slot)
    if not slot or not TaxiNodeName then return end
    local destRaw = Core.SafeCall(TaxiNodeName, slot)
    local dest = cleanTaxiName(destRaw)
    if dest == "" then return end

    local origin = ""
    if NumTaxiNodes and TaxiNodeGetType then
        local n = Core.SafeCall(NumTaxiNodes) or 0
        for i = 1, n do
            if Core.SafeCall(TaxiNodeGetType, i) == "CURRENT" then
                origin = cleanTaxiName(Core.SafeCall(TaxiNodeName, i))
                break
            end
        end
    end
    if origin == "" then
        local sub = Core.GetCurrentSubZone()
        origin = (sub ~= "") and sub or Core.GetCurrentZone()
    end

    pendingTaxiDest = {
        origin = origin,
        dest = dest,
        setAt = GetTime(),
    }
end

if hooksecurefunc and type(_G.TakeTaxiNode) == "function" then
    pcall(hooksecurefunc, "TakeTaxiNode", onTakeTaxiNode)
end

local function startActiveFlight()
    local now = GetTime()
    local origin, dest = "", ""
    if pendingTaxiDest and (now - pendingTaxiDest.setAt) <= 12 then
        origin = pendingTaxiDest.origin
        dest = pendingTaxiDest.dest
    else
        local sub = Core.GetCurrentSubZone()
        origin = (sub ~= "") and sub or Core.GetCurrentZone()
        dest = "Destination"
    end
    pendingTaxiDest = nil

    local estSec, isCal = estimateFlightDuration(origin, dest)
    local key = (origin ~= "" and dest ~= "" and dest ~= "Destination")
        and (Core.NormKey(origin) .. ">" .. Core.NormKey(dest)) or nil

    activeFlight = {
        origin = origin,
        dest = dest,
        key = key,
        startTime = now,
        estSec = estSec,
        calibrated = isCal,
    }
    CD.Notify("FLIGHT_STATE", activeFlight)
end

local function finishActiveFlight()
    local fl = activeFlight
    activeFlight = nil
    if fl and fl.startTime then
        local elapsed = math.floor((GetTime() - fl.startTime) + 0.5)
        if elapsed >= 8 and fl.key and CD.db and type(CD.db.flightTimes) == "table" then
            local prev = CD.db.flightTimes[fl.key]
            if type(prev) == "table" and (prev.n or 0) > 0 then
                local n = prev.n + 1
                -- Smooth rolling average (recent flights weighted slightly higher)
                local avg = math.floor(((prev.sec * 0.65) + (elapsed * 0.35)) + 0.5)
                prev.sec = avg
                prev.n = n
                prev.last = time()
                prev.origin = fl.origin
                prev.dest = fl.dest
            else
                CD.db.flightTimes[fl.key] = {
                    sec = elapsed,
                    n = 1,
                    last = time(),
                    origin = fl.origin,
                    dest = fl.dest,
                }
            end
            print(string.format("|cff34d399[Chronometry]|r Flight calibrated: |cffffffff%s -> %s|r in |cff34d399%s|r",
                fl.origin, fl.dest, Core.FormatDuration(elapsed)))
        end
    end
    CD.Notify("FLIGHT_STATE", nil)
    CD.Notify("DATA_UPDATED")
end

function Tracker.GetActiveFlight()
    if not activeFlight then return nil end
    local elapsed = math.max(0, GetTime() - activeFlight.startTime)
    local est = activeFlight.estSec
    local rem = (est and est > 0) and math.max(0, est - elapsed) or nil
    local pct = (est and est > 0) and math.min(1, elapsed / est) or nil
    return {
        origin = activeFlight.origin,
        dest = activeFlight.dest,
        elapsed = elapsed,
        estSec = est,
        remaining = rem,
        pct = pct,
        calibrated = activeFlight.calibrated,
    }
end

-- =========================================================================
-- 1B. PER-CHARACTER DISCOVERED FLIGHT MASTER MEMORY (TAXIMAP_OPENED)
-- =========================================================================
local function scanDiscoveredFlightMasters()
    if not CD.db or not CD.charKey or not NumTaxiNodes or not TaxiNodeName or not TaxiNodeGetType then return end
    if type(CD.db.discoveredFPs) ~= "table" then CD.db.discoveredFPs = {} end
    local rec = CD.db.discoveredFPs[CD.charKey]
    if type(rec) ~= "table" then
        rec = {}
        CD.db.discoveredFPs[CD.charKey] = rec
    end
    local n = Core.SafeCall(NumTaxiNodes) or 0
    if n <= 0 then return end
    local fac = Core.GetPlayerFaction()
    local added = 0
    local totalNow = 0
    for i = 1, n do
        local nType = Core.SafeCall(TaxiNodeGetType, i)
        if nType == "CURRENT" or nType == "REACHABLE" or nType == "DISTANT" then
            local raw = Core.SafeCall(TaxiNodeName, i)
            local clean = cleanTaxiName(raw)
            local hub = Travel.ResolveHub(clean, fac) or Travel.ResolveHub(raw, fac)
            if hub then
                if not rec[hub] then
                    rec[hub] = true
                    added = added + 1
                end
            end
        end
    end
    for _ in pairs(rec) do totalNow = totalNow + 1 end
    if added > 0 then
        local _, charName = Core.GetPlayerKey()
        print(string.format("|cff34d399[Chronometry]|r Learned %d Flight Master%s for |cffffffff%s|r (%d unlocked).",
            added, added == 1 and "" or "s", charName, totalNow))
        CD.Notify("DATA_UPDATED")
    end
end

-- =========================================================================
-- 2. SELF-CALIBRATING BOAT / TRAM / ZEPPELIN CYCLE CLOCK
-- =========================================================================
function Tracker.MarkBoatDocked(routeID)
    if not CD.db or type(CD.db.boatCycles) ~= "table" or not routeID then return nil end
    local route = nil
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.id == routeID then route = r; break end
    end
    if not route then return nil end

    local now = time()
    local rec = CD.db.boatCycles[routeID]
    if type(rec) ~= "table" then
        rec = { lastDock = now, cycle = route.defaultCycle, n = 1 }
        CD.db.boatCycles[routeID] = rec
    else
        local delta = now - (rec.lastDock or 0)
        -- If observed between 60% and 140% of expected cycle, refine the cycle length!
        if delta >= (route.defaultCycle * 0.60) and delta <= (route.defaultCycle * 1.40) then
            rec.cycle = math.floor(((rec.cycle * 0.6) + (delta * 0.4)) + 0.5)
        end
        rec.lastDock = now
        rec.n = (rec.n or 0) + 1
    end
    print(string.format("|cff34d399[Chronometry]|r Boat timer calibrated: |cffffffff%s|r (cycle ~%s)",
        route.name, Core.FormatDuration(rec.cycle, true)))
    CD.Notify("DATA_UPDATED")
    return rec
end

function Tracker.MarkNearestBoatDocked(query)
    local curZone = Core.GetCurrentZone()
    local curSub = Core.GetCurrentSubZone()
    local qNorm = Core.NormKey(query or "")
    local fac = Core.GetPlayerFaction()
    local facCode = (fac == "Horde") and "H" or "A"

    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if qNorm ~= "" and Core.NormKey(r.name):find(qNorm, 1, true) then
            return Tracker.MarkBoatDocked(r.id)
        end
    end
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.fac == "N" or r.fac == facCode then
            for _, sub in ipairs(r.dockSubs or {}) do
                if Core.NormKey(curSub) == Core.NormKey(sub) then
                    return Tracker.MarkBoatDocked(r.id)
                end
            end
        end
    end
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.fac == "N" or r.fac == facCode then
            for _, zn in ipairs(r.dockZones or {}) do
                if Core.NormKey(curZone) == Core.NormKey(zn) then
                    return Tracker.MarkBoatDocked(r.id)
                end
            end
        end
    end
    print("|cff34d399[Chronometry]|r Not at a known dock. Stand at Menethil/Theramore/Auberdine/Booty Bay/Ratchet or pass a name (e.g. /chron boat theramore).")
    return nil
end

function Tracker.GetBoatCountdown(routeID)
    local route = nil
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.id == routeID then route = r; break end
    end
    if not route then return nil end
    local rec = CD.db and CD.db.boatCycles and CD.db.boatCycles[routeID]
    if type(rec) ~= "table" or not rec.lastDock then
        return { route = route, calibrated = false, cycle = route.defaultCycle, etaSec = nil }
    end
    local cycle = math.max(60, tonumber(rec.cycle) or route.defaultCycle)
    local elapsed = math.max(0, time() - rec.lastDock)
    local mod = elapsed % cycle
    local eta = cycle - mod
    if eta >= cycle then eta = 0 end
    return {
        route = route,
        calibrated = true,
        cycle = cycle,
        etaSec = eta,
        atDock = (mod <= 25),
        lastDock = rec.lastDock,
        n = rec.n or 1,
    }
end

-- Returns Boat / Zeppelin / Tram routes serving the player's current dock subzone (for live Dock Countdown Pill)
function Tracker.GetActiveDockRoutes()
    local curSub = Core.NormKey(Core.GetCurrentSubZone() or "")
    local curZone = Core.NormKey(Core.GetCurrentZone() or "")
    if curSub == "" and curZone ~= "deeprun tram" then return {} end
    local fac = Core.GetPlayerFaction()
    local facCode = (fac == "Horde") and "H" or "A"
    local out = {}
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.fac == "N" or r.fac == facCode then
            local matched = false
            for _, sub in ipairs(r.dockSubs or {}) do
                if curSub ~= "" and curSub == Core.NormKey(sub) then
                    matched = true
                    break
                end
            end
            if (not matched) and r.kind == "TRAM" and curZone == "deeprun tram" then
                matched = true
            end
            if matched then
                table.insert(out, Tracker.GetBoatCountdown(r.id))
            end
        end
    end
    return out
end

local function checkAutoBoatCrossing(prevZone, newZone)
    if not prevZone or not newZone or prevZone == newZone then return end
    local pN = Core.NormKey(prevZone)
    local nN = Core.NormKey(newZone)
    for _, r in ipairs(Travel.BOAT_ROUTES) do
        if r.kind == "BOAT" or r.kind == "ZEP" then
            local z1 = Core.NormKey(r.dockZones[1] or "")
            local z2 = Core.NormKey(r.dockZones[2] or "")
            if (pN == z1 and nN == z2) or (pN == z2 and nN == z1) then
                -- Just arrived across the water — calibrate arrival timestamp!
                Tracker.MarkBoatDocked(r.id)
                return
            end
        end
    end
end

-- =========================================================================
-- 3. CHRONOMETRY EFFICIENCY SESSIONS (XP/hr + AzMet Projected G/hr + Tempo Split)
-- =========================================================================
function Tracker.IsSessionActive()
    return activeSession ~= nil
end

function Tracker.StartSession(label)
    if activeSession then
        print("|cff34d399[Chronometry]|r Session already running in " .. tostring(activeSession.zone) .. ". Use /chron stop to save it.")
        return activeSession
    end
    if not Core.IsBreakerOn("trackTempo") then
        print("|cff34d399[Chronometry]|r Tempo & Session Tracking is |cff94a3b8OFF|r. Turn it on in /chron breakers to record sessions.")
        return nil
    end
    local _, charName = Core.GetPlayerKey()
    activeSession = {
        startedAt = time(),
        startTime = GetTime(),
        zone = (type(label) == "string" and label ~= "") and label or Core.GetCurrentZone(),
        startLevel = Core.GetPlayerLevel(),
        char = charName,
        activeSec = 0,
        transitSec = 0,
        townSec = 0,
        xp = 0,
        kills = 0,
        lootCopper = 0,
        coinCopper = 0,
        itemsCount = 0,
    }
    print("|cff34d399[Chronometry]|r Session STARTED in |cffffffff" .. activeSession.zone .. "|r (tracking XP/hr, Projected G/hr & Active/Transit/Town tempo).")
    CD.Notify("SESSION_CHANGED")
    return activeSession
end

function Tracker.StopSession()
    if not activeSession then
        print("|cff34d399[Chronometry]|r No active Chronometry session to stop.")
        return nil
    end
    local s = activeSession
    activeSession = nil

    local dur = math.max(1, math.floor((GetTime() - s.startTime) + 0.5))
    local totCopper = (s.lootCopper or 0) + (s.coinCopper or 0)
    local xpHr = (dur >= 15) and math.floor((s.xp / (dur / 3600)) + 0.5) or 0
    local gph = (dur >= 15) and math.floor((totCopper / (dur / 3600)) + 0.5) or 0
    local totTracked = math.max(1, (s.activeSec or 0) + (s.transitSec or 0) + (s.townSec or 0))
    local actPct = math.floor(((s.activeSec or 0) / totTracked) * 100 + 0.5)
    local trnPct = math.floor(((s.transitSec or 0) / totTracked) * 100 + 0.5)
    local twnPct = math.max(0, 100 - actPct - trnPct)

    local saved = {
        id = string.format("%d:%s", s.startedAt, Core.NormKey(s.zone)),
        t = time(),
        zone = s.zone,
        char = s.char,
        level = s.startLevel,
        dur = dur,
        xp = s.xp,
        xpHr = xpHr,
        kills = s.kills,
        lootCopper = totCopper,
        gph = gph,
        activeSec = s.activeSec,
        transitSec = s.transitSec,
        townSec = s.townSec,
        activePct = actPct,
        transitPct = trnPct,
        townPct = twnPct,
    }

    if CD.db and type(CD.db.sessions) == "table" and dur >= 20 then
        table.insert(CD.db.sessions, saved)
        while #CD.db.sessions > 150 do
            table.remove(CD.db.sessions, 1)
        end
        print(string.format("|cff34d399[Chronometry]|r Session saved (%s · %s): |cff38bdf8%s XP/hr|r · |cffffd700%s/hr|r · %d%% Active (%d kills)",
            saved.zone, Core.FormatDuration(dur, true), Core.FormatXP(xpHr), Core.FormatGold(gph, true), actPct, saved.kills))
    else
        print("|cff34d399[Chronometry]|r Session stopped (under 20s — not saved).")
    end

    CD.Notify("SESSION_CHANGED")
    CD.Notify("DATA_UPDATED")
    return saved
end

-- Live snapshot of current pace (uses activeSession if running, otherwise background session since login)
function Tracker.GetLiveStats()
    local src = activeSession or bgPace
    local now = GetTime()
    local dur = src.startedAt and math.max(1, now - (src.startTime or src.startedAt)) or 1
    if not activeSession then
        dur = math.max(1, (bgPace.activeSec + bgPace.transitSec + bgPace.townSec))
    end

    -- Rolling 15-minute XP/hr
    local cutoff = now - 900
    local rollXP = 0
    local oldestT = now
    local kept = {}
    for _, ev in ipairs(xpEvents) do
        if ev.t >= cutoff then
            rollXP = rollXP + ev.xp
            if ev.t < oldestT then oldestT = ev.t end
            table.insert(kept, ev)
        end
    end
    xpEvents = kept
    local rollSpan = math.max(60, math.min(900, now - oldestT))
    local rollingXPHr = (rollXP > 0) and math.floor((rollXP / (rollSpan / 3600)) + 0.5) or 0

    local sessXPHr = (dur >= 15 and (src.xp or 0) > 0) and math.floor((src.xp / (dur / 3600)) + 0.5) or 0
    local effXPHr = (activeSession and sessXPHr > 0) and sessXPHr or ((rollingXPHr > 0) and rollingXPHr or sessXPHr)

    local totCopper = (src.lootCopper or 0) + (src.coinCopper or 0)
    local gph = (dur >= 15 and totCopper > 0) and math.floor((totCopper / (dur / 3600)) + 0.5) or 0

    local curXP = Core.SafeCall(UnitXP, "player") or 0
    local maxXP = math.max(1, Core.SafeCall(UnitXPMax, "player") or 1)
    local remXP = math.max(0, maxXP - curXP)
    local dingSec = (effXPHr > 0) and math.floor((remXP / effXPHr) * 3600 + 0.5) or nil

    local avgKillXP = 0
    if #recentKillXP > 0 then
        local sum = 0
        for _, v in ipairs(recentKillXP) do sum = sum + v end
        avgKillXP = math.floor((sum / #recentKillXP) + 0.5)
    end
    local killsToDing = (avgKillXP > 0) and math.ceil(remXP / avgKillXP) or nil

    local restedXP = Core.SafeCall(GetXPExhaustion) or 0
    local restedBars = (maxXP > 0) and ((restedXP / maxXP) * 20) or 0

    local totT = math.max(1, (src.activeSec or 0) + (src.transitSec or 0) + (src.townSec or 0))
    local actPct = math.floor(((src.activeSec or 0) / totT) * 100 + 0.5)
    local trnPct = math.floor(((src.transitSec or 0) / totT) * 100 + 0.5)
    local twnPct = math.max(0, 100 - actPct - trnPct)

    return {
        isExplicit = activeSession ~= nil,
        zone = (activeSession and activeSession.zone) or Core.GetCurrentZone(),
        dur = dur,
        xp = src.xp or 0,
        xpHr = effXPHr,
        rollingXPHr = rollingXPHr,
        kills = src.kills or 0,
        killsHr = (dur >= 30 and (src.kills or 0) > 0) and math.floor((src.kills / (dur / 3600)) + 0.5) or 0,
        avgKillXP = avgKillXP,
        killsToDing = killsToDing,
        curXP = curXP,
        maxXP = maxXP,
        remXP = remXP,
        xpPct = (curXP / maxXP) * 100,
        dingSec = dingSec,
        restedXP = restedXP,
        restedBars = restedBars,
        lootCopper = totCopper,
        gph = gph,
        activeSec = src.activeSec or 0,
        transitSec = src.transitSec or 0,
        townSec = src.townSec or 0,
        activePct = actPct,
        transitPct = trnPct,
        townPct = twnPct,
    }
end

-- =========================================================================
-- 4. 1-SECOND TEMPO & FLIGHT TICKER
-- =========================================================================
local function onOneSecondTick()
    if not CD.db then return end
    local now = GetTime()

    -- Flight state transition check
    local onTaxi = (Core.SafeCall(UnitOnTaxi, "player") == true)
    if onTaxi and not wasOnTaxi then
        startActiveFlight()
    elseif (not onTaxi) and wasOnTaxi then
        finishActiveFlight()
    end
    wasOnTaxi = onTaxi
    if onTaxi and activeFlight then
        CD.Notify("FLIGHT_TICK", Tracker.GetActiveFlight())
    end

    -- Tempo & Session Tracking breaker OFF: no Active/Transit/Town, zone-time or level-time accumulation
    if not Core.IsBreakerOn("trackTempo") then return end
    if CD.Questing then CD.Questing.Tick() end

    -- Classify this second into ACTIVE / TRANSIT / TOWN
    local inCombat = (Core.SafeCall(UnitAffectingCombat, "player") == true)
    if inCombat then
        lastCombatOrLootAt = now
    end
    local speed = Core.SafeCall(GetUnitSpeed, "player") or 0
    if speed > 0 then
        stationarySec = 0
    else
        stationarySec = stationarySec + 1
    end

    local resting = (Core.SafeCall(IsResting) == true)
    local mounted = (Core.SafeCall(IsMounted) == true)
    local curZone = Core.GetCurrentZone()
    local recentlyActive = ((now - lastCombatOrLootAt) <= 25)

    local bucket = "ACTIVE"
    if onTaxi or curZone == "Deeprun Tram" then
        bucket = "TRANSIT"
    elseif resting and not inCombat then
        bucket = "TOWN"
    elseif inCombat or recentlyActive then
        bucket = "ACTIVE"
    elseif mounted and speed > 0 then
        bucket = "TRANSIT"
    elseif stationarySec >= 20 then
        bucket = "TOWN"
    else
        bucket = "TRANSIT"
    end

    local function applyTick(tbl)
        if bucket == "ACTIVE" then tbl.activeSec = (tbl.activeSec or 0) + 1
        elseif bucket == "TRANSIT" then tbl.transitSec = (tbl.transitSec or 0) + 1
        else tbl.townSec = (tbl.townSec or 0) + 1 end
    end

    if not bgPace.startedAt then
        bgPace.startedAt = time()
        bgPace.startTime = now
    end
    applyTick(bgPace)
    if activeSession then
        applyTick(activeSession)
    end

    -- Accumulate permanent per-zone time
    local zr = ensureZoneRec(curZone)
    if zr then
        zr.total = (zr.total or 0) + 1
        if bucket == "ACTIVE" then zr.active = (zr.active or 0) + 1
        elseif bucket == "TRANSIT" then zr.transit = (zr.transit or 0) + 1
        else zr.town = (zr.town or 0) + 1 end
    end

    -- Accumulate active seconds at current character level
    local cs = CD.db.charState and CD.db.charState[CD.charKey]
    if type(cs) == "table" and bucket == "ACTIVE" then
        cs.levelActiveSec = (cs.levelActiveSec or 0) + 1
    end
end

-- =========================================================================
-- 5. EVENT WATCHER (Zero CLEU; pcall-guarded event registration)
-- =========================================================================
local evFrame = CreateFrame("Frame")
local function safeRegEv(ev)
    pcall(evFrame.RegisterEvent, evFrame, ev)
end
safeRegEv("PLAYER_ENTERING_WORLD")
safeRegEv("ZONE_CHANGED_NEW_AREA")
safeRegEv("PLAYER_XP_UPDATE")
safeRegEv("PLAYER_LEVEL_UP")
safeRegEv("CHAT_MSG_COMBAT_XP_GAIN")
safeRegEv("CHAT_MSG_LOOT")
safeRegEv("PLAYER_MONEY")
safeRegEv("TAXIMAP_OPENED")
safeRegEv("USER_WAYPOINT_UPDATED")

local ticker = nil

evFrame:SetScript("OnEvent", function(_, event, arg1)
    if not CD.db then return end

    if event == "TAXIMAP_OPENED" then
        -- Auto-Learn Flight Paths breaker
        if Core.IsBreakerOn("learnFlightPaths") then
            C_Timer.After(0.15, scanDiscoveredFlightMasters)
        end
        return
    elseif event == "USER_WAYPOINT_UPDATED" then
        -- Map Pin Auto-Routing breaker (OFF: no auto re-route on Ctrl+Click pin changes)
        if Core.IsBreakerOn("mapPinRouting") then
            CD.Notify("WAYPOINT_UPDATED")
        end
        return
    end

    local tempoOn = Core.IsBreakerOn("trackTempo")

    if event == "PLAYER_ENTERING_WORLD" then
        lastXP = Core.SafeCall(UnitXP, "player") or 0
        lastXPMax = math.max(1, Core.SafeCall(UnitXPMax, "player") or 1)
        lastLevel = Core.GetPlayerLevel()
        lastMoney = Core.SafeCall(GetMoney) or 0
        lastZoneSeen = Core.GetCurrentZone()
        lastZoneChangedAt = time()
        if not ticker and C_Timer and C_Timer.NewTicker then
            ticker = C_Timer.NewTicker(1.0, onOneSecondTick)
        end
        CD.Notify("DATA_UPDATED")

    elseif event == "ZONE_CHANGED_NEW_AREA" then
        local newZone = Core.GetCurrentZone()
        if lastZoneSeen and newZone ~= lastZoneSeen then
            checkAutoBoatCrossing(lastZoneSeen, newZone)
            lastZoneSeen = newZone
            lastZoneChangedAt = time()
        end
        CD.Notify("ZONE_CHANGED", newZone)

    elseif event == "PLAYER_XP_UPDATE" then
        local curXP = Core.SafeCall(UnitXP, "player") or 0
        local curMax = math.max(1, Core.SafeCall(UnitXPMax, "player") or 1)
        local curLvl = Core.GetPlayerLevel()
        local delta = 0
        if curLvl > lastLevel then
            delta = math.max(0, (lastXPMax - lastXP) + curXP)
        else
            delta = math.max(0, curXP - lastXP)
        end
        lastXP = curXP
        lastXPMax = curMax
        lastLevel = curLvl

        if delta > 0 and tempoOn then
            lastCombatOrLootAt = GetTime()
            table.insert(xpEvents, { t = GetTime(), xp = delta })
            bgPace.xp = (bgPace.xp or 0) + delta
            if activeSession then
                activeSession.xp = (activeSession.xp or 0) + delta
            end
            local zr = ensureZoneRec(Core.GetCurrentZone())
            if zr then zr.xp = (zr.xp or 0) + delta end
            CD.Notify("DATA_UPDATED")
        end

    elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
        if tempoOn and type(arg1) == "string" and (not Core.IsSecret(arg1)) then
            local xpAmt = tonumber(arg1:match("(%d+)%s+experience"))
            if xpAmt and xpAmt > 0 and arg1:find("dies", 1, true) then
                lastCombatOrLootAt = GetTime()
                table.insert(recentKillXP, xpAmt)
                while #recentKillXP > 25 do table.remove(recentKillXP, 1) end
                bgPace.kills = (bgPace.kills or 0) + 1
                if activeSession then
                    activeSession.kills = (activeSession.kills or 0) + 1
                end
                local zr = ensureZoneRec(Core.GetCurrentZone())
                if zr then zr.kills = (zr.kills or 0) + 1 end
            end
        end

    elseif event == "CHAT_MSG_LOOT" then
        if tempoOn and type(arg1) == "string" and (not Core.IsSecret(arg1)) then
            if arg1:find("^You receive loot:") or arg1:find("^You receive item:") then
                lastCombatOrLootAt = GetTime()
                local itemID = tonumber(arg1:match("Hitem:(%d+)"))
                local qty = tonumber(arg1:match("|h|r%s*x(%d+)")) or 1
                if itemID and itemID > 0 then
                    local val = Core.GetAzMetItemValue(itemID) * qty
                    if val > 0 then
                        bgPace.lootCopper = (bgPace.lootCopper or 0) + val
                        if activeSession then
                            activeSession.lootCopper = (activeSession.lootCopper or 0) + val
                            activeSession.itemsCount = (activeSession.itemsCount or 0) + qty
                        end
                    end
                end
            end
        end

    elseif event == "PLAYER_MONEY" then
        local curM = Core.SafeCall(GetMoney) or 0
        local diff = curM - lastMoney
        lastMoney = curM
        if tempoOn and diff > 0 and not isAtMoneyVendorUI() then
            bgPace.coinCopper = (bgPace.coinCopper or 0) + diff
            if activeSession then
                activeSession.coinCopper = (activeSession.coinCopper or 0) + diff
            end
        end

    elseif event == "PLAYER_LEVEL_UP" then
        local newLvl = tonumber(arg1) or Core.GetPlayerLevel()
        local now = time()
        local _, charName = Core.GetPlayerKey()
        local cs = CD.db.charState and CD.db.charState[CD.charKey]
        local elapsedWall = (cs and cs.levelStartTs and cs.levelStartTs > 0) and math.max(1, now - cs.levelStartTs) or 0
        local activeSec = (cs and cs.levelActiveSec) or 0
        local prevMaxXP = math.max(1, lastXPMax or 1)
        local avgXPHr = (activeSec >= 60) and math.floor((prevMaxXP / (activeSec / 3600)) + 0.5) or 0

        -- Tempo & Session Tracking breaker OFF: no Chronicle entry, but re-baseline the level timer
        if not tempoOn then
            if type(cs) == "table" then
                cs.level = newLvl
                cs.levelStartTs = now
                cs.levelActiveSec = 0
            end
            return
        end

        table.insert(CD.db.chronicle, {
            t = now,
            level = newLvl,
            char = charName,
            zone = Core.GetCurrentZone(),
            subZone = Core.GetCurrentSubZone(),
            wallSec = elapsedWall,
            activeSec = activeSec,
            avgXPHr = avgXPHr,
        })
        while #CD.db.chronicle > 200 do
            table.remove(CD.db.chronicle, 1)
        end

        if type(cs) == "table" then
            cs.level = newLvl
            cs.levelStartTs = now
            cs.levelActiveSec = 0
        end
        print(string.format("|cff34d399[Chronometry Chronicle]|r DING Level %d in %s! (Active at L%d: %s · %s XP/hr)",
            newLvl, Core.GetCurrentZone(), newLvl - 1, Core.FormatDuration(activeSec, true), Core.FormatXP(avgXPHr)))
        CD.Notify("DATA_UPDATED")
    end
end)
