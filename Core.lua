local ADDON_NAME, CD = ...

CD.ADDON_NAME = ADDON_NAME
CD.VERSION = "0.8.0"
CD.Core = {}
local Core = CD.Core

CD.listeners = {}

function CD.Subscribe(fn)
    if type(fn) == "function" then
        table.insert(CD.listeners, fn)
    end
end

function CD.Notify(event, ...)
    for _, fn in ipairs(CD.listeners) do
        local ok, err = pcall(fn, event, ...)
        if not ok and geterrorhandler then
            geterrorhandler()(err)
        end
    end
end

-- =========================================================================
-- SAFE WOW: FOREVER 1.60.1 (12.x ENGINE) HELPERS
-- =========================================================================
function Core.IsSecret(v)
    return issecretvalue and issecretvalue(v)
end

function Core.SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then return nil end
    if Core.IsSecret(a) then a = nil end
    if Core.IsSecret(b) then b = nil end
    if Core.IsSecret(c) then c = nil end
    if Core.IsSecret(d) then d = nil end
    return a, b, c, d
end

function Core.NormKey(s)
    if type(s) ~= "string" then return "" end
    return (s:lower():gsub("[^%w%s]", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")) or ""
end

function Core.GetPlayerKey()
    local full = Core.SafeCall(GetUnitName, "player", true)
    if type(full) ~= "string" or full == "" then
        full = Core.SafeCall(UnitName, "player") or "Player"
    end
    full = full:gsub("%s*%-%s*[^%s]+$", "")
    local realm = Core.SafeCall(GetRealmName) or "Realm"
    return full .. "-" .. realm, full
end

function Core.GetCurrentZone()
    local z = Core.SafeCall(GetRealZoneText)
    if type(z) == "string" and z ~= "" then return z end
    z = Core.SafeCall(GetZoneText)
    return (type(z) == "string" and z ~= "") and z or "Azeroth"
end

function Core.GetCurrentSubZone()
    local sz = Core.SafeCall(GetSubZoneText)
    return (type(sz) == "string") and sz or ""
end

function Core.GetPlayerFaction()
    local f = Core.SafeCall(UnitFactionGroup, "player")
    return (f == "Horde") and "Horde" or "Alliance"
end

function Core.GetPlayerLevel()
    local lvl = Core.SafeCall(UnitLevel, "player")
    return (type(lvl) == "number" and lvl > 0) and lvl or 1
end

function Core.GetBindLocationName()
    local b = Core.SafeCall(GetBindLocation)
    return (type(b) == "string" and b ~= "") and b or "Unknown"
end

function Core.GetHearthstoneCooldown()
    local start, dur, enable
    if C_Container and C_Container.GetItemCooldown then
        start, dur, enable = Core.SafeCall(C_Container.GetItemCooldown, 6948)
    elseif C_Item and C_Item.GetItemCooldown then
        start, dur, enable = Core.SafeCall(C_Item.GetItemCooldown, 6948)
    elseif GetItemCooldown then
        start, dur, enable = Core.SafeCall(GetItemCooldown, 6948)
    end
    if type(start) == "number" and type(dur) == "number" and start > 0 and dur > 1.5 and (enable == nil or enable == 1 or enable == true) then
        local rem = math.max(0, (start + dur) - GetTime())
        if rem > 1 then
            return rem, false
        end
    end
    return 0, true
end

-- =========================================================================
-- BREAKER PANEL KEYS (all live in ChronometryDB.settings; true = module ON)
-- Reused existing keys: showMinimap, showWidget, showFlightBar, showDockPill.
-- New keys: mapPinRouting, learnFlightPaths, trackTempo, bridgeVigilance, bridgeAzMet.
-- =========================================================================
Core.BREAKER_DEFAULTS = {
    showMinimap      = true,
    showWidget       = false,  -- existing opt-in default
    showFlightBar    = true,
    showDockPill     = false,  -- Boat & Zeppelin HUD stays opt-in OFF
    loginBanner      = false,  -- silent login by default
    mapPinRouting    = true,
    learnFlightPaths = true,
    trackTempo       = true,
    bridgeVigilance  = true,
    bridgeAzMet      = true,
}

function Core.ResetBreakersToDefaults()
    if not CD.settings then return end
    for k, v in pairs(Core.BREAKER_DEFAULTS) do
        CD.settings[k] = v
    end
end

function Core.ResetPositions()
    if not CD.settings then return end
    CD.settings.flightBarPos = { point = "TOP", x = 0, y = -72 }
    CD.settings.dockPillPos = { point = "TOP", x = 0, y = -108 }
    CD.settings.widgetPos = { point = "TOP", x = 0, y = -36 }
    CD.settings.windowPos = { point = "CENTER", x = 0, y = 20 }
    CD.settings.minimapAngle = 173
    CD.Notify("POSITIONS_RESET")
    print("|cff34d399[Chronometry]|r Window, Widget, Boat HUD, Flight Bar & Minimap positions reset.")
end

function Core.IsBreakerOn(key)
    local s = CD.settings
    local v = s and s[key]
    if v == nil then return Core.BREAKER_DEFAULTS[key] == true end
    return v == true
end

function Core.GetItemInfo(itemID)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(itemID)
    elseif GetItemInfo then
        return GetItemInfo(itemID)
    end
    return nil
end

-- =========================================================================
-- FORMATTERS
-- =========================================================================
function Core.FormatDuration(sec, short)
    sec = math.max(0, math.floor((tonumber(sec) or 0) + 0.5))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then
        return short and string.format("%dh%02dm", h, m) or string.format("%dh %dm", h, m)
    elseif m > 0 then
        return short and string.format("%dm%02ds", m, s) or string.format("%dm %02ds", m, s)
    else
        return string.format("%ds", s)
    end
end

function Core.FormatXP(xp)
    xp = tonumber(xp) or 0
    if xp >= 1000000 then
        return string.format("%.2fM", xp / 1000000)
    elseif xp >= 1000 then
        return string.format("%.1fk", xp / 1000)
    else
        return tostring(math.floor(xp + 0.5))
    end
end

function Core.FormatGold(copper, compact)
    copper = tonumber(copper) or 0
    if copper <= 0 then return compact and "0c" or "0c" end
    local neg = copper < 0
    copper = math.abs(math.floor(copper + 0.5))
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local p = neg and "-" or ""
    if compact then
        if g >= 10 then return string.format("%s%dg", p, g)
        elseif g >= 1 then return string.format("%s%.1fg", p, copper / 10000)
        elseif s >= 1 then return string.format("%s%ds", p, s)
        else return string.format("%s%dc", p, c) end
    end
    if g > 0 then
        return string.format("%s%dg %ds", p, g, s)
    elseif s > 0 then
        return string.format("%s%ds %dc", p, s, c)
    else
        return string.format("%s%dc", p, c)
    end
end

function Core.FormatAgo(ts)
    if type(ts) ~= "number" or ts <= 0 then return "" end
    local d = math.max(0, time() - ts)
    if d < 60 then return "just now"
    elseif d < 3600 then return math.floor(d / 60) .. "m ago"
    elseif d < 86400 then return math.floor(d / 3600) .. "h ago"
    else return math.floor(d / 86400) .. "d ago" end
end

-- =========================================================================
-- OPTIONAL READ-ONLY CROSS-ADDON BRIDGES (AzMet Economy + Vigilance Traffic)
-- Zero hard dependency; gracefully returns nil if the companion addon is off.
-- =========================================================================
local function getAzMetRegion()
    if not Core.IsBreakerOn("bridgeAzMet") then return nil end -- AM Economy & Hotspots breaker
    local adb = _G.AzerothMeteorologyDB
    if type(adb) ~= "table" or type(adb.regions) ~= "table" then return nil end
    local region = (GetCurrentRegionName and Core.SafeCall(GetCurrentRegionName)) or "LOCAL"
    local realm = Core.SafeCall(GetRealmName) or "Realm"
    local faction = Core.GetPlayerFaction()
    local rk = string.format("%s-%s-%s", tostring(region), tostring(realm), tostring(faction))
    if type(adb.regions[rk]) == "table" then return adb.regions[rk] end
    for _, v in pairs(adb.regions) do
        if type(v) == "table" then return v end
    end
    return nil
end

function Core.GetAzMetItemValue(itemID)
    itemID = tonumber(itemID)
    if not itemID or itemID <= 0 then return 0 end
    local _, _, quality, _, _, _, _, _, _, _, sellPrice = Core.GetItemInfo(itemID)
    sellPrice = tonumber(sellPrice) or 0
    if quality == 0 then return sellPrice end
    local reg = getAzMetRegion()
    if reg then
        local ahMin = nil
        local h = reg.history and reg.history[itemID]
        if type(h) == "table" and #h > 0 and h[#h].min then
            ahMin = h[#h].min
        end
        local rl = reg.realmLatest and reg.realmLatest[itemID]
        if rl and rl.min and rl.min > 0 then
            if (not ahMin) or ((rl.t or 0) >= ((h and #h > 0 and h[#h].t) or 0)) then
                ahMin = rl.min
            end
        end
        if ahMin and ahMin > 0 then
            local net = math.floor(ahMin * 0.95)
            if net > sellPrice then return net end
        end
    end
    return sellPrice
end

-- Returns { avgGPH = copper/hr, sessions = n, avgMobEV = copper/kill, mobs = n } for a zone from AzMet (read-only)
function Core.GetAzMetZoneIntel(zoneName)
    if type(zoneName) ~= "string" or zoneName == "" then return nil end
    local reg = getAzMetRegion()
    if not reg then return nil end
    local zNorm = Core.NormKey(zoneName)
    local out = { avgGPH = nil, sessions = 0, topMobName = nil, topMobEV = 0 }

    if type(reg.farmSessions) == "table" then
        local sumGPH, nS = 0, 0
        for _, s in ipairs(reg.farmSessions) do
            if type(s) == "table" and Core.NormKey(s.zone or "") == zNorm and (s.gph or 0) > 0 then
                sumGPH = sumGPH + s.gph
                nS = nS + 1
            end
        end
        if nS > 0 then
            out.avgGPH = math.floor((sumGPH / nS) + 0.5)
            out.sessions = nS
        end
    end

    if type(reg.mobLoot) == "table" then
        for mobName, rec in pairs(reg.mobLoot) do
            if type(rec) == "table" and (rec.kills or 0) >= 3 and Core.NormKey(rec.zone or "") == zNorm then
                local tot = tonumber(rec.coin) or 0
                if type(rec.items) == "table" then
                    for iid, qty in pairs(rec.items) do
                        tot = tot + (Core.GetAzMetItemValue(iid) * (tonumber(qty) or 0))
                    end
                end
                local ev = math.floor((tot / math.max(1, rec.kills)) + 0.5)
                if ev > out.topMobEV then
                    out.topMobEV = ev
                    out.topMobName = mobName
                end
            end
        end
    end

    if out.avgGPH or out.topMobEV > 0 then return out end
    return nil
end

-- True when Azeroth Meteorology's read-only Farm Heatmap bridge is loaded
function Core.HasAMFarmBridge()
    if not Core.IsBreakerOn("bridgeAzMet") then return false end -- AM Economy & Hotspots breaker
    local br = _G.AzerothMeteorologyBridge
    return type(br) == "table" and type(br.GetTopFarmHotspots) == "function"
end

-- Best live farm hotspot per zone from AzMet (s/hr recomputed from current AH prices by AzMet on each call).
-- Returns {} if AzMet is absent, errors, or has no hotspots yet.
function Core.GetAMFarmHotspots(limit)
    if not Core.HasAMFarmBridge() then return {} end
    local ok, res = pcall(_G.AzerothMeteorologyBridge.GetTopFarmHotspots, tonumber(limit) or 5, true)
    if not ok or type(res) ~= "table" then return {} end
    local out = {}
    for _, h in ipairs(res) do
        if type(h) == "table" and tonumber(h.mapID) and tonumber(h.cx) and tonumber(h.cy) then
            table.insert(out, h)
        end
    end
    return out
end

-- Returns { ratePerHr, curHourRate, totalMins } for a zone from VigilanceDB.traffic (read-only)
function Core.GetVigilanceZoneTraffic(zoneName)
    if not Core.IsBreakerOn("bridgeVigilance") then return nil end -- Vigilance Danger Bridge breaker
    local vdb = _G.VigilanceDB
    if type(vdb) ~= "table" or type(vdb.traffic) ~= "table" then return nil end
    local zrec = vdb.traffic[zoneName]
    if type(zrec) ~= "table" then
        local targetNorm = Core.NormKey(zoneName)
        for zn, rec in pairs(vdb.traffic) do
            if Core.NormKey(zn) == targetNorm then zrec = rec; break end
        end
    end
    if type(zrec) ~= "table" then return nil end

    local totM, totE = 0, 0
    for hr = 0, 23 do
        local hb = zrec[hr] or zrec[tostring(hr)]
        if type(hb) == "table" then
            totM = totM + (tonumber(hb.m) or 0)
            totE = totE + (tonumber(hb.e) or 0)
        end
    end
    if totM <= 0 then return nil end
    local curHr = (date and tonumber(date("%H"))) or 0
    local curB = zrec[curHr] or zrec[tostring(curHr)]
    local curRate = nil
    if type(curB) == "table" and (tonumber(curB.m) or 0) >= 3 then
        curRate = ((tonumber(curB.e) or 0) / math.max(1, tonumber(curB.m) or 1)) * 60
    end
    return {
        ratePerHr = (totE / math.max(1, totM)) * 60,
        curHourRate = curRate,
        totalMins = totM,
        totalEnemies = totE,
    }
end

-- Count Vigilance Rivals previously spotted in a given zone (zero hard dependency)
function Core.GetVigilanceZoneRivals(zoneName)
    if not Core.IsBreakerOn("bridgeVigilance") then return 0 end -- Vigilance Danger Bridge breaker
    local vdb = _G.VigilanceDB
    if type(vdb) ~= "table" or type(vdb.seen) ~= "table" or type(zoneName) ~= "string" then return 0 end
    local zNorm = Core.NormKey(zoneName)
    local grudges = type(vdb.grudges) == "table" and vdb.grudges or {}
    local gGrudges = type(vdb.guildGrudges) == "table" and vdb.guildGrudges or {}
    local count = 0
    for _, s in pairs(vdb.seen) do
        if type(s) == "table" and Core.NormKey(s.zone or "") == zNorm then
            local nk = type(s.name) == "string" and s.name:lower():match("^%s*(.-)%s*$") or ""
            local gk = type(s.guild) == "string" and s.guild:lower():match("^%s*(.-)%s*$") or ""
            local isR = (nk ~= "" and grudges[nk] and grudges[nk].tag == "RIVAL")
                or (gk ~= "" and gGrudges[gk] and gGrudges[gk].tag == "RIVAL")
            if isR then count = count + 1 end
        end
    end
    return count
end

-- =========================================================================
-- DATABASE INITIALIZATION
-- =========================================================================
function Core.InitDB()
    if type(ChronometryDB) ~= "table" then ChronometryDB = {} end
    local db = ChronometryDB
    db.schemaVersion = 1

    if type(db.settings) ~= "table" then db.settings = {} end
    local s = db.settings
    if s.showMinimap == nil then s.showMinimap = true end
    if type(s.minimapAngle) ~= "number" then s.minimapAngle = 173 end -- right underneath VIG (144) & AM (115)
    if s.showFlightBar == nil then s.showFlightBar = true end
    if s.showWidget == nil then s.showWidget = false end
    if s.showDockPill == nil then s.showDockPill = false end
    -- Breaker Panel keys added in the modular toggle system (existing keys above keep their defaults)
    for _, k in ipairs({ "loginBanner", "mapPinRouting", "learnFlightPaths", "trackTempo", "bridgeVigilance", "bridgeAzMet" }) do
        if type(s[k]) ~= "boolean" then s[k] = Core.BREAKER_DEFAULTS[k] end
    end
    if type(s.flightBarPos) ~= "table" then s.flightBarPos = { point = "TOP", x = 0, y = -72 } end
    if type(s.dockPillPos) ~= "table" then s.dockPillPos = { point = "TOP", x = 0, y = -108 } end
    if type(s.widgetPos) ~= "table" then s.widgetPos = { point = "TOP", x = 0, y = -36 } end
    if type(s.windowPos) ~= "table" then s.windowPos = { point = "CENTER", x = 0, y = 20 } end

    if type(db.flightTimes) ~= "table" then db.flightTimes = {} end -- ["Origin>Dest"] = { sec = avg, n = count, last = ts }
    if type(db.discoveredFPs) ~= "table" then db.discoveredFPs = {} end -- [charKey] = { [hubID] = true }
    if type(db.boatCycles) ~= "table" then db.boatCycles = {} end   -- [routeId] = { lastDock = ts, cycle = sec, n = count }
    if type(db.zoneTime) ~= "table" then db.zoneTime = {} end       -- [zone] = { total = sec, active = sec, transit = sec, town = sec, xp = n, kills = n }
    if type(db.sessions) ~= "table" then db.sessions = {} end       -- saved Chronometry sessions (capped 150)
    if type(db.chronicle) ~= "table" then db.chronicle = {} end     -- level-up milestones (capped 200)
    if type(db.charState) ~= "table" then db.charState = {} end     -- [charKey] = { level, levelStartTs, levelActiveSec, lastZone }
    if type(db.charFaction) ~= "table" then db.charFaction = {} end -- [charKey] = "Alliance" | "Horde" (kept OUT of discoveredFPs so FP counts stay pure)

    local charKey = Core.GetPlayerKey()
    -- Only persist a confirmed faction (GetPlayerFaction defaults to Alliance if the API isn't ready yet)
    local rawFac = Core.SafeCall(UnitFactionGroup, "player")
    if rawFac == "Horde" or rawFac == "Alliance" then
        db.charFaction[charKey] = Core.GetPlayerFaction()
    end
    if type(db.charState[charKey]) ~= "table" then
        db.charState[charKey] = {
            level = Core.GetPlayerLevel(),
            levelStartTs = time(),
            levelActiveSec = 0,
            lastZone = Core.GetCurrentZone(),
        }
    end

    CD.db = db
    CD.settings = s
    CD.charKey = charKey
end

-- =========================================================================
-- BOOTSTRAP & SLASH COMMANDS (/chron, /chronometry)
-- =========================================================================
local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("ADDON_LOADED")
bootFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        Core.InitDB()
        CD.Notify("DB_READY")
        if Core.IsBreakerOn("loginBanner") then
            print("|cff34d399[Chronometry]|r v" .. CD.VERSION .. " loaded. Click |cff34d399CHR|r on minimap or /chron (zones · start · boat · help).")
        end
    end
end)

SLASH_CHRONOMETRY1 = "/chron"
SLASH_CHRONOMETRY2 = "/chronometry"
SlashCmdList["CHRONOMETRY"] = function(msg)
    local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = (cmd or ""):lower()
    rest = rest or ""

    if cmd == "" or cmd == "show" or cmd == "toggle" then
        if CD.UI and CD.UI.Toggle then CD.UI.Toggle() end
    elseif cmd == "zones" or cmd == "compass" then
        if CD.UI and CD.UI.OpenTab then CD.UI.OpenTab("COMPASS", "ZONES") end
    elseif cmd == "dungeons" or cmd == "dung" then
        if CD.UI and CD.UI.OpenTab then CD.UI.OpenTab("COMPASS", "DUNGEONS") end
    elseif cmd == "sessions" or cmd == "pace" or cmd == "xp" then
        if CD.UI and CD.UI.OpenTab then CD.UI.OpenTab("SESSIONS") end
    elseif cmd == "routes" or cmd == "flights" or cmd == "boats" then
        if CD.UI and CD.UI.OpenTab then CD.UI.OpenTab("ROUTES") end
    elseif cmd == "chronicle" or cmd == "log" or cmd == "time" then
        if CD.UI and CD.UI.OpenTab then CD.UI.OpenTab("CHRONICLE") end
    elseif cmd == "goals" or cmd == "notes" or cmd == "todo" then
        if rest ~= "" and CD.Goals and CD.Goals.Add then
            local added = CD.Goals.Add(rest, "CHAR")
            if added then
                print("|cff34d399[Chronometry]|r Added goal: " .. added.text)
            end
        elseif CD.UI and CD.UI.OpenTab then
            CD.UI.OpenTab("GOALS")
        end
    elseif cmd == "goal" or cmd == "note" then
        if rest ~= "" and CD.Goals and CD.Goals.Add then
            local added = CD.Goals.Add(rest, "CHAR")
            if added then
                print("|cff34d399[Chronometry]|r Added goal: " .. added.text)
            end
        elseif CD.UI and CD.UI.OpenTab then
            CD.UI.OpenTab("GOALS")
        end
    elseif cmd == "start" then
        if CD.Tracker and CD.Tracker.StartSession then CD.Tracker.StartSession() end
    elseif cmd == "stop" then
        if CD.Tracker and CD.Tracker.StopSession then CD.Tracker.StopSession() end
    elseif cmd == "boat" then
        if CD.Tracker and CD.Tracker.MarkNearestBoatDocked then CD.Tracker.MarkNearestBoatDocked(rest) end
    elseif cmd == "route" then
        if rest == "" then
            print("|cff34d399[Chronometry]|r Usage: /chron route <zone or dungeon name>")
        elseif CD.Travel and CD.Travel.PrintRouteTo then
            CD.Travel.PrintRouteTo(rest)
        end
    elseif cmd == "pin" or cmd == "waypoint" then
        if CD.Travel and CD.Travel.PrintMapPinRoute then
            CD.Travel.PrintMapPinRoute()
        end
    elseif cmd == "heat" or cmd == "hotspots" then
        if CD.Travel and CD.Travel.PrintFarmHotspots then
            CD.Travel.PrintFarmHotspots(5)
        end
    elseif cmd == "zonemap" then
        if CD.ZoneHeat then
            if rest:lower():match("^%s*status%s*$") then
                CD.ZoneHeat.Status()
            else
                CD.ZoneHeat.Toggle()
            end
        end
    elseif cmd == "fps" or cmd == "flightmasters" then
        if CD.Travel and CD.Travel.PrintDiscoveredFPs then
            CD.Travel.PrintDiscoveredFPs(rest)
        end
    elseif cmd == "widget" or cmd == "mini" or cmd == "hud" then
        if CD.UI and CD.UI.ToggleWidget then CD.UI.ToggleWidget() end
    elseif cmd == "dock" or cmd == "pill" or cmd == "boathud" then
        if CD.UI and CD.UI.ToggleDockPill then CD.UI.ToggleDockPill() end
    elseif cmd == "breakers" or cmd == "breaker" or cmd == "settings" or cmd == "config" or cmd == "options" then
        if CD.UI and CD.UI.OpenBreakerPanel then CD.UI.OpenBreakerPanel() end
    elseif cmd == "minimap" then
        if CD.settings then
            CD.settings.showMinimap = not CD.settings.showMinimap
            print("|cff34d399[Chronometry]|r Minimap button: " .. (CD.settings.showMinimap and "SHOWN" or "HIDDEN"))
            CD.Notify("MINIMAP_TOGGLE")
        end
    elseif cmd == "reset" then
        Core.ResetPositions()
    else
        print("|cff34d399[Chronometry]|r v" .. CD.VERSION .. " — Wayfinding, Route Timing & Leveling Pace:")
        print("  /chron — toggle Chronometry dashboard")
        print("  /chron breakers | settings — open the Breaker Panel (flip any module ON/OFF)")
        print("  /chron widget — toggle compact XP/hr + Gold/hr HUD widget")
        print("  /chron dock — toggle floating Boat & Zeppelin Countdown HUD")
        print("  /chron zones | dungeons — open Level Compass (Direct vs. Hearth)")
        print("  /chron route <name> — print quickest Direct vs. Hearth path to any zone/dungeon")
        print("  /chron pin — compute Direct vs. Fly+Ride vs. Hearth ETA to your World Map Pin (Ctrl+Click)")
        print("  /chron heat — top 5 AzMet live farm hotspots (s/hr) with travel ETA from here")
        print("  /chron zonemap [status] — toggle the zone-time overlay or report map diagnostics")
        print("  /chron fps [all] — list unlocked/missing Flight Masters (or all alts)")
        print("  /chron start | stop — start or save an XP/hr + G/hr + Tempo session")
        print("  /chron boat — mark nearest boat/zeppelin docked now to calibrate cycle timer")
        print("  /chron routes | chronicle — open Flight/Boat Timers or Zone Time & Level Chronicle")
        print("  /chron goals [text] — open custom Goals checklist or quick-add a goal")
        print("  /chron minimap | reset — toggle CHR minimap button or reset positions")
    end
end
