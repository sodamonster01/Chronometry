local _, CD = ...

CD.UI = {}
local UI = CD.UI
local Core = CD.Core
local Travel = CD.Travel
local Tracker = CD.Tracker

local COLORS = {
    bg      = { 0.043, 0.063, 0.090, 0.96 },
    panel   = { 0.075, 0.106, 0.149, 0.96 },
    panelHi = { 0.105, 0.155, 0.215, 0.98 },
    border  = { 0.130, 0.195, 0.275, 1.00 },
    emerald = { 0.200, 0.850, 0.560, 1.00 },
    cyan    = { 0.220, 0.741, 0.973, 1.00 },
    amber   = { 0.961, 0.620, 0.043, 1.00 },
    gold    = { 1.000, 0.840, 0.000, 1.00 },
    crimson = { 0.960, 0.360, 0.360, 1.00 },
    text    = { 0.890, 0.920, 0.960, 1.00 },
    muted   = { 0.540, 0.620, 0.720, 1.00 },
}

local BACKDROP_SOLID = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
}

local function styleBox(f, bg, border)
    if not f or not f.SetBackdrop then return end
    if not f._cdBackdropSet then
        f:SetBackdrop(BACKDROP_SOLID)
        f._cdBackdropSet = true
    end
    bg = bg or COLORS.bg
    border = border or COLORS.border
    local br, bgc, bb, ba = bg[1], bg[2], bg[3], bg[4] or 0.96
    local er, eg, eb, ea = border[1], border[2], border[3], border[4] or 1
    if f._cdBgR ~= br or f._cdBgG ~= bgc or f._cdBgB ~= bb or f._cdBgA ~= ba then
        f:SetBackdropColor(br, bgc, bb, ba)
        f._cdBgR, f._cdBgG, f._cdBgB, f._cdBgA = br, bgc, bb, ba
    end
    if f._cdEdR ~= er or f._cdEdG ~= eg or f._cdEdB ~= eb or f._cdEdA ~= ea then
        f:SetBackdropBorderColor(er, eg, eb, ea)
        f._cdEdR, f._cdEdG, f._cdEdB, f._cdEdA = er, eg, eb, ea
    end
end

local function onBtnEnter(self)
    self:SetBackdropBorderColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 0.95)
end

local function onBtnLeave(self)
    local bc = self._active and COLORS.emerald or COLORS.border
    self:SetBackdropBorderColor(bc[1], bc[2], bc[3], 1)
end

local function makeButton(parent, label, w, h, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    styleBox(b, COLORS.panel, COLORS.border)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    fs:SetFont(STANDARD_TEXT_FONT, 9, "")
    fs:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
    fs:SetText(label)
    b._label = fs
    b._active = false
    function b:SetActive(active)
        self._active = active and true or false
        if self._active then
            styleBox(self, COLORS.panelHi, COLORS.emerald)
            self._label:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
        else
            styleBox(self, COLORS.panel, COLORS.border)
            self._label:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
        end
    end
    b:SetScript("OnEnter", onBtnEnter)
    b:SetScript("OnLeave", onBtnLeave)
    if onClick then b:SetScript("OnClick", onClick) end
    return b
end

local function hideTooltip()
    GameTooltip:Hide()
end

-- =========================================================================
-- 1. MINIMAP RING BUTTON ("CHR" UNDERNEATH "VIG" & "AM")
-- =========================================================================
local minimapBtn = nil

local function positionMinimapBtn(btn, angleDeg)
    if not btn or not Minimap then return end
    local rad = math.rad(angleDeg or 173)
    local r = ((Minimap:GetWidth() or 140) * 0.5) + 6
    local x = math.cos(rad) * r
    local y = math.sin(rad) * r
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function ensureMinimapButton()
    if not Minimap then return end
    if not minimapBtn then
        local b = CreateFrame("Button", "ChronometryMinimapBtn", Minimap)
        b:SetSize(30, 30)
        b:SetFrameStrata("MEDIUM")
        b:SetFrameLevel(8)
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b:RegisterForDrag("LeftButton")

        local ringTex = b:CreateTexture(nil, "BACKGROUND")
        ringTex:SetSize(30, 30)
        ringTex:SetPoint("CENTER", 0, 0)
        ringTex:SetTexture("Interface\\Buttons\\WHITE8X8")
        ringTex:SetVertexColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 0.95)
        if b.CreateMaskTexture then
            local ringMask = b:CreateMaskTexture()
            ringMask:SetAllPoints(ringTex)
            ringMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            ringTex:AddMaskTexture(ringMask)
        end
        b._ring = ringTex

        local bgTex = b:CreateTexture(nil, "BORDER")
        bgTex:SetSize(26, 26)
        bgTex:SetPoint("CENTER", 0, 0)
        bgTex:SetTexture("Interface\\Buttons\\WHITE8X8")
        bgTex:SetVertexColor(0.04, 0.09, 0.08, 0.96)
        if b.CreateMaskTexture then
            local bgMask = b:CreateMaskTexture()
            bgMask:SetAllPoints(bgTex)
            bgMask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            bgTex:AddMaskTexture(bgMask)
        end

        b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

        local lbl = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        lbl:SetPoint("CENTER", 0, 0)
        lbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
        lbl:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
        lbl:SetText("CHR")
        b._label = lbl

        b:SetScript("OnClick", function(_, button)
            if IsShiftKeyDown and IsShiftKeyDown() then
                UI.ToggleWidget()
            elseif button == "RightButton" then
                if Tracker.IsSessionActive() then
                    Tracker.StopSession()
                else
                    Tracker.StartSession()
                end
            else
                UI.Toggle()
            end
        end)

        b:SetScript("OnDragStart", function(self)
            self._dragging = true
            self:SetScript("OnUpdate", function()
                local mx, my = Minimap:GetCenter()
                local cx, cy = GetCursorPosition()
                local scale = Minimap:GetEffectiveScale() or 1
                cx, cy = cx / scale, cy / scale
                local deg = math.deg(math.atan2(cy - my, cx - mx))
                if CD.settings then CD.settings.minimapAngle = deg end
                positionMinimapBtn(self, deg)
            end)
        end)
        b:SetScript("OnDragStop", function(self)
            self._dragging = false
            self:SetScript("OnUpdate", nil)
        end)

        b:SetScript("OnEnter", function(self)
            if self._ring then self._ring:SetVertexColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1) end
            local st = Tracker.GetLiveStats()
            local hCD, hReady = Core.GetHearthstoneCooldown()
            local curZone = Core.GetCurrentZone()
            local zr = CD.db and CD.db.zoneTime and CD.db.zoneTime[curZone]
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine("Chronometry  |cff64748bv" .. CD.VERSION .. "|r", 0.20, 0.85, 0.56)
            GameTooltip:AddDoubleLine("Live Pace:",
                string.format("%s XP/hr · %s/hr", Core.FormatXP(st.xpHr), Core.FormatGold(st.gph, true)),
                0.85, 0.90, 0.95, 0.20, 0.85, 0.56)
            if st.dingSec then
                GameTooltip:AddDoubleLine("Ding ETA:",
                    Core.FormatDuration(st.dingSec) .. (st.killsToDing and (" (~" .. st.killsToDing .. " kills)") or ""),
                    0.85, 0.90, 0.95, 0.22, 0.74, 0.97)
            end
            GameTooltip:AddDoubleLine("Tempo:",
                string.format("%d%% Active · %d%% Transit · %d%% Town", st.activePct, st.transitPct, st.townPct),
                0.85, 0.90, 0.95, 0.96, 0.62, 0.04)
            GameTooltip:AddDoubleLine("Hearth (" .. Core.GetBindLocationName() .. "):",
                hReady and "READY" or ("CD " .. Core.FormatDuration(hCD, true)),
                0.85, 0.90, 0.95, hReady and 0.20 or 0.96, hReady and 0.85 or 0.62, hReady and 0.56 or 0.04)
            if zr and (zr.total or 0) > 0 then
                GameTooltip:AddDoubleLine("Time in " .. curZone .. ":", Core.FormatDuration(zr.total),
                    0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
            end
            if CD.Goals and CD.Goals.GetCounts then
                local cOpen = CD.Goals.GetCounts("CHAR")
                local aOpen = CD.Goals.GetCounts("ACCOUNT")
                local totOpen = (cOpen or 0) + (aOpen or 0)
                if totOpen > 0 then
                    GameTooltip:AddDoubleLine("Open Goals:", tostring(totOpen) .. " (/chron goals)",
                        0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
                end
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Left-Click: Toggle Chronometry Dashboard (/chron)", 0.85, 0.90, 0.95)
            GameTooltip:AddLine("Shift-Click: Toggle Compact XP/hr + G/hr Widget", 0.85, 0.90, 0.95)
            GameTooltip:AddLine("Right-Click: " .. (Tracker.IsSessionActive() and "Stop & Save Session" or "Start Efficiency Session"), 0.85, 0.90, 0.95)
            GameTooltip:AddLine("Drag: Move along minimap ring", 0.58, 0.64, 0.72)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            if self._ring then self._ring:SetVertexColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 0.95) end
            GameTooltip:Hide()
        end)
        minimapBtn = b
    end
    positionMinimapBtn(minimapBtn, (CD.settings and CD.settings.minimapAngle) or 173)
    local show = (not CD.settings) or (CD.settings.showMinimap ~= false)
    minimapBtn:SetShown(show)
end

-- =========================================================================
-- 2. SLIM LIVE FLIGHT PATH PROGRESS BAR (Auto-Shows Only While Flying)
-- =========================================================================
local flightBar = nil

local function buildFlightBar()
    if flightBar then return flightBar end
    local f = CreateFrame("Frame", "ChronometryFlightBar", UIParent, "BackdropTemplate")
    f:SetSize(288, 30)
    local pos = (CD.settings and CD.settings.flightBarPos) or { point = "TOP", x = 0, y = -72 }
    f:SetPoint(pos.point or "TOP", UIParent, pos.point or "TOP", pos.x or 0, pos.y or -72)
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() then self._dragging = true; self:StartMoving() end
    end)
    f:SetScript("OnDragStop", function(self)
        if self._dragging then
            self._dragging = false
            self:StopMovingOrSizing()
            local pt, _, _, x, y = self:GetPoint()
            if CD.settings then
                CD.settings.flightBarPos = { point = pt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
            end
        end
    end)
    styleBox(f, COLORS.bg, COLORS.emerald)

    local fill = f:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMLEFT", 1, 1)
    fill:SetColorTexture(0.20, 0.85, 0.56, 0.24)
    fill:SetWidth(1)
    f._fill = fill

    local left = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    left:SetPoint("LEFT", 8, 0)
    left:SetPoint("RIGHT", -92, 0)
    left:SetJustifyH("LEFT")
    left:SetWordWrap(false)
    left:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    f._left = left

    local right = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    right:SetPoint("RIGHT", -8, 0)
    right:SetJustifyH("RIGHT")
    right:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    f._right = right

    f:Hide()
    flightBar = f
    return f
end

local function updateFlightBar(fl)
    if (not CD.settings) or (CD.settings.showFlightBar == false) then
        if flightBar then flightBar:Hide() end
        return
    end
    if not fl then
        if flightBar then flightBar:Hide() end
        return
    end
    local f = buildFlightBar()
    local tag = fl.calibrated and "|cff34d399CAL|r" or "|cfff59e0bEST|r"
    f._left:SetText(string.format("%s |cff64748b->|r |cffffffff%s|r", fl.origin or "Origin", fl.dest or "Dest"))
    if fl.remaining ~= nil and fl.pct ~= nil then
        f._fill:SetWidth(math.max(1, math.floor((f:GetWidth() - 2) * fl.pct)))
        f._right:SetText(string.format("|cff34d399%s|r |cff94a3b8(%s)|r", Core.FormatDuration(fl.remaining, true), tag))
    else
        f._fill:SetWidth(1)
        f._right:SetText(string.format("|cff38bdf8%s|r |cff94a3b8(learning)|r", Core.FormatDuration(fl.elapsed, true)))
    end
    f:Show()
end

-- =========================================================================
-- 2B. COMPACT WIDGET MODE (XP/hr + Gold/hr Pill — Shift-Drag to Move)
-- =========================================================================
local mainFrame = nil
local widgetFrame = nil

local function buildWidgetFrame()
    if widgetFrame then return widgetFrame end
    local w = CreateFrame("Button", "ChronometryWidgetFrame", UIParent, "BackdropTemplate")
    w:SetSize(214, 26)
    local pos = (CD.settings and CD.settings.widgetPos) or { point = "TOP", x = 0, y = -36 }
    w:SetPoint(pos.point or "TOP", UIParent, pos.point or "TOP", pos.x or 0, pos.y or -36)
    w:SetFrameStrata("MEDIUM")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    w:RegisterForDrag("LeftButton")
    styleBox(w, COLORS.bg, COLORS.border)

    local txt = w:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("CENTER", 0, 0)
    txt:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    w._txt = txt

    w:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() then
            self._dragging = true
            self:StartMoving()
        end
    end)
    w:SetScript("OnDragStop", function(self)
        if self._dragging then
            self._dragging = false
            self:StopMovingOrSizing()
            local pt, _, _, x, y = self:GetPoint()
            if CD.settings then
                CD.settings.widgetPos = { point = pt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
            end
        end
    end)
    w:SetScript("OnClick", function(self, button)
        if self._dragging then return end
        if button == "RightButton" then
            if Tracker.IsSessionActive() then
                Tracker.StopSession()
            else
                Tracker.StartSession()
            end
        else
            UI.Toggle()
        end
    end)
    w:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
        local st = Tracker.GetLiveStats()
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Chronometry Widget  |cff64748b(" .. (st.isExplicit and "LIVE SESSION" or "AUTO PACE") .. ")|r", 0.20, 0.85, 0.56)
        GameTooltip:AddDoubleLine("Zone:", st.zone .. " (" .. Core.FormatDuration(st.dur, true) .. ")", 0.75, 0.82, 0.90, 1, 1, 1)
        GameTooltip:AddDoubleLine("XP / Hour:", Core.FormatXP(st.xpHr) .. "/hr (" .. Core.FormatXP(st.xp) .. " total)", 0.75, 0.82, 0.90, 0.22, 0.74, 0.97)
        GameTooltip:AddDoubleLine("Projected Gold / Hr:", Core.FormatGold(st.gph, true) .. "/hr (" .. Core.FormatGold(st.lootCopper, true) .. " looted)", 0.75, 0.82, 0.90, 1.00, 0.84, 0.00)
        if st.dingSec then
            GameTooltip:AddDoubleLine("Ding ETA:", Core.FormatDuration(st.dingSec) .. (st.killsToDing and (" (~" .. st.killsToDing .. " kills)") or ""), 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
        end
        GameTooltip:AddDoubleLine("Tempo:", string.format("%d%% Active · %d%% Transit · %d%% Town", st.activePct, st.transitPct, st.townPct), 0.75, 0.82, 0.90, 0.96, 0.62, 0.04)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-Click: Open Chronometry · Right-Click: Start/Stop Session", 0.58, 0.64, 0.72)
        GameTooltip:AddLine("Shift-Drag: Move widget · /chron widget to hide", 0.58, 0.64, 0.72)
        GameTooltip:Show()
    end)
    w:SetScript("OnLeave", function(self)
        local bc = Tracker.IsSessionActive() and COLORS.emerald or COLORS.border
        self:SetBackdropBorderColor(bc[1], bc[2], bc[3], 1)
        GameTooltip:Hide()
    end)

    w:Hide()
    widgetFrame = w
    return w
end

local function refreshWidget()
    if not CD.settings or not CD.settings.showWidget then
        if widgetFrame then widgetFrame:Hide() end
        return
    end
    local w = buildWidgetFrame()
    if not Core.IsBreakerOn("trackTempo") then
        -- Tempo & Session Tracking breaker OFF: no live pace to show
        styleBox(w, COLORS.bg, COLORS.border)
        w._txt:SetText("|cff94a3b8Tempo tracking OFF|r  |cff64748b·  /chron breakers|r")
        local twOff = (w._txt.GetStringWidth and w._txt:GetStringWidth()) or 170
        w:SetWidth(math.max(168, math.floor(twOff + 24)))
        w:Show()
        return
    end
    local st = Tracker.GetLiveStats()
    local bc = st.isExplicit and COLORS.emerald or COLORS.border
    styleBox(w, COLORS.bg, bc)
    local dot = st.isExplicit and "|cff34d399*|r " or ""
    w._txt:SetText(string.format("%s|cff38bdf8%s XP/h|r  |cff64748b·|r  |cffffd700%s/h|r",
        dot, Core.FormatXP(st.xpHr), Core.FormatGold(st.gph, true)))
    local tw = (w._txt.GetStringWidth and w._txt:GetStringWidth()) or 170
    w:SetWidth(math.max(168, math.floor(tw + 24)))
    w:Show()
end

function UI.ToggleWidget()
    if not CD.settings then return end
    CD.settings.showWidget = not CD.settings.showWidget
    refreshWidget()
    if mainFrame and mainFrame:IsShown() then UI.Refresh() end
    if UI.RefreshBreakerPanel then UI.RefreshBreakerPanel() end
    print("|cff34d399[Chronometry]|r Compact Widget Mode: " .. (CD.settings.showWidget and "ON (Shift-Drag to move)" or "OFF"))
end

-- =========================================================================
-- 3. MAIN CHRONOMETRY DASHBOARD (4 TABS: COMPASS | SESSIONS | ROUTES | CHRONICLE)
-- =========================================================================
local activeTab = "COMPASS"    -- COMPASS | SESSIONS | ROUTES | CHRONICLE
local compassMode = "ZONES"    -- ZONES | DUNGEONS
local compassInRangeOnly = true

-- Shared zero-closure row handlers
local function onCompassRowEnter(self)
    local d = self._rowData
    if not d then return end
    local r = d.route
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(string.format("%s  (%d-%d · %s)", d.name, d.minLvl, d.maxLvl, d.tier), d.color[1], d.color[2], d.color[3])
    if d.isDungeon and d.zone then
        GameTooltip:AddLine("Located in " .. d.zone .. " (" .. d.cont .. ")", 0.58, 0.64, 0.72)
    end
    if r then
        GameTooltip:AddLine(" ")
        if r.inTargetZone and not d.isDungeon then
            GameTooltip:AddDoubleLine("From Here:", "You are already here!", 0.85, 0.90, 0.95, 0.20, 0.85, 0.56)
        elseif r.directSec then
            GameTooltip:AddDoubleLine("Direct from " .. r.curZone .. ":", Core.FormatDuration(r.directSec), 0.85, 0.90, 0.95, 0.22, 0.74, 0.97)
            for _, st in ipairs(r.directPath.steps) do
                GameTooltip:AddDoubleLine("  " .. st.fromName .. " -> " .. st.toName,
                    st.kind .. " · " .. Core.FormatDuration(st.sec, true) .. (st.cal and " (cal)" or ""),
                    0.70, 0.78, 0.86, 0.60, 0.68, 0.78)
            end
        end
        if r.hearthSec then
            local hTag = r.hearthReady and "READY" or ("CD " .. Core.FormatDuration(r.hearthCD, true))
            local hr, hg, hb = r.recommendHearth and 0.20 or 0.96, r.recommendHearth and 0.85 or 0.62, r.recommendHearth and 0.56 or 0.04
            GameTooltip:AddDoubleLine("Via Hearth (" .. r.bindName .. " · " .. hTag .. "):", Core.FormatDuration(r.hearthSec), 0.85, 0.90, 0.95, hr, hg, hb)
            for _, st in ipairs(r.hearthPath.steps) do
                GameTooltip:AddDoubleLine("  " .. st.fromName .. " -> " .. st.toName,
                    st.kind .. " · " .. Core.FormatDuration(st.sec, true),
                    0.70, 0.78, 0.86, 0.60, 0.68, 0.78)
            end
            if r.savesSec >= 25 then
                GameTooltip:AddLine("Chronometric Edge: Hearth saves " .. Core.FormatDuration(r.savesSec) .. "!", 0.20, 0.85, 0.56)
            end
        end
        if r.missingFPs and #r.missingFPs > 0 then
            GameTooltip:AddLine("Needs Flight Master(s): " .. table.concat(r.missingFPs, ", "), 0.96, 0.62, 0.04, true)
        elseif r.targetUnlocked == false then
            GameTooltip:AddLine("Target Flight Master not yet discovered on this character!", 0.96, 0.62, 0.04, true)
        end
        if r.pathDanger then
            local dl = r.pathDanger.level
            local dr, dg, db = (dl == "HOT") and 0.96 or ((dl == "ACTIVE") and 0.96 or 0.20),
                (dl == "HOT") and 0.36 or ((dl == "ACTIVE") and 0.62 or 0.85),
                (dl == "HOT") and 0.36 or ((dl == "ACTIVE") and 0.04 or 0.56)
            local rivNote = (r.pathDanger.rivals and r.pathDanger.rivals > 0) and (" · " .. r.pathDanger.rivals .. " Rival(s)") or ""
            GameTooltip:AddDoubleLine("Vigilance Route Danger:", dl .. " — " .. r.pathDanger.summary .. rivNote, 0.75, 0.82, 0.90, dr, dg, db)
        end
    end
    GameTooltip:AddLine(" ")
    if d.zoneTime and d.zoneTime > 0 then
        GameTooltip:AddDoubleLine("Total Time Spent Here:", Core.FormatDuration(d.zoneTime), 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    end
    if d.zoneXPHr then
        GameTooltip:AddDoubleLine("Your Empirical XP/hr:", Core.FormatXP(d.zoneXPHr) .. "/hr", 0.75, 0.82, 0.90, 0.22, 0.74, 0.97)
    end
    if d.paybackMin then
        GameTooltip:AddDoubleLine("Commute Payback vs. Here:", "~" .. tostring(d.paybackMin) .. " min of grinding", 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
    end
    if d.azIntel then
        if d.azIntel.avgGPH then
            GameTooltip:AddDoubleLine("AzMet Farm G/hr (" .. d.azIntel.sessions .. " runs):", Core.FormatGold(d.azIntel.avgGPH, true) .. "/hr", 0.75, 0.82, 0.90, 1.00, 0.84, 0.00)
        end
        if d.azIntel.topMobName and d.azIntel.topMobEV > 0 then
            GameTooltip:AddDoubleLine("AzMet Top Mob EV:", d.azIntel.topMobName .. " (" .. Core.FormatGold(d.azIntel.topMobEV, true) .. "/kill)", 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
        end
    end
    if d.vigTraffic then
        local tr = d.vigTraffic.curHourRate or d.vigTraffic.ratePerHr
        local vr, vg, vb = (tr >= 4) and 0.96 or ((tr >= 1) and 0.96 or 0.20),
            (tr >= 4) and 0.36 or ((tr >= 1) and 0.62 or 0.85),
            (tr >= 4) and 0.36 or ((tr >= 1) and 0.04 or 0.56)
        GameTooltip:AddDoubleLine("Vigilance Enemy Traffic:", string.format("%.1f foes/hr (%dm observed)", tr, d.vigTraffic.totalMins or 0), 0.75, 0.82, 0.90, vr, vg, vb)
    end
    GameTooltip:Show()
end

local function onSessionRowEnter(self)
    local s = self._sessData
    if not s then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(tostring(s.zone or "Session") .. "  (L" .. tostring(s.level or "?") .. ")", 0.20, 0.85, 0.56)
    GameTooltip:AddDoubleLine("Duration:", Core.FormatDuration(s.dur), 0.75, 0.82, 0.90, 1, 1, 1)
    GameTooltip:AddDoubleLine("XP Gained / Rate:", string.format("%s (%s/hr)", Core.FormatXP(s.xp), Core.FormatXP(s.xpHr)), 0.75, 0.82, 0.90, 0.22, 0.74, 0.97)
    GameTooltip:AddDoubleLine("Projected Gold / Rate:", string.format("%s (%s/hr)", Core.FormatGold(s.lootCopper), Core.FormatGold(s.gph, true)), 0.75, 0.82, 0.90, 1.00, 0.84, 0.00)
    GameTooltip:AddDoubleLine("Kills:", tostring(s.kills or 0), 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    GameTooltip:AddDoubleLine("Tempo Split:", string.format("%d%% Active · %d%% Transit · %d%% Town", s.activePct or 0, s.transitPct or 0, s.townPct or 0), 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
    GameTooltip:AddDoubleLine("Character:", tostring(s.char or "Player") .. " · " .. Core.FormatAgo(s.t), 0.58, 0.64, 0.72, 0.75, 0.82, 0.90)
    GameTooltip:Show()
end

local function onSessionDelClick(self)
    if CD.db and type(CD.db.sessions) == "table" and self._delIdx then
        table.remove(CD.db.sessions, self._delIdx)
        UI.Refresh()
    end
end

local function onFlightDelClick(self)
    if CD.db and type(CD.db.flightTimes) == "table" and self._delKey then
        CD.db.flightTimes[self._delKey] = nil
        UI.Refresh()
    end
end

local function onBoatMarkClick(self)
    if self._routeID then
        Tracker.MarkBoatDocked(self._routeID)
        UI.Refresh()
    end
end

local function onChronDelClick(self)
    if CD.db and type(CD.db.chronicle) == "table" and self._delIdx then
        table.remove(CD.db.chronicle, self._delIdx)
        UI.Refresh()
    end
end

-- =========================================================================
-- AZMET FARM HOTSPOTS MODAL (only reachable when AzerothMeteorologyBridge exists)
-- =========================================================================
local hotspotModal = nil
local hotspotAvail = false
local hotspotAvailT = 0
local HOTSPOT_AVAIL_RECHECK = 30
local HOTSPOT_MODAL_LIMIT = 10

local function refreshHotspotAvailability(force)
    -- AM Economy & Hotspots breaker OFF: never show HOTSPOTS (bypasses the 30s cache)
    if not Core.IsBreakerOn("bridgeAzMet") then
        hotspotAvail = false
        return false
    end
    local now = GetTime and GetTime() or time()
    if not force and (now - hotspotAvailT) < HOTSPOT_AVAIL_RECHECK then return hotspotAvail end
    hotspotAvailT = now
    hotspotAvail = Core.HasAMFarmBridge() and (#Core.GetAMFarmHotspots(1) > 0) or false
    return hotspotAvail
end

local function dangerRGB(level)
    if level == "HOT" then return COLORS.crimson end
    if level == "ACTIVE" then return COLORS.amber end
    return COLORS.emerald
end

local function onHotspotRowEnter(self)
    local e = self._spot
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(string.format("%s (%.1f, %.1f) — Farm Hotspot", e.zone, e.cx * 100, e.cy * 100), 1.00, 0.84, 0.00)
    GameTooltip:AddDoubleLine("Estimated farm value:", Core.FormatGold(e.dampedCopperPerHr, true) .. "/hr", 0.75, 0.82, 0.90, 1.00, 0.84, 0.00)
    if e.confidence < 1 then
        GameTooltip:AddDoubleLine("Raw (unconfirmed):", Core.FormatGold(e.rawCopperPerHr, true) .. "/hr", 0.75, 0.82, 0.90, 0.58, 0.64, 0.72)
    end
    GameTooltip:AddDoubleLine("Kills / hr:", string.format("%.0f", e.killsPerHr), 0.75, 0.82, 0.90, 0.22, 0.74, 0.97)
    GameTooltip:AddDoubleLine("Logged:", string.format("%d kills · %dm · %d%% confidence", e.kills, math.floor(e.activeSec / 60 + 0.5), math.floor(e.confidence * 100 + 0.5)),
        0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    if e.lastSeen and e.lastSeen > 0 then
        GameTooltip:AddDoubleLine("Last recorded kill:", Core.FormatAgo(e.lastSeen), 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    end
    if #e.topMobs > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Top Mobs (live EV / kill):", 0.58, 0.64, 0.72)
        for i = 1, #e.topMobs do
            local m = e.topMobs[i]
            GameTooltip:AddDoubleLine(string.format("  %s (%dx)", tostring(m.name), tonumber(m.kills) or 0),
                Core.FormatGold(tonumber(m.ev) or 0, true), 0.85, 0.90, 0.95, 0.20, 0.85, 0.56)
        end
    end
    GameTooltip:AddLine(" ")
    if e.travelSec then
        GameTooltip:AddDoubleLine(e.viaHearth and "Travel ETA (via Hearth):" or "Travel ETA (direct):", Core.FormatDuration(e.travelSec),
            0.85, 0.90, 0.95, 0.22, 0.74, 0.97)
        if e.routeSummary ~= "" then
            GameTooltip:AddLine(e.routeSummary, 0.60, 0.68, 0.78, true)
        end
    else
        GameTooltip:AddLine("No route found from your current location.", 0.58, 0.64, 0.72)
    end
    if e.farmBaseline then
        local b = e.farmBaseline
        GameTooltip:AddDoubleLine("AM current cell estimate:", Core.FormatGold(b.rate, true) .. "/hr", 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
        local sample = string.format("%d kills · %dm", b.kills, math.floor(b.activeSec / 60 + 0.5))
        if b.lastSeen and b.lastSeen > 0 then sample = sample .. " · " .. Core.FormatAgo(b.lastSeen) end
        GameTooltip:AddDoubleLine("Current cell sample:", sample, 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
    end
    if e.farmBreakEvenSec then
        GameTooltip:AddDoubleLine("Est. break-even vs here:", "~" .. Core.FormatDuration(e.farmBreakEvenSec) .. " farming", 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
        GameTooltip:AddLine("One-way travel opportunity cost; assumes both rates stay constant. Return travel and fees excluded.", 0.60, 0.68, 0.78, true)
    else
        GameTooltip:AddLine("Break-even unavailable: " .. (e.farmBreakEvenReason or "insufficient data") .. ".", 0.75, 0.82, 0.90, true)
    end
    if e.missingFPs and #e.missingFPs > 0 then
        GameTooltip:AddLine("Needs Flight Master(s): " .. table.concat(e.missingFPs, ", "), 0.96, 0.62, 0.04, true)
    end
    if e.danger then
        local dc = dangerRGB(e.danger.level)
        GameTooltip:AddDoubleLine("Vigilance Route Danger:", e.danger.level .. " — " .. e.danger.summary, 0.75, 0.82, 0.90, dc[1], dc[2], dc[3])
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Click ROUTE to drop a map pin here & plan the trip.", 0.58, 0.64, 0.72)
    GameTooltip:Show()
end

local function onHotspotRouteClick(self)
    local e = self._spot
    if not e then return end
    Travel.RouteToFarmHotspot(e)
    if hotspotModal then hotspotModal:Hide() end
    UI.OpenTab("COMPASS")
end

local function onHotspotCloseClick()
    if hotspotModal then hotspotModal:Hide() end
end

local function buildHotspotModal()
    if hotspotModal or not mainFrame then return hotspotModal end
    local f = mainFrame
    local m = CreateFrame("Frame", "ChronometryFarmHotspots", f, "BackdropTemplate")
    m:SetSize(600, 320)
    m:SetPoint("CENTER", f, "CENTER", 0, 0)
    m:SetFrameStrata("DIALOG")
    m:SetToplevel(true)
    m:EnableMouse(true)
    styleBox(m, COLORS.bg, COLORS.emerald)

    local hdr = CreateFrame("Frame", nil, m, "BackdropTemplate")
    hdr:SetHeight(26)
    hdr:SetPoint("TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", -1, -1)
    styleBox(hdr, COLORS.panel, COLORS.border)

    local ttl = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ttl:SetPoint("LEFT", 10, 0)
    ttl:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    ttl:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    ttl:SetText("FARM HOTSPOTS  |cff64748b// ESTIMATED VALUE + TRAVEL|r")

    local cb = makeButton(hdr, "×", 18, 18, onHotspotCloseClick)
    cb:SetPoint("RIGHT", -6, 0)

    local sub = hdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("RIGHT", cb, "LEFT", -8, 0)
    sub:SetFont(STANDARD_TEXT_FONT, 9, "")
    sub:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    m._sub = sub

    local colHdr = CreateFrame("Frame", nil, m)
    colHdr:SetHeight(20)
    colHdr:SetPoint("TOPLEFT", 8, -30)
    colHdr:SetPoint("TOPRIGHT", -28, -30)
    local function addCol(txt, x, w)
        local fs = colHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", x, 0)
        fs:SetWidth(w)
        fs:SetJustifyH("LEFT")
        fs:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
        fs:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
        fs:SetText(txt)
    end
    addCol("ZONE (MAP COORDS)", 6, 170)
    addCol("EST. VALUE/HR", 180, 86)
    addCol("KILLS · CONF", 270, 84)
    addCol("TRAVEL ETA", 358, 140)

    local ms = CreateFrame("ScrollFrame", nil, m, "UIPanelScrollFrameTemplate")
    ms:SetPoint("TOPLEFT", 8, -52)
    ms:SetPoint("BOTTOMRIGHT", -26, 8)
    if ms.SetClipsChildren then ms:SetClipsChildren(true) end
    local mc = CreateFrame("Frame", nil, ms)
    mc:SetSize(560, 1)
    ms:SetScrollChild(mc)
    m._content = mc
    m._rows = {}

    local empty = m:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    empty:SetPoint("CENTER", ms, "CENTER", 0, 0)
    empty:SetWidth(480)
    empty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    empty:SetText("No AzMet farm hotspots yet. Kill & loot 3+ mobs in one open-world spot and they will appear here.")
    m._empty = empty

    m:Hide()
    hotspotModal = m
    return m
end

local function populateHotspotModal(m)
    local list = Travel.GetRoutableFarmHotspots and Travel.GetRoutableFarmHotspots(HOTSPOT_MODAL_LIMIT) or {}
    hotspotAvail = (#list > 0)
    hotspotAvailT = GetTime and GetTime() or time()
    m._sub:SetText("from " .. Core.GetCurrentZone())

    for _, r in ipairs(m._rows) do r:Hide() end
    local rH = 40
    for i, e in ipairs(list) do
        local r = m._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, m._content, "BackdropTemplate")
            r:SetSize(560, rH)
            r:EnableMouse(true)
            r:SetScript("OnEnter", onHotspotRowEnter)
            r:SetScript("OnLeave", hideTooltip)

            r._zone = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._zone:SetPoint("LEFT", 6, 9)
            r._zone:SetWidth(170)
            r._zone:SetJustifyH("LEFT")
            r._zone:SetWordWrap(false)
            r._zone:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._gph = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._gph:SetPoint("LEFT", 180, 9)
            r._gph:SetWidth(86)
            r._gph:SetJustifyH("LEFT")
            r._gph:SetWordWrap(false)
            r._gph:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")

            r._kills = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._kills:SetPoint("LEFT", 270, 9)
            r._kills:SetWidth(84)
            r._kills:SetJustifyH("LEFT")
            r._kills:SetWordWrap(false)
            r._kills:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._eta = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._eta:SetPoint("LEFT", 358, 9)
            r._eta:SetWidth(140)
            r._eta:SetJustifyH("LEFT")
            r._eta:SetWordWrap(false)
            r._eta:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._breakEven = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._breakEven:SetPoint("LEFT", 6, -10)
            r._breakEven:SetWidth(480)
            r._breakEven:SetJustifyH("LEFT")
            r._breakEven:SetWordWrap(false)
            r._breakEven:SetFont(STANDARD_TEXT_FONT, 9, "")

            local rb = makeButton(r, "ROUTE", 50, 18, onHotspotRouteClick)
            rb:SetPoint("RIGHT", -4, 0)
            rb._label:SetFont(STANDARD_TEXT_FONT, 8, "")
            r._routeBtn = rb
            m._rows[i] = r
        end

        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rH + 2))
        local bc = (e.danger and e.danger.level == "HOT") and COLORS.crimson or ((i == 1) and COLORS.gold or COLORS.border)
        styleBox(r, COLORS.panel, bc)

        r._zone:SetText(string.format("|cffffffff%s|r |cff64748b(%.0f, %.0f)|r", e.zone, e.cx * 100, e.cy * 100))
        r._gph:SetText("|cffffd700" .. Core.FormatGold(e.dampedCopperPerHr, true) .. "/h|r")
        local confPct = math.floor(e.confidence * 100 + 0.5)
        local confHex = (confPct >= 100) and "|cff34d399" or "|cfff59e0b"
        r._kills:SetText(string.format("|cffe2e8f0%dk|r · %s%d%%|r", e.kills, confHex, confPct))

        if e.travelSec then
            local etaHex = "|cffffffff"
            if e.danger and e.danger.level == "HOT" then etaHex = "|cfff87171"
            elseif e.danger and e.danger.level == "ACTIVE" then etaHex = "|cfff59e0b" end
            local tag = e.sameZone and " |cff38bdf8here|r" or (e.viaHearth and " |cff34d399hearth|r" or "")
            r._eta:SetText(etaHex .. Core.FormatDuration(e.travelSec, true) .. "|r" .. tag)
        else
            r._eta:SetText("|cff64748b--|r")
        end
        if e.farmBreakEvenSec then
            r._breakEven:SetText("|cff34d399Est. break-even vs here: ~" .. Core.FormatDuration(e.farmBreakEvenSec, true) .. " farming|r")
        else
            r._breakEven:SetText("|cff94a3b8Break-even unavailable: " .. (e.farmBreakEvenReason or "insufficient data") .. "|r")
        end

        r._spot = e
        r._routeBtn._spot = e
        r:Show()
    end
    m._content:SetHeight(math.max(1, #list * (rH + 2)))
    m._empty:SetShown(#list == 0)
end

local function onHotspotBtnClick()
    local m = buildHotspotModal()
    if not m then return end
    if m:IsShown() then
        m:Hide()
        return
    end
    populateHotspotModal(m)
    m:Show()
end

local function onHotspotBtnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("Farm Hotspots (Azeroth Meteorology)", 1.00, 0.84, 0.00)
    GameTooltip:AddLine("Estimated farm value, travel ETA and break-even vs your current AM cell, with 1-click routing.", 0.85, 0.90, 0.95, true)
    GameTooltip:AddLine("/chron heat prints the top 5 in chat.", 0.58, 0.64, 0.72)
    GameTooltip:Show()
end

local function makeKPICard(parent, title, accent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    styleBox(c, COLORS.panel, COLORS.border)
    local t = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t:SetPoint("TOPLEFT", 8, -6)
    t:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
    t:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    t:SetText(title)
    local v = c:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    v:SetPoint("TOPLEFT", 8, -19)
    v:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
    v:SetTextColor(accent[1], accent[2], accent[3], 1)
    local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    s:SetPoint("BOTTOMLEFT", 8, 6)
    s:SetPoint("RIGHT", -6, 0)
    s:SetJustifyH("LEFT")
    s:SetWordWrap(false)
    s:SetFont(STANDARD_TEXT_FONT, 9, "")
    s:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    c._val = v
    c._sub = s
    return c
end

-- Breaker Panel palette (single table keeps the main chunk's local count low)
local BRK = {
    onTrack   = { 0.10, 0.56, 0.34, 0.95 },
    onBorder  = { 0.20, 0.85, 0.52, 1 },
    offTrack  = { 0.16, 0.18, 0.22, 0.95 },
    offBorder = { 0.35, 0.38, 0.44, 0.90 },
    bg        = { 0.028, 0.040, 0.046, 0.97 },  -- obsidian
    hdrBg     = { 0.040, 0.090, 0.072, 0.98 },  -- deep emerald
    edge      = { 0.12, 0.42, 0.30, 1.00 },
    card      = { 0.055, 0.075, 0.098, 0.95 },
    cardHi    = { 0.065, 0.120, 0.105, 0.98 },
    gear      = { 0.76, 0.88, 0.83, 1 },        -- emerald-tinted silver
    gearHot   = { 0.30, 1.00, 0.66, 1 },        -- bright emerald
}

-- Header gear (Breaker Panel) handlers: hoisted, shared, no per-build closures
local function hdrGear_OnClick()
    if UI.ToggleBreakerPanel then UI.ToggleBreakerPanel() end
end

local function hdrGear_OnEnter(self)
    if self._tex then self._tex:SetVertexColor(BRK.gearHot[1], BRK.gearHot[2], BRK.gearHot[3], 1) end
    self:SetBackdropBorderColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:AddLine("Breaker Panel", 0.20, 0.85, 0.56)
    GameTooltip:AddLine("Flip any Chronometry module ON or OFF.", 0.85, 0.90, 0.95, true)
    GameTooltip:AddLine("/chron breakers", 0.50, 0.58, 0.68)
    GameTooltip:Show()
end

local function hdrGear_OnLeave(self)
    if self._tex then self._tex:SetVertexColor(BRK.gear[1], BRK.gear[2], BRK.gear[3], 1) end
    self:SetBackdropBorderColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], 1)
    GameTooltip:Hide()
end

local function buildMainFrame()
    if mainFrame then return mainFrame end
    local f = CreateFrame("Frame", "ChronometryFrame", UIParent, "BackdropTemplate")
    f:SetSize(780, 500)
    local pos = (CD.settings and CD.settings.windowPos) or { point = "CENTER", x = 0, y = 20 }
    f:SetPoint(pos.point or "CENTER", UIParent, pos.point or "CENTER", pos.x or 0, pos.y or 20)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local pt, _, _, x, y = self:GetPoint()
        if CD.settings then
            CD.settings.windowPos = { point = pt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
        end
    end)
    styleBox(f, COLORS.bg, COLORS.emerald)
    tinsert(UISpecialFrames, "ChronometryFrame")

    -- Header Bar
    local hdr = CreateFrame("Frame", nil, f, "BackdropTemplate")
    hdr:SetHeight(32)
    hdr:SetPoint("TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", -1, -1)
    styleBox(hdr, COLORS.panel, COLORS.border)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", 12, 0)
    title:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    title:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
    title:SetText("CHRONOMETRY  |cff64748b// WAYFINDING, ROUTES & EFFICIENCY  v" .. CD.VERSION .. "|r")

    local closeBtn = makeButton(hdr, "×", 22, 20, function() f:Hide() end)
    closeBtn:SetPoint("RIGHT", -6, 0)

    -- Breaker Panel gear (22x20, 4px left of close); session/widget/boat buttons chain off it
    local gearBtn = CreateFrame("Button", nil, hdr, "BackdropTemplate")
    gearBtn:SetSize(22, 20)
    gearBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    styleBox(gearBtn, COLORS.panel, COLORS.border)
    local gearTex = gearBtn:CreateTexture(nil, "ARTWORK")
    gearTex:SetSize(14, 14)
    gearTex:SetPoint("CENTER", 0, 0)
    gearTex:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gearTex:SetVertexColor(BRK.gear[1], BRK.gear[2], BRK.gear[3], 1)
    gearBtn._tex = gearTex
    gearBtn:RegisterForClicks("LeftButtonUp")
    gearBtn:SetScript("OnClick", hdrGear_OnClick)
    gearBtn:SetScript("OnEnter", hdrGear_OnEnter)
    gearBtn:SetScript("OnLeave", hdrGear_OnLeave)
    f._gearBtn = gearBtn

    local sessHdrBtn = makeButton(hdr, "START SESSION", 104, 20, function()
        if Tracker.IsSessionActive() then
            Tracker.StopSession()
        else
            Tracker.StartSession()
        end
        UI.Refresh()
    end)
    sessHdrBtn:SetPoint("RIGHT", gearBtn, "LEFT", -6, 0)
    f._sessHdrBtn = sessHdrBtn

    local widgetHdrBtn = makeButton(hdr, "WIDGET", 62, 20, function()
        UI.ToggleWidget()
    end)
    widgetHdrBtn:SetPoint("RIGHT", sessHdrBtn, "LEFT", -6, 0)
    f._widgetHdrBtn = widgetHdrBtn

    local dockHdrBtn = makeButton(hdr, "BOAT HUD", 68, 20, function()
        UI.ToggleDockPill()
    end)
    dockHdrBtn:SetPoint("RIGHT", widgetHdrBtn, "LEFT", -6, 0)
    dockHdrBtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Floating Boat & Zeppelin Countdown HUD", 0.22, 0.74, 0.97)
        GameTooltip:AddLine("Toggle a compact floating timer pill on/off (/chron dock).", 0.85, 0.90, 0.95, true)
        GameTooltip:AddLine("Shift-drag to move. Click 'Mark Docked' when a boat arrives.", 0.58, 0.64, 0.72, true)
        GameTooltip:Show()
    end)
    dockHdrBtn:HookScript("OnLeave", hideTooltip)
    f._dockHdrBtn = dockHdrBtn

    -- Top Nav Tabs
    local tabBar = CreateFrame("Frame", nil, f)
    tabBar:SetHeight(24)
    tabBar:SetPoint("TOPLEFT", 10, -40)
    tabBar:SetPoint("TOPRIGHT", -10, -40)

    local tabDefs = {
        { id = "COMPASS",   label = "ZONE COMPASS",     w = 102 },
        { id = "SESSIONS",  label = "TEMPO & SESSIONS", w = 116 },
        { id = "ROUTES",    label = "FLIGHTS & BOATS",  w = 108 },
        { id = "CHRONICLE", label = "CHRONICLE",        w = 84 },
        { id = "QUESTING",  label = "QUESTING",         w = 76 },
        { id = "GOALS",     label = "GOALS",            w = 66 },
    }
    f._tabs = {}
    local prevT = nil
    for _, td in ipairs(tabDefs) do
        local tb = makeButton(tabBar, td.label, td.w, 22, function()
            activeTab = td.id
            UI.Refresh()
        end)
        if not prevT then tb:SetPoint("LEFT", 0, 0) else tb:SetPoint("LEFT", prevT, "RIGHT", 4, 0) end
        f._tabs[td.id] = tb
        prevT = tb
    end

    local zoneMapBtn = makeButton(tabBar, "ZONE MAP", 74, 22, function()
        if CD.ZoneHeat then CD.ZoneHeat.Toggle() end
    end)
    zoneMapBtn:SetPoint("LEFT", prevT, "RIGHT", 8, 0)
    zoneMapBtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Chronicle zone-time map", 0.20, 0.85, 0.56)
        GameTooltip:AddLine("Toggle the shared Chronicle ledger overlay on Kalimdor and Eastern Kingdoms. Use /chron zonemap status for diagnostics.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    zoneMapBtn:HookScript("OnLeave", hideTooltip)
    f._zoneMapBtn = zoneMapBtn

    local statusLbl = tabBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusLbl:SetPoint("LEFT", zoneMapBtn, "RIGHT", 6, 0)
    statusLbl:SetPoint("RIGHT", -2, 0)
    statusLbl:SetJustifyH("RIGHT")
    statusLbl:SetWordWrap(false)
    statusLbl:SetFont(STANDARD_TEXT_FONT, 9, "")
    statusLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    f._statusLbl = statusLbl

    -- =====================================================================
    -- TAB 1: ZONE & DUNGEON COMPASS
    -- =====================================================================
    local pComp = CreateFrame("Frame", nil, f)
    pComp:SetPoint("TOPLEFT", 10, -70)
    pComp:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pComp = pComp

    local cBar = CreateFrame("Frame", nil, pComp, "BackdropTemplate")
    cBar:SetHeight(28)
    cBar:SetPoint("TOPLEFT", 0, 0)
    cBar:SetPoint("TOPRIGHT", 0, 0)
    styleBox(cBar, COLORS.panel, COLORS.border)

    local btnZones = makeButton(cBar, "ZONES", 64, 20, function()
        compassMode = "ZONES"
        UI.Refresh()
    end)
    btnZones:SetPoint("LEFT", 6, 0)
    local btnDungs = makeButton(cBar, "DUNGEONS", 78, 20, function()
        compassMode = "DUNGEONS"
        UI.Refresh()
    end)
    btnDungs:SetPoint("LEFT", btnZones, "RIGHT", 4, 0)

    local btnFilter = makeButton(cBar, "IN-RANGE", 76, 20, function()
        compassInRangeOnly = not compassInRangeOnly
        UI.Refresh()
    end)
    btnFilter:SetPoint("LEFT", btnDungs, "RIGHT", 10, 0)

    -- AzMet Farm Hotspots (hidden unless AzerothMeteorologyBridge exists AND has hotspots)
    local btnHot = makeButton(cBar, "HOTSPOTS", 70, 20, onHotspotBtnClick)
    btnHot:SetPoint("LEFT", btnFilter, "RIGHT", 10, 0)
    btnHot._label:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    btnHot:HookScript("OnEnter", onHotspotBtnEnter)
    btnHot:HookScript("OnLeave", hideTooltip)
    btnHot:Hide()
    pComp._btnHot = btnHot

    local cHearthLbl = cBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cHearthLbl:SetPoint("RIGHT", -8, 0)
    cHearthLbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    pComp._btnZones = btnZones
    pComp._btnDungs = btnDungs
    pComp._btnFilter = btnFilter
    pComp._hearthLbl = cHearthLbl

    -- Live World Map Pin (Ctrl+Click) Route Banner (auto-shows when a map pin is active)
    local pinBar = CreateFrame("Frame", nil, pComp, "BackdropTemplate")
    pinBar:SetHeight(40)
    pinBar:SetPoint("TOPLEFT", 0, -32)
    pinBar:SetPoint("TOPRIGHT", 0, -32)
    pinBar:EnableMouse(true)
    styleBox(pinBar, COLORS.panelHi, COLORS.cyan)

    local pinTop = pinBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pinTop:SetPoint("TOPLEFT", 8, -5)
    pinTop:SetPoint("RIGHT", -68, 0)
    pinTop:SetJustifyH("LEFT")
    pinTop:SetWordWrap(false)
    pinTop:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    pinBar._top = pinTop

    local pinBot = pinBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pinBot:SetPoint("BOTTOMLEFT", 8, 5)
    pinBot:SetPoint("RIGHT", -68, 0)
    pinBot:SetJustifyH("LEFT")
    pinBot:SetWordWrap(false)
    pinBot:SetFont(STANDARD_TEXT_FONT, 9, "")
    pinBar._bot = pinBot

    local pinClearBtn = makeButton(pinBar, "Clear Pin", 58, 20, function()
        if C_Map and C_Map.ClearUserWaypoint then
            pcall(C_Map.ClearUserWaypoint)
        end
        UI.Refresh()
    end)
    pinClearBtn:SetPoint("RIGHT", -6, 0)
    pinClearBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")

    pinBar:SetScript("OnEnter", function(self)
        local pr = self._pinRoute
        if not pr or not pr.pin then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:AddLine(string.format("World Map Pin: %s (%.1f, %.1f)", pr.pin.zone, pr.pin.x * 100, pr.pin.y * 100), 0.22, 0.74, 0.97)
        GameTooltip:AddDoubleLine("Assumed Travel Speed:", string.format("%.1f yd/s (%s)", pr.speedYd or 7.0, (pr.speedYd or 7) >= 13 and "Epic Mount" or ((pr.speedYd or 7) >= 10 and "60% Mount" or "On Foot")), 0.75, 0.82, 0.90, 0.89, 0.92, 0.96)
        if pr.directSec then
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine("Direct Route:", Core.FormatDuration(pr.directSec), 0.85, 0.90, 0.95, 0.22, 0.74, 0.97)
            for _, st in ipairs(pr.directSteps or {}) do
                GameTooltip:AddDoubleLine("  " .. st.fromName .. " -> " .. st.toName, st.kind .. " · " .. Core.FormatDuration(st.sec, true), 0.70, 0.78, 0.86, 0.60, 0.68, 0.78)
            end
        end
        if pr.hearthSec then
            GameTooltip:AddLine(" ")
            local hTag = pr.hearthReady and "READY" or ("CD " .. Core.FormatDuration(pr.hearthCD, true))
            GameTooltip:AddDoubleLine("Via Hearth (" .. pr.bindName .. " · " .. hTag .. "):", Core.FormatDuration(pr.hearthSec), 0.85, 0.90, 0.95, 0.20, 0.85, 0.56)
            for _, st in ipairs(pr.hearthSteps or {}) do
                GameTooltip:AddDoubleLine("  " .. st.fromName .. " -> " .. st.toName, st.kind .. " · " .. Core.FormatDuration(st.sec, true), 0.70, 0.78, 0.86, 0.60, 0.68, 0.78)
            end
        end
        if pr.directMissing and #pr.directMissing > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Needs Flight Master(s): " .. table.concat(pr.directMissing, ", "), 0.96, 0.62, 0.04, true)
        end
        if pr.danger then
            GameTooltip:AddLine(" ")
            local dl = pr.danger.level
            local dr, dg, db = (dl == "HOT") and 0.96 or ((dl == "ACTIVE") and 0.96 or 0.20),
                (dl == "HOT") and 0.36 or ((dl == "ACTIVE") and 0.62 or 0.85),
                (dl == "HOT") and 0.36 or ((dl == "ACTIVE") and 0.04 or 0.56)
            GameTooltip:AddDoubleLine("Vigilance Path Danger:", dl .. " — " .. pr.danger.summary, 0.75, 0.82, 0.90, dr, dg, db)
            if pr.danger.rivals and pr.danger.rivals > 0 then
                GameTooltip:AddLine(pr.danger.rivals .. " Rival(s) previously spotted along this route!", 1.00, 0.84, 0.00)
            end
        end
        GameTooltip:Show()
    end)
    pinBar:SetScript("OnLeave", hideTooltip)
    pinBar:Hide()
    pComp._pinBar = pinBar

    -- Column header strip
    local cHdr = CreateFrame("Frame", nil, pComp)
    cHdr:SetHeight(18)
    cHdr:SetPoint("TOPLEFT", 0, -32)
    cHdr:SetPoint("TOPRIGHT", -24, -32)
    pComp._cHdr = cHdr
    local function addCol(txt, x, align, w)
        local fs = cHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", x, 0)
        if w then fs:SetWidth(w) end
        fs:SetJustifyH(align or "LEFT")
        fs:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
        fs:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
        fs:SetText(txt)
    end
    addCol("DESTINATION (LVL)", 8, "LEFT", 185)
    addCol("DIRECT (HERE)", 202, "LEFT", 95)
    addCol("VIA HEARTH", 302, "LEFT", 128)
    addCol("XP/HR · G/HR", 438, "LEFT", 140)
    addCol("PAYBACK / PVP", 585, "LEFT", 145)

    local cScroll = CreateFrame("ScrollFrame", nil, pComp, "UIPanelScrollFrameTemplate")
    cScroll:SetPoint("TOPLEFT", 0, -52)
    cScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if cScroll.SetClipsChildren then cScroll:SetClipsChildren(true) end
    local cContent = CreateFrame("Frame", nil, cScroll)
    cContent:SetSize(732, 1)
    cScroll:SetScrollChild(cContent)
    pComp._cScroll = cScroll
    pComp._content = cContent
    pComp._rows = {}

    -- =====================================================================
    -- TAB 2: TEMPO METER & EFFICIENCY SESSIONS
    -- =====================================================================
    local pSess = CreateFrame("Frame", nil, f)
    pSess:SetPoint("TOPLEFT", 10, -70)
    pSess:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pSess = pSess

    local kpiW = 184
    local kpi1 = makeKPICard(pSess, "LIVE XP / HOUR", COLORS.cyan)
    kpi1:SetSize(kpiW, 56)
    kpi1:SetPoint("TOPLEFT", 0, 0)
    local kpi2 = makeKPICard(pSess, "PROJECTED GOLD / HR", COLORS.gold)
    kpi2:SetSize(kpiW, 56)
    kpi2:SetPoint("LEFT", kpi1, "RIGHT", 8, 0)
    local kpi3 = makeKPICard(pSess, "CHRONOMETRY TEMPO", COLORS.emerald)
    kpi3:SetSize(kpiW, 56)
    kpi3:SetPoint("LEFT", kpi2, "RIGHT", 8, 0)
    local kpi4 = makeKPICard(pSess, "RESTED & KILLS TO DING", COLORS.amber)
    kpi4:SetSize(kpiW, 56)
    kpi4:SetPoint("LEFT", kpi3, "RIGHT", 8, 0)
    pSess._kpis = { kpi1, kpi2, kpi3, kpi4 }

    -- 3-Segment Horizontal Tempo Bar (Active / Transit / Town)
    local tempoBox = CreateFrame("Frame", nil, pSess, "BackdropTemplate")
    tempoBox:SetHeight(24)
    tempoBox:SetPoint("TOPLEFT", 0, -64)
    tempoBox:SetPoint("TOPRIGHT", 0, -64)
    styleBox(tempoBox, COLORS.panel, COLORS.border)

    local tAct = tempoBox:CreateTexture(nil, "ARTWORK")
    tAct:SetPoint("TOPLEFT", 1, -1)
    tAct:SetPoint("BOTTOMLEFT", 1, 1)
    tAct:SetColorTexture(0.20, 0.85, 0.56, 0.55)
    local tTrn = tempoBox:CreateTexture(nil, "ARTWORK")
    tTrn:SetPoint("TOPLEFT", tAct, "TOPRIGHT", 0, 0)
    tTrn:SetPoint("BOTTOMLEFT", tAct, "BOTTOMRIGHT", 0, 0)
    tTrn:SetColorTexture(0.22, 0.74, 0.97, 0.50)
    local tTwn = tempoBox:CreateTexture(nil, "ARTWORK")
    tTwn:SetPoint("TOPLEFT", tTrn, "TOPRIGHT", 0, 0)
    tTwn:SetPoint("BOTTOMLEFT", tTrn, "BOTTOMRIGHT", 0, 0)
    tTwn:SetColorTexture(0.96, 0.62, 0.04, 0.45)

    local tLbl = tempoBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tLbl:SetPoint("CENTER", 0, 0)
    tLbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    tempoBox._act = tAct
    tempoBox._trn = tTrn
    tempoBox._twn = tTwn
    tempoBox._lbl = tLbl
    pSess._tempoBox = tempoBox

    local sTitle = pSess:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sTitle:SetPoint("TOPLEFT", 2, -96)
    sTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    sTitle:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    sTitle:SetText("SAVED EFFICIENCY SESSIONS (START/STOP VIA HEADER OR /CHRON START)")

    local sScroll = CreateFrame("ScrollFrame", nil, pSess, "UIPanelScrollFrameTemplate")
    sScroll:SetPoint("TOPLEFT", 0, -112)
    sScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if sScroll.SetClipsChildren then sScroll:SetClipsChildren(true) end
    local sContent = CreateFrame("Frame", nil, sScroll)
    sContent:SetSize(732, 1)
    sScroll:SetScrollChild(sContent)
    pSess._content = sContent
    pSess._rows = {}

    local sEmpty = pSess:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sEmpty:SetPoint("CENTER", sScroll, "CENTER", 0, 0)
    sEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    sEmpty:SetText("No saved sessions yet. Click START SESSION before a grind run to log XP/hr, G/hr & Tempo.")
    pSess._empty = sEmpty

    -- =====================================================================
    -- TAB 3: FLIGHTS & BOATS (Cycle Clock + Learned Flight Times)
    -- =====================================================================
    local pRoutes = CreateFrame("Frame", nil, f)
    pRoutes:SetPoint("TOPLEFT", 10, -70)
    pRoutes:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pRoutes = pRoutes

    local bTitle = pRoutes:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bTitle:SetPoint("TOPLEFT", 2, -2)
    bTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    bTitle:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
    bTitle:SetText("BOAT, TRAM & ZEPPELIN ORACLE (AUTO-CALIBRATES ON CROSSING OR CLICK 'MARK DOCKED')")
    pRoutes._boatCards = {}

    local fTitle = pRoutes:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fTitle:SetPoint("TOPLEFT", 2, -162)
    fTitle:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    fTitle:SetTextColor(COLORS.cyan[1], COLORS.cyan[2], COLORS.cyan[3], 1)
    fTitle:SetText("MEASURED FLIGHT PATH TIMERS (SELF-CALIBRATED FROM YOUR FLIGHTS)")

    local altFpModal = nil
    local function toggleAltFPMatrix()
        if altFpModal and altFpModal:IsShown() then
            altFpModal:Hide()
            return
        end
        local mx = Travel.GetAllCharFPMatrix and Travel.GetAllCharFPMatrix() or { chars = {}, hubs = {}, totalAvail = 0 }
        if not altFpModal then
            local m = CreateFrame("Frame", "ChronometryAltFPMatrix", f, "BackdropTemplate")
            m:SetSize(560, 380)
            m:SetPoint("CENTER", f, "CENTER", 0, 0)
            m:SetFrameStrata("DIALOG")
            m:SetToplevel(true)
            m:EnableMouse(true)
            styleBox(m, COLORS.bg, COLORS.emerald)

            local hdr = CreateFrame("Frame", nil, m, "BackdropTemplate")
            hdr:SetHeight(26)
            hdr:SetPoint("TOPLEFT", 1, -1)
            hdr:SetPoint("TOPRIGHT", -1, -1)
            styleBox(hdr, COLORS.panel, COLORS.border)

            local ttl = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            ttl:SetPoint("LEFT", 10, 0)
            ttl:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            ttl:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
            ttl:SetText("CROSS-ALT FLIGHT MASTER MATRIX")
            m._ttl = ttl

            local cb = makeButton(hdr, "×", 18, 18, function() m:Hide() end)
            cb:SetPoint("RIGHT", -6, 0)

            local colHdr = CreateFrame("Frame", nil, m)
            colHdr:SetHeight(20)
            colHdr:SetPoint("TOPLEFT", 8, -30)
            colHdr:SetPoint("TOPRIGHT", -28, -30)
            m._colHdr = colHdr
            m._charHdrs = {}

            local ms = CreateFrame("ScrollFrame", nil, m, "UIPanelScrollFrameTemplate")
            ms:SetPoint("TOPLEFT", 8, -52)
            ms:SetPoint("BOTTOMRIGHT", -26, 8)
            if ms.SetClipsChildren then ms:SetClipsChildren(true) end
            local mc = CreateFrame("Frame", nil, ms)
            mc:SetSize(520, 1)
            ms:SetScrollChild(mc)
            m._content = mc
            m._rows = {}
            altFpModal = m
        end

        local showChars = math.min(4, #mx.chars)
        local charColW = 76
        local nameColW = 508 - (showChars * charColW)
        if altFpModal._ttl then
            local extraChars = #mx.chars - showChars
            altFpModal._ttl:SetText("CROSS-ALT FLIGHT MASTER MATRIX"
                .. (extraChars > 0 and string.format("  |cff94a3b8(+%d more)|r", extraChars) or ""))
        end

        for _, lbl in ipairs(altFpModal._charHdrs) do lbl:Hide() end
        if not altFpModal._hubColLbl then
            local hl = altFpModal._colHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            hl:SetPoint("LEFT", 4, 0)
            hl:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
            hl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
            hl:SetText("FLIGHT MASTER HUB (ZONE)")
            altFpModal._hubColLbl = hl
        end
        for c = 1, showChars do
            local ch = altFpModal._charHdrs[c]
            if not ch then
                ch = altFpModal._colHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                ch:SetWidth(charColW - 4)
                ch:SetJustifyH("CENTER")
                ch:SetWordWrap(false)
                ch:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
                altFpModal._charHdrs[c] = ch
            end
            local cInfo = mx.chars[c]
            ch:ClearAllPoints()
            ch:SetPoint("LEFT", nameColW + (c - 1) * charColW, 0)
            ch:SetTextColor(cInfo.isCurrent and COLORS.emerald[1] or COLORS.cyan[1], cInfo.isCurrent and COLORS.emerald[2] or COLORS.cyan[2], cInfo.isCurrent and COLORS.emerald[3] or COLORS.cyan[3], 1)
            ch:SetText(string.format("%s (%d)", cInfo.name:sub(1, 7), cInfo.count))
            ch:Show()
        end

        for _, r in ipairs(altFpModal._rows) do r:Hide() end
        local rH = 22
        for i, h in ipairs(mx.hubs) do
            local r = altFpModal._rows[i]
            if not r then
                r = CreateFrame("Frame", nil, altFpModal._content, "BackdropTemplate")
                r:SetSize(520, rH)
                r._hub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r._hub:SetPoint("LEFT", 6, 0)
                r._hub:SetJustifyH("LEFT")
                r._hub:SetWordWrap(false)
                r._hub:SetFont(STANDARD_TEXT_FONT, 9, "")
                r._cells = {}
                altFpModal._rows[i] = r
            end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -(i - 1) * (rH + 2))
            styleBox(r, COLORS.panel, COLORS.border)
            r._hub:SetWidth(nameColW - 10)
            local zNote = (h.zone and h.zone ~= "" and h.zone ~= h.name) and (" · " .. h.zone) or ""
            r._hub:SetText(string.format("|cffffffff%s|r|cff64748b%s|r", h.name, zNote))
            for c = 1, 4 do
                local cell = r._cells[c]
                if not cell then
                    cell = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    cell:SetWidth(charColW - 4)
                    cell:SetJustifyH("CENTER")
                    cell:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
                    r._cells[c] = cell
                end
                if c <= showChars then
                    cell:ClearAllPoints()
                    cell:SetPoint("LEFT", nameColW + (c - 1) * charColW, 0)
                    local cInfo = mx.chars[c]
                    local altCode = (cInfo.faction == "Horde") and "H" or "A"
                    if h.fac ~= "N" and cInfo.faction and h.fac ~= altCode then
                        cell:SetText("|cff334155n/a|r") -- other-faction hub; not counted for this alt
                    else
                        local known = cInfo.map[h.id] == true
                        cell:SetText(known and "|cff34d399OK|r" or "|cff475569--|r")
                    end
                    cell:Show()
                else
                    cell:Hide()
                end
            end
            r:Show()
        end
        altFpModal._content:SetHeight(math.max(1, #mx.hubs * (rH + 2)))
        altFpModal:Show()
    end

    local fpHit = CreateFrame("Button", nil, pRoutes)
    fpHit:SetSize(250, 18)
    fpHit:SetPoint("TOPRIGHT", -24, -159)
    fpHit:EnableMouse(true)
    local fpLbl = fpHit:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fpLbl:SetPoint("RIGHT", 0, 0)
    fpLbl:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    fpHit:SetScript("OnClick", toggleAltFPMatrix)
    fpHit:SetScript("OnEnter", function(self)
        local sm = Travel.GetDiscoveredFPSummary and Travel.GetDiscoveredFPSummary() or nil
        if not sm then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        local _, charName = Core.GetPlayerKey()
        GameTooltip:AddLine("Discovered Flight Masters — " .. tostring(charName), 0.20, 0.85, 0.56)
        if not sm.scanned then
            GameTooltip:AddLine("Open any Flight Master once on this character to record unlocked nodes.", 0.85, 0.90, 0.95, true)
        else
            GameTooltip:AddDoubleLine("Unlocked:", string.format("%d / %d", sm.unlockedCount, sm.totalCount), 0.75, 0.82, 0.90, 0.20, 0.85, 0.56)
            if #sm.missing > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Missing Flight Masters:", 0.96, 0.62, 0.04)
                for i = 1, math.min(10, #sm.missing) do
                    local m = sm.missing[i]
                    GameTooltip:AddDoubleLine("  " .. m.name, m.zone .. " (" .. m.cont .. ")", 0.85, 0.90, 0.95, 0.58, 0.64, 0.72)
                end
                if #sm.missing > 10 then
                    GameTooltip:AddLine("  ...and " .. (#sm.missing - 10) .. " more", 0.58, 0.64, 0.72)
                end
            else
                GameTooltip:AddLine("Every faction Flight Master unlocked!", 0.20, 0.85, 0.56)
            end
        end
        local mx = Travel.GetAllCharFPMatrix and Travel.GetAllCharFPMatrix() or nil
        if mx and #mx.chars > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("All Characters Tracked:", 0.22, 0.74, 0.97)
            for _, c in ipairs(mx.chars) do
                GameTooltip:AddDoubleLine("  " .. c.name, string.format("%d / %d", c.count, c.total or mx.totalAvail),
                    0.85, 0.90, 0.95, c.isCurrent and 0.20 or 0.75, c.isCurrent and 0.85 or 0.82, c.isCurrent and 0.56 or 0.90)
            end
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Click: Open Cross-Alt Flight Master Matrix (/chron fps all)", 0.58, 0.64, 0.72)
        GameTooltip:Show()
    end)
    fpHit:SetScript("OnLeave", hideTooltip)
    pRoutes._fpLbl = fpLbl

    local fScroll = CreateFrame("ScrollFrame", nil, pRoutes, "UIPanelScrollFrameTemplate")
    fScroll:SetPoint("TOPLEFT", 0, -178)
    fScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if fScroll.SetClipsChildren then fScroll:SetClipsChildren(true) end
    local fContent = CreateFrame("Frame", nil, fScroll)
    fContent:SetSize(732, 1)
    fScroll:SetScrollChild(fContent)
    pRoutes._fContent = fContent
    pRoutes._fRows = {}

    local fEmpty = pRoutes:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fEmpty:SetPoint("CENTER", fScroll, "CENTER", 0, 0)
    fEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    fEmpty:SetText("No flight paths measured yet. Take any Flight Master route — Chronometry times it automatically!")
    pRoutes._fEmpty = fEmpty

    -- =====================================================================
    -- TAB 4: CHRONICLE (Zone Time Ledger + Level-Up Autobiography)
    -- =====================================================================
    local pChron = CreateFrame("Frame", nil, f)
    pChron:SetPoint("TOPLEFT", 10, -70)
    pChron:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pChron = pChron

    local zHdr = pChron:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zHdr:SetPoint("TOPLEFT", 2, -2)
    zHdr:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    zHdr:SetTextColor(COLORS.cyan[1], COLORS.cyan[2], COLORS.cyan[3], 1)
    zHdr:SetText("TIME SPENT & EMPIRICAL PACE BY ZONE")

    local zScroll = CreateFrame("ScrollFrame", nil, pChron, "UIPanelScrollFrameTemplate")
    zScroll:SetPoint("TOPLEFT", 0, -18)
    zScroll:SetPoint("BOTTOMLEFT", 0, 0)
    zScroll:SetWidth(356)
    if zScroll.SetClipsChildren then zScroll:SetClipsChildren(true) end
    local zContent = CreateFrame("Frame", nil, zScroll)
    zContent:SetSize(332, 1)
    zScroll:SetScrollChild(zContent)
    pChron._zContent = zContent
    pChron._zRows = {}

    local npcInfo = pChron:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    npcInfo:SetPoint("TOPLEFT", 386, -2)
    npcInfo:SetPoint("TOPRIGHT", -24, -2)
    npcInfo:SetJustifyH("LEFT")
    npcInfo:SetFont(STANDARD_TEXT_FONT, 9, "")
    npcInfo:SetTextColor(COLORS.cyan[1], COLORS.cyan[2], COLORS.cyan[3], 1)
    pChron._npcInfo = npcInfo

    local cHdrL = pChron:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cHdrL:SetPoint("TOPLEFT", 386, -39)
    cHdrL:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    cHdrL:SetTextColor(COLORS.gold[1], COLORS.gold[2], COLORS.gold[3], 1)
    cHdrL:SetText("LEVEL-UP CHRONICLE")

    local lScroll = CreateFrame("ScrollFrame", nil, pChron, "UIPanelScrollFrameTemplate")
    lScroll:SetPoint("TOPLEFT", 384, -55)
    lScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if lScroll.SetClipsChildren then lScroll:SetClipsChildren(true) end
    local lContent = CreateFrame("Frame", nil, lScroll)
    lContent:SetSize(350, 1)
    lScroll:SetScrollChild(lContent)
    pChron._lContent = lContent
    pChron._lRows = {}

    local lEmpty = pChron:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lEmpty:SetPoint("CENTER", lScroll, "CENTER", 0, 0)
    lEmpty:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    lEmpty:SetText("Ding a level to start your Chronicle!")
    pChron._lEmpty = lEmpty

    -- TAB 5: QUESTING
    local pQuest = CreateFrame("Frame", nil, f)
    pQuest:SetPoint("TOPLEFT", 10, -70)
    pQuest:SetPoint("BOTTOMRIGHT", -10, 10)
    f._pQuest = pQuest

    local qTop = pQuest:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    qTop:SetPoint("TOPLEFT", 2, -2)
    qTop:SetPoint("TOPRIGHT", -4, -2)
    qTop:SetJustifyH("LEFT")
    qTop:SetWordWrap(false)
    qTop:SetFont(STANDARD_TEXT_FONT, 10, "")
    pQuest._top = qTop

    local qInfo = pQuest:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    qInfo:SetPoint("TOPLEFT", 2, -20)
    qInfo:SetPoint("TOPRIGHT", -4, -20)
    qInfo:SetJustifyH("LEFT")
    qInfo:SetFont(STANDARD_TEXT_FONT, 9, "")
    qInfo:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    pQuest._info = qInfo

    local qScroll = CreateFrame("ScrollFrame", nil, pQuest, "UIPanelScrollFrameTemplate")
    qScroll:SetPoint("TOPLEFT", 0, -40)
    qScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if qScroll.SetClipsChildren then qScroll:SetClipsChildren(true) end
    local qContent = CreateFrame("Frame", nil, qScroll)
    qContent:SetSize(720, 1)
    qScroll:SetScrollChild(qContent)
    pQuest._content = qContent
    pQuest._rows = {}

    -- =====================================================================
    -- TAB 6: GOALS (Custom Notes & Checklist with Strikethrough + Trash Bin)
    -- =====================================================================
    local pGoals = CreateFrame("Frame", nil, f)
    pGoals:SetPoint("TOPLEFT", 10, -70)
    pGoals:SetPoint("BOTTOMRIGHT", -10, 10)
    pGoals._scope = "CHAR"
    f._pGoals = pGoals

    local gBar = CreateFrame("Frame", nil, pGoals, "BackdropTemplate")
    gBar:SetHeight(28)
    gBar:SetPoint("TOPLEFT", 0, 0)
    gBar:SetPoint("TOPRIGHT", 0, 0)
    styleBox(gBar, COLORS.panel, COLORS.border)

    local gBtnChar = makeButton(gBar, "THIS CHAR", 108, 20, function()
        pGoals._scope = "CHAR"
        UI.Refresh()
    end)
    gBtnChar:SetPoint("LEFT", 5, 0)
    pGoals._btnChar = gBtnChar

    local gBtnAcct = makeButton(gBar, "ACCOUNT", 100, 20, function()
        pGoals._scope = "ACCOUNT"
        UI.Refresh()
    end)
    gBtnAcct:SetPoint("LEFT", gBtnChar, "RIGHT", 5, 0)
    pGoals._btnAcct = gBtnAcct

    local gClearBtn = makeButton(gBar, "CLEAR DONE", 84, 20, function()
        if CD.Goals and CD.Goals.ClearCompleted then
            CD.Goals.ClearCompleted(pGoals._scope)
        end
    end)
    gClearBtn:SetPoint("RIGHT", -5, 0)
    gClearBtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:AddLine("Clear Completed Goals", 0.96, 0.36, 0.36)
        GameTooltip:AddLine("Deletes all checked-off goals in the current tab.", 0.85, 0.90, 0.95, true)
        GameTooltip:Show()
    end)
    gClearBtn:HookScript("OnLeave", hideTooltip)
    pGoals._clearBtn = gClearBtn

    local gCountLbl = gBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gCountLbl:SetPoint("RIGHT", gClearBtn, "LEFT", -10, 0)
    gCountLbl:SetFont(STANDARD_TEXT_FONT, 9, "")
    gCountLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    pGoals._countLbl = gCountLbl

    local gInputRow = CreateFrame("Frame", nil, pGoals, "BackdropTemplate")
    gInputRow:SetHeight(30)
    gInputRow:SetPoint("TOPLEFT", 0, -34)
    gInputRow:SetPoint("TOPRIGHT", 0, -34)
    styleBox(gInputRow, COLORS.bg, COLORS.border)

    local gAddBtn = makeButton(gInputRow, "+ ADD GOAL", 86, 22, nil)
    gAddBtn:SetPoint("RIGHT", -4, 0)
    gAddBtn:SetActive(true)
    pGoals._addBtn = gAddBtn

    local gInput = CreateFrame("EditBox", nil, gInputRow, "BackdropTemplate")
    gInput:SetPoint("TOPLEFT", 4, -4)
    gInput:SetPoint("BOTTOMRIGHT", gAddBtn, "BOTTOMLEFT", -6, 0)
    gInput:SetAutoFocus(false)
    gInput:SetMaxLetters(180)
    gInput:SetFont(STANDARD_TEXT_FONT, 10, "")
    gInput:SetTextInsets(8, 8, 0, 0)
    gInput:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
    styleBox(gInput, COLORS.panel, COLORS.border)

    local gPlaceholder = gInput:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gPlaceholder:SetPoint("LEFT", 8, 0)
    gPlaceholder:SetPoint("RIGHT", -8, 0)
    gPlaceholder:SetJustifyH("LEFT")
    gPlaceholder:SetWordWrap(false)
    gPlaceholder:SetFont(STANDARD_TEXT_FONT, 9, "")
    gPlaceholder:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 0.7)
    gPlaceholder:SetText('Add a goal (e.g. "Reach Level 14", "Level up First Aid in City", "Get blues from mailbox")...')

    local function submitGoalInput()
        local txt = gInput:GetText() or ""
        if CD.Goals and CD.Goals.Add and CD.Goals.Add(txt, pGoals._scope) then
            gInput:SetText("")
            gPlaceholder:Show()
            UI.Refresh()
        end
    end

    gAddBtn:SetScript("OnClick", submitGoalInput)
    gInput:SetScript("OnEnterPressed", function(self)
        submitGoalInput()
        self:ClearFocus()
    end)
    gInput:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    gInput:SetScript("OnTextChanged", function(self)
        gPlaceholder:SetShown((self:GetText() or "") == "")
    end)
    pGoals._input = gInput

    local gScroll = CreateFrame("ScrollFrame", nil, pGoals, "UIPanelScrollFrameTemplate")
    gScroll:SetPoint("TOPLEFT", 0, -70)
    gScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    if gScroll.SetClipsChildren then gScroll:SetClipsChildren(true) end
    local gContent = CreateFrame("Frame", nil, gScroll)
    gContent:SetSize(732, 1)
    gScroll:SetScrollChild(gContent)
    pGoals._content = gContent
    pGoals._rows = {}

    local gEmpty = CreateFrame("Frame", nil, pGoals)
    gEmpty:SetSize(560, 90)
    gEmpty:SetPoint("CENTER", gScroll, "CENTER", 0, 10)
    local gEmptyLbl = gEmpty:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gEmptyLbl:SetPoint("TOP", 0, 0)
    gEmptyLbl:SetFont(STANDARD_TEXT_FONT, 10, "")
    gEmptyLbl:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    gEmptyLbl:SetText("No goals yet. Type a custom goal above and press Enter, or click a starter:")

    local samples = { "Reach Level 14", "Level up First Aid in City", "Get blues from mailbox" }
    local prevS = nil
    for _, sampleText in ipairs(samples) do
        local w = math.max(120, #sampleText * 6 + 26)
        local sb = makeButton(gEmpty, "+ " .. sampleText, w, 22, function()
            if CD.Goals and CD.Goals.Add then
                CD.Goals.Add(sampleText, pGoals._scope)
            end
        end)
        if not prevS then
            sb:SetPoint("TOPLEFT", gEmpty, "TOPLEFT", 24, -28)
        else
            sb:SetPoint("LEFT", prevS, "RIGHT", 8, 0)
        end
        prevS = sb
    end
    pGoals._empty = gEmpty

    f:Hide()
    mainFrame = f
    return f
end

-- =========================================================================
-- 4. TAB REFRESHERS (Zero per-refresh closures!)
-- =========================================================================
local function refreshCompassTab(p)
    p._btnZones:SetActive(compassMode == "ZONES")
    p._btnDungs:SetActive(compassMode == "DUNGEONS")
    p._btnFilter:SetActive(compassInRangeOnly)
    p._btnFilter._label:SetText(compassInRangeOnly and "IN-RANGE" or "ALL LVLS")
    if p._btnHot then
        local showHot = refreshHotspotAvailability(false)
        p._btnHot:SetShown(showHot)
        if not showHot and hotspotModal and hotspotModal:IsShown() then hotspotModal:Hide() end
    end

    local hCD, hReady = Core.GetHearthstoneCooldown()
    local bind = Core.GetBindLocationName()
    local hStatus = hReady and "|cff34d399READY|r" or ("|cfff59e0bCD " .. Core.FormatDuration(hCD, true) .. "|r")
    p._hearthLbl:SetText(string.format("|cff94a3b8Here:|r |cffffffff%s|r  ·  |cff94a3b8Hearth:|r %s (%s)",
        Core.GetCurrentZone(), bind, hStatus))

    -- Live World Map Pin Banner (auto-shows when a Ctrl+Click map pin exists)
    -- Map Pin Auto-Routing breaker OFF: no banner, no pin route computation
    local pinR = (Core.IsBreakerOn("mapPinRouting") and Travel.ComputeMapPinRoute) and Travel.ComputeMapPinRoute() or nil
    if p._pinBar and p._cHdr and p._cScroll then
        if pinR and pinR.pin then
            p._pinBar._pinRoute = pinR
            local bc = (pinR.danger and pinR.danger.level == "HOT") and COLORS.crimson
                or (pinR.recommendHearth and COLORS.emerald or COLORS.cyan)
            styleBox(p._pinBar, COLORS.panelHi, bc)
            local dirStr = pinR.directSec and Core.FormatDuration(pinR.directSec, true) or "--"
            local hrtStr = ""
            if pinR.recommendHearth then
                hrtStr = string.format("  ·  |cff34d399Hearth %s (-%s!)|r", Core.FormatDuration(pinR.hearthSec, true), Core.FormatDuration(pinR.savesSec, true))
            elseif pinR.hearthSec and pinR.savesSec >= 25 then
                hrtStr = string.format("  ·  |cfff59e0bHearth %s (CD)|r", Core.FormatDuration(pinR.hearthSec, true))
            end
            local fpWarn = (pinR.directMissing and #pinR.directMissing > 0) and "  |cfff59e0b[NO FP]|r" or ""
            p._pinBar._top:SetText(string.format("|cff38bdf8MAP PIN:|r |cffffffff%s (%.0f, %.0f)|r  ·  Direct |cffffffff%s|r%s%s",
                pinR.pin.zone, pinR.pin.x * 100, pinR.pin.y * 100, dirStr, hrtStr, fpWarn))

            local subParts = {}
            if pinR.sameZone and pinR.directRideYards then
                table.insert(subParts, string.format("Direct ride ~%d yd @ %.0f yd/s", pinR.directRideYards, pinR.speedYd or 7))
            elseif pinR.targetHubName then
                table.insert(subParts, string.format("Via %s + %s ride", pinR.targetHubName, Core.FormatDuration(pinR.rideFromHubSec, true)))
            end
            if pinR.danger then
                local dHex = (pinR.danger.level == "HOT") and "|cfff87171" or ((pinR.danger.level == "ACTIVE") and "|cfff59e0b" or "|cff34d399")
                local rCount = pinR.danger.rivals or 0
                local rTag = (rCount > 0) and (" · |cffffd700" .. rCount .. (rCount == 1 and " Rival|r" or " Rivals|r")) or ""
                table.insert(subParts, "Path PvP: " .. dHex .. pinR.danger.level .. "|r (" .. pinR.danger.summary .. ")" .. rTag)
            end
            table.insert(subParts, "|cff64748bHover for steps|r")
            p._pinBar._bot:SetText(table.concat(subParts, "  ·  "))
            p._pinBar:Show()
            p._cHdr:ClearAllPoints()
            p._cHdr:SetPoint("TOPLEFT", 0, -76)
            p._cHdr:SetPoint("TOPRIGHT", -24, -76)
            p._cScroll:ClearAllPoints()
            p._cScroll:SetPoint("TOPLEFT", 0, -96)
            p._cScroll:SetPoint("BOTTOMRIGHT", -24, 0)
        else
            p._pinBar._pinRoute = nil
            p._pinBar:Hide()
            p._cHdr:ClearAllPoints()
            p._cHdr:SetPoint("TOPLEFT", 0, -32)
            p._cHdr:SetPoint("TOPRIGHT", -24, -32)
            p._cScroll:ClearAllPoints()
            p._cScroll:SetPoint("TOPLEFT", 0, -52)
            p._cScroll:SetPoint("BOTTOMRIGHT", -24, 0)
        end
    end

    local list = Travel.GetCompassList(compassMode, compassInRangeOnly)
    for _, r in ipairs(p._rows) do r:Hide() end

    local rowH = 30
    for i, d in ipairs(list) do
        local r = p._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            r:SetSize(732, rowH)
            r:EnableMouse(true)
            r:SetScript("OnEnter", onCompassRowEnter)
            r:SetScript("OnLeave", hideTooltip)

            r._name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._name:SetPoint("LEFT", 8, 0)
            r._name:SetWidth(188)
            r._name:SetJustifyH("LEFT")
            r._name:SetWordWrap(false)
            r._name:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")

            r._direct = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._direct:SetPoint("LEFT", 202, 0)
            r._direct:SetWidth(95)
            r._direct:SetJustifyH("LEFT")
            r._direct:SetWordWrap(false)
            r._direct:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._hearth = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._hearth:SetPoint("LEFT", 302, 0)
            r._hearth:SetWidth(130)
            r._hearth:SetJustifyH("LEFT")
            r._hearth:SetWordWrap(false)
            r._hearth:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._rates = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._rates:SetPoint("LEFT", 438, 0)
            r._rates:SetWidth(142)
            r._rates:SetJustifyH("LEFT")
            r._rates:SetWordWrap(false)
            r._rates:SetFont(STANDARD_TEXT_FONT, 9, "")

            r._extra = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._extra:SetPoint("LEFT", 585, 0)
            r._extra:SetWidth(142)
            r._extra:SetJustifyH("LEFT")
            r._extra:SetWordWrap(false)
            r._extra:SetFont(STANDARD_TEXT_FONT, 9, "")

            p._rows[i] = r
        end

        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        local bc = (d.route and d.route.inTargetZone) and COLORS.cyan
            or ((d.route and d.route.recommendHearth) and COLORS.emerald or COLORS.border)
        styleBox(r, COLORS.panel, bc)

        r._name:SetTextColor(d.color[1], d.color[2], d.color[3], 1)
        local noFPTag = (d.route and d.route.targetUnlocked == false) and " |cfff59e0b[NO FP]|r" or ""
        r._name:SetText(string.format("%s (%d-%d)%s", d.name, d.minLvl, d.maxLvl, noFPTag))

        local rt = d.route
        if rt and rt.inTargetZone and not d.isDungeon then
            r._direct:SetText("|cff38bdf8HERE NOW|r")
        elseif rt and rt.directSec then
            r._direct:SetText("|cffffffff" .. Core.FormatDuration(rt.directSec, true) .. "|r")
        else
            r._direct:SetText("|cff64748b--|r")
        end

        if rt and rt.hearthSec then
            if rt.recommendHearth then
                r._hearth:SetText(string.format("|cff34d399%s (-%s)|r", Core.FormatDuration(rt.hearthSec, true), Core.FormatDuration(rt.savesSec, true)))
            elseif not rt.hearthReady and rt.savesSec >= 25 then
                r._hearth:SetText(string.format("|cfff59e0b%s (CD)|r", Core.FormatDuration(rt.hearthSec, true)))
            else
                r._hearth:SetText("|cff94a3b8" .. Core.FormatDuration(rt.hearthSec, true) .. "|r")
            end
        else
            r._hearth:SetText("|cff64748b--|r")
        end

        local xpPart = d.zoneXPHr and ("|cff38bdf8" .. Core.FormatXP(d.zoneXPHr) .. "xp|r") or "|cff64748b--xp|r"
        local gPart = (d.azIntel and d.azIntel.avgGPH) and (" |cffffd700" .. Core.FormatGold(d.azIntel.avgGPH, true) .. "/h|r")
            or ((d.azIntel and d.azIntel.topMobEV > 0) and (" |cff34d399~" .. Core.FormatGold(d.azIntel.topMobEV, true) .. "/k|r") or "")
        r._rates:SetText(xpPart .. gPart)

        local exParts = {}
        if d.paybackMin then
            table.insert(exParts, "|cff34d399pay " .. d.paybackMin .. "m|r")
        end
        if d.vigTraffic then
            local rate = d.vigTraffic.curHourRate or d.vigTraffic.ratePerHr
            local vHex = (rate >= 4) and "|cfff87171" or ((rate >= 1) and "|cfff59e0b" or "|cff34d399")
            table.insert(exParts, string.format("%s%.1f/h PvP|r", vHex, rate))
        elseif d.route and d.route.pathDanger and d.route.pathDanger.level ~= "QUIET" then
            local dl = d.route.pathDanger.level
            local dHex = (dl == "HOT") and "|cfff87171" or "|cfff59e0b"
            table.insert(exParts, dHex .. "Route " .. dl .. "|r")
        elseif d.zoneTime and d.zoneTime >= 60 then
            table.insert(exParts, "|cff94a3b8" .. Core.FormatDuration(d.zoneTime, true) .. " logged|r")
        end
        r._extra:SetText(#exParts > 0 and table.concat(exParts, " · ") or "|cff64748b--|r")

        r._rowData = d
        r:Show()
    end
    p._content:SetHeight(math.max(1, #list * (rowH + 3)))
end

local function refreshSessionsTab(p)
    local st = Tracker.GetLiveStats()
    local k = p._kpis
    k[1]._val:SetText(Core.FormatXP(st.xpHr) .. " / hr")
    k[1]._sub:SetText(st.dingSec and ("Ding in " .. Core.FormatDuration(st.dingSec)) or ("Session XP: " .. Core.FormatXP(st.xp)))

    k[2]._val:SetText(Core.FormatGold(st.gph, true) .. " / hr")
    k[2]._sub:SetText("Looted: " .. Core.FormatGold(st.lootCopper, true)
        .. (Core.IsBreakerOn("bridgeAzMet") and " (AzMet prices)" or " (vendor prices)"))

    k[3]._val:SetText(string.format("%d%% ACTIVE", st.activePct))
    k[3]._sub:SetText(string.format("Transit %d%% · Town %d%%", st.transitPct, st.townPct))

    k[4]._val:SetText(st.killsToDing and ("~" .. tostring(st.killsToDing) .. " kills") or (tostring(st.kills) .. " kills"))
    k[4]._sub:SetText(string.format("Rested: %.1f bars (%.0f%% lvl)", st.restedBars, st.xpPct))

    local tb = p._tempoBox
    local totalW = math.max(10, (tb:GetWidth() or 758) - 2)
    local wAct = math.max(1, math.floor(totalW * (st.activePct / 100)))
    local wTrn = math.max(1, math.floor(totalW * (st.transitPct / 100)))
    local wTwn = math.max(1, totalW - wAct - wTrn)
    tb._act:SetWidth(wAct)
    tb._trn:SetWidth(wTrn)
    tb._twn:SetWidth(wTwn)
    tb._lbl:SetText(string.format("%s (%s):  Active %s (%d%%)  ·  Transit %s (%d%%)  ·  Town %s (%d%%)",
        st.isExplicit and ("LIVE SESSION: " .. st.zone) or ("AUTO PACE: " .. st.zone),
        Core.FormatDuration(st.dur, true),
        Core.FormatDuration(st.activeSec, true), st.activePct,
        Core.FormatDuration(st.transitSec, true), st.transitPct,
        Core.FormatDuration(st.townSec, true), st.townPct))

    local list = (CD.db and CD.db.sessions) or {}
    for _, r in ipairs(p._rows) do r:Hide() end
    p._empty:SetShown(#list == 0)

    local rowH = 34
    local idxOut = 0
    for i = #list, 1, -1 do
        local s = list[i]
        if type(s) == "table" then
            idxOut = idxOut + 1
            local r = p._rows[idxOut]
            if not r then
                r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
                r:SetSize(732, rowH)
                r:EnableMouse(true)
                r:SetScript("OnEnter", onSessionRowEnter)
                r:SetScript("OnLeave", hideTooltip)
                r._top = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r._top:SetPoint("TOPLEFT", 8, -4)
                r._top:SetPoint("RIGHT", -36, 0)
                r._top:SetJustifyH("LEFT")
                r._top:SetWordWrap(false)
                r._top:SetFont(STANDARD_TEXT_FONT, 10, "")
                r._bot = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r._bot:SetPoint("BOTTOMLEFT", 8, 4)
                r._bot:SetPoint("RIGHT", -36, 0)
                r._bot:SetJustifyH("LEFT")
                r._bot:SetWordWrap(false)
                r._bot:SetFont(STANDARD_TEXT_FONT, 9, "")
                r._bot:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
                r._del = makeButton(r, "×", 20, 20, onSessionDelClick)
                r._del:SetPoint("RIGHT", -6, 0)
                p._rows[idxOut] = r
            end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -(idxOut - 1) * (rowH + 3))
            styleBox(r, COLORS.panel, (s.activePct or 0) >= 70 and COLORS.emerald or COLORS.border)
            r._top:SetText(string.format("|cffffffff%s|r |cff94a3b8(L%s · %s)|r   |cff38bdf8%s XP/hr|r  ·  |cffffd700%s/hr|r  ·  |cff34d399%d%% Active|r",
                s.zone or "Zone", tostring(s.level or "?"), Core.FormatDuration(s.dur, true),
                Core.FormatXP(s.xpHr), Core.FormatGold(s.gph, true), s.activePct or 0))
            r._bot:SetText(string.format("%d kills · %s XP · %s loot · Transit %d%% · Town %d%% · %s",
                s.kills or 0, Core.FormatXP(s.xp), Core.FormatGold(s.lootCopper, true),
                s.transitPct or 0, s.townPct or 0, Core.FormatAgo(s.t)))
            r._sessData = s
            r._del._delIdx = i
            r:Show()
        end
    end
    p._content:SetHeight(math.max(1, idxOut * (rowH + 3)))
end

local function refreshRoutesTab(p)
    local facCode = (Core.GetPlayerFaction() == "Horde") and "H" or "A"
    local boats = {}
    for _, br in ipairs(Travel.BOAT_ROUTES) do
        if br.fac == "N" or br.fac == facCode then
            table.insert(boats, br)
        end
    end

    for _, c in ipairs(p._boatCards) do c:Hide() end
    local cardW, cardH = 374, 42
    for i, br in ipairs(boats) do
        local c = p._boatCards[i]
        if not c then
            c = CreateFrame("Frame", nil, p, "BackdropTemplate")
            c:SetSize(cardW, cardH)
            c._title = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            c._title:SetPoint("TOPLEFT", 8, -6)
            c._title:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            c._sub = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            c._sub:SetPoint("BOTTOMLEFT", 8, 6)
            c._sub:SetFont(STANDARD_TEXT_FONT, 9, "")
            c._btn = makeButton(c, "Mark Docked", 84, 22, onBoatMarkClick)
            c._btn:SetPoint("RIGHT", -8, 0)
            p._boatCards[i] = c
        end
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", col * (cardW + 10), -18 - row * (cardH + 6))

        local info = Tracker.GetBoatCountdown(br.id)
        local bc = (info and info.calibrated) and COLORS.emerald or COLORS.border
        styleBox(c, COLORS.panel, bc)
        c._title:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
        c._title:SetText(string.format("[%s] %s", br.kind, br.name))
        if info and info.calibrated then
            local status = info.atDock and "|cff34d399AT DOCK NOW|r" or ("|cff38bdf8Next ~" .. Core.FormatDuration(info.etaSec, true) .. "|r")
            c._sub:SetText(string.format("%s  |cff94a3b8(cycle %s · %dx cal)|r", status, Core.FormatDuration(info.cycle, true), info.n or 1))
        else
            c._sub:SetText("|cff64748bUnmarked · Est cycle " .. Core.FormatDuration(br.defaultCycle, true) .. " (click when docked)|r")
        end
        c._btn._routeID = br.id
        c:Show()
    end

    -- Per-character Discovered Flight Master counter (hover for unlocked vs missing list)
    if p._fpLbl and Travel.GetDiscoveredFPSummary then
        local sm = Travel.GetDiscoveredFPSummary()
        if sm.scanned then
            p._fpLbl:SetText(string.format("|cff34d399FPs Unlocked: %d / %d|r |cff38bdf8[Alts Matrix]|r", sm.unlockedCount, sm.totalCount))
        else
            p._fpLbl:SetText("|cfff59e0bOpen a Flight Master to sync FPs|r |cff38bdf8[Alts]|r")
        end
    end

    -- Learned Flight Times list
    local ftList = {}
    for k, rec in pairs((CD.db and CD.db.flightTimes) or {}) do
        if type(rec) == "table" and (rec.sec or 0) > 0 then
            table.insert(ftList, { key = k, rec = rec })
        end
    end
    table.sort(ftList, function(a, b) return (a.rec.last or 0) > (b.rec.last or 0) end)

    for _, r in ipairs(p._fRows) do r:Hide() end
    p._fEmpty:SetShown(#ftList == 0)

    local rowH = 26
    for i, it in ipairs(ftList) do
        local r = p._fRows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._fContent, "BackdropTemplate")
            r:SetSize(732, rowH)
            r._left = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._left:SetPoint("LEFT", 8, 0)
            r._left:SetFont(STANDARD_TEXT_FONT, 10, "")
            r._right = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._right:SetPoint("RIGHT", -34, 0)
            r._right:SetFont(STANDARD_TEXT_FONT, 9, "")
            r._del = makeButton(r, "×", 18, 18, onFlightDelClick)
            r._del:SetPoint("RIGHT", -6, 0)
            p._fRows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        styleBox(r, COLORS.panel, COLORS.border)
        local rec = it.rec
        r._left:SetText(string.format("|cffffffff%s|r  |cff64748b->|r  |cff34d399%s|r", rec.origin or it.key, rec.dest or ""))
        r._right:SetText(string.format("|cff38bdf8%s|r  |cff94a3b8(%dx flown · %s)|r",
            Core.FormatDuration(rec.sec), rec.n or 1, Core.FormatAgo(rec.last)))
        r._del._delKey = it.key
        r:Show()
    end
    p._fContent:SetHeight(math.max(1, #ftList * (rowH + 3)))
end

local function refreshChronicleTab(p)
    local npc = CD.QuestNPCs
    local npcCount = npc and npc.GetCount() or 0
    local npcStatus = npc and npc.EventsAvailable() and "since enabled" or "event or identity API unavailable"
    p._npcInfo:SetText(string.format("Quest NPCs with quest windows opened: %d\nThis character · distinct NPC types · %s", npcCount, npcStatus))

    -- Left: Time Spent by Zone
    local zList = {}
    for zn, rec in pairs((CD.db and CD.db.zoneTime) or {}) do
        if type(rec) == "table" and (rec.total or 0) > 0 then
            table.insert(zList, { zone = zn, rec = rec })
        end
    end
    table.sort(zList, function(a, b) return (a.rec.total or 0) > (b.rec.total or 0) end)

    for _, r in ipairs(p._zRows) do r:Hide() end
    local zRowH = 32
    for i, it in ipairs(zList) do
        local r = p._zRows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._zContent, "BackdropTemplate")
            r:SetSize(332, zRowH)
            r._top = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._top:SetPoint("TOPLEFT", 8, -4)
            r._top:SetPoint("RIGHT", -8, 0)
            r._top:SetJustifyH("LEFT")
            r._top:SetWordWrap(false)
            r._top:SetFont(STANDARD_TEXT_FONT, 10, "")
            r._bot = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            r._bot:SetPoint("BOTTOMLEFT", 8, 4)
            r._bot:SetPoint("RIGHT", -8, 0)
            r._bot:SetJustifyH("LEFT")
            r._bot:SetWordWrap(false)
            r._bot:SetFont(STANDARD_TEXT_FONT, 9, "")
            r._bot:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
            p._zRows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (zRowH + 3))
        styleBox(r, COLORS.panel, (it.zone == Core.GetCurrentZone()) and COLORS.cyan or COLORS.border)
        local rec = it.rec
        local actPct = math.floor(((rec.active or 0) / math.max(1, rec.total or 1)) * 100 + 0.5)
        local xpHrStr = ((rec.active or 0) >= 120 and (rec.xp or 0) > 0)
            and (" · |cff38bdf8" .. Core.FormatXP(rec.xp / (rec.active / 3600)) .. "/hr|r") or ""
        r._top:SetText(string.format("|cffffffff%s|r  |cff34d399%s|r", it.zone, Core.FormatDuration(rec.total)))
        r._bot:SetText(string.format("%d%% Active · %d kills%s", actPct, rec.kills or 0, xpHrStr))
        r:Show()
    end
    p._zContent:SetHeight(math.max(1, #zList * (zRowH + 3)))

    -- Right: Level-Up Chronicle
    local cList = (CD.db and CD.db.chronicle) or {}
    for _, r in ipairs(p._lRows) do r:Hide() end
    p._lEmpty:SetShown(#cList == 0)

    local lRowH = 34
    local outIdx = 0
    for i = #cList, 1, -1 do
        local m = cList[i]
        if type(m) == "table" then
            outIdx = outIdx + 1
            local r = p._lRows[outIdx]
            if not r then
                r = CreateFrame("Frame", nil, p._lContent, "BackdropTemplate")
                r:SetSize(350, lRowH)
                r._top = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r._top:SetPoint("TOPLEFT", 8, -4)
                r._top:SetPoint("RIGHT", -30, 0)
                r._top:SetJustifyH("LEFT")
                r._top:SetWordWrap(false)
                r._top:SetFont(STANDARD_TEXT_FONT, 10, "")
                r._bot = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r._bot:SetPoint("BOTTOMLEFT", 8, 4)
                r._bot:SetPoint("RIGHT", -30, 0)
                r._bot:SetJustifyH("LEFT")
                r._bot:SetWordWrap(false)
                r._bot:SetFont(STANDARD_TEXT_FONT, 9, "")
                r._bot:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
                r._del = makeButton(r, "×", 18, 18, onChronDelClick)
                r._del:SetPoint("RIGHT", -6, 0)
                p._lRows[outIdx] = r
            end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -(outIdx - 1) * (lRowH + 3))
            styleBox(r, COLORS.panel, COLORS.gold)
            r._top:SetText(string.format("|cffffd700DING L%d|r  |cffffffff%s|r  |cff94a3b8(%s)|r",
                m.level or 0, m.zone or "Azeroth", m.char or "Player"))
            r._bot:SetText(string.format("Active: %s · %s XP/hr · %s",
                Core.FormatDuration(m.activeSec or 0, true), Core.FormatXP(m.avgXPHr or 0), Core.FormatAgo(m.t)))
            r._del._delIdx = i
            r:Show()
        end
    end
    p._lContent:SetHeight(math.max(1, outIdx * (lRowH + 3)))
end

local function refreshQuestingTab(p)
    local questing = CD.Questing
    local data = questing and questing.GetData()
    local top = data and data.top
    p._top:SetText(top and string.format("|cffffd700BIGGEST SINGLE TURN-IN (THIS CHARACTER):|r %s — %s XP",
        questing.GetTitle(top.id), Core.FormatXP(top.xp))
        or "|cffffd700BIGGEST SINGLE TURN-IN (THIS CHARACTER):|r None recorded yet")
    if not questing or not questing.IsEventAvailable() then
        p._info:SetText("Quest turn-in event unavailable; quest XP cannot be recorded.")
    elseif not Core.IsBreakerOn("trackTempo") then
        p._info:SetText("Tempo tracking is off: quest XP and zone time are paused.")
    elseif data and (data.invalidEvents or 0) > 0 then
        p._info:SetText(string.format("%d quest events skipped (invalid reward data) · XP/hr includes recorded travel, town and idle · No backfill", data.invalidEvents))
    else
        p._info:SetText("Turn-in zones · XP/hr uses all recorded online zone time, including travel, town and idle · No historical backfill")
    end

    local list = {}
    for zone, rec in pairs((data and data.zones) or {}) do
        list[#list + 1] = { zone = zone, rec = rec }
    end
    table.sort(list, function(a, b)
        if a.rec.xp == b.rec.xp then return a.zone < b.zone end
        return a.rec.xp > b.rec.xp
    end)
    for _, row in ipairs(p._rows) do row:Hide() end
    local y = 0
    for i, item in ipairs(list) do
        local row = p._rows[i]
        if not row then
            row = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            row._top = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row._top:SetPoint("TOPLEFT", 8, -5)
            row._top:SetPoint("TOPRIGHT", -8, -5)
            row._top:SetJustifyH("LEFT")
            row._top:SetWordWrap(false)
            row._detail = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row._detail:SetPoint("TOPLEFT", 8, -21)
            row._detail:SetPoint("TOPRIGHT", -8, -21)
            row._detail:SetJustifyH("LEFT")
            row._detail:SetFont(STANDARD_TEXT_FONT, 9, "")
            row._detail:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
            p._rows[i] = row
        end
        local rec = item.rec
        local rate = rec.seconds > 0 and (Core.FormatXP(rec.xp * 3600 / rec.seconds) .. " XP/hr") or "XP/hr unavailable"
        row._top:SetText(string.format("|cffffffff%s|r  ·  %s quest XP  ·  %s  ·  %s recorded",
            item.zone, Core.FormatXP(rec.xp), rate, Core.FormatDuration(rec.seconds)))
        local keys, lines = {}, {}
        for level in pairs(rec.levels) do keys[#keys + 1] = level end
        table.sort(keys)
        for _, level in ipairs(keys) do
            local levelRec = rec.levels[level]
            local percent = levelRec.maxXP and string.format("%.1f%% of level requirement", levelRec.xp * 100 / levelRec.maxXP)
                or "level requirement unknown"
            lines[#lines + 1] = string.format("Observed level %d: %s XP (%s)", level, Core.FormatXP(levelRec.xp), percent)
        end
        if rec.unknownXP > 0 then
            lines[#lines + 1] = string.format("Level unknown: %s XP (level-up timing or XP state uncertain)", Core.FormatXP(rec.unknownXP))
        end
        if #lines == 0 then lines[1] = "No quest XP recorded in this zone yet." end
        local height = 25 + #lines * 13
        row:SetSize(720, height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        row._detail:SetText(table.concat(lines, "\n"))
        styleBox(row, COLORS.panel, COLORS.border)
        row:Show()
        y = y + height + 3
    end
    p._content:SetHeight(math.max(1, y))
end

local function paintTrashIcon(btn, r, g, b)
    if btn._tHandle then btn._tHandle:SetColorTexture(r, g, b, 1) end
    if btn._tLid then btn._tLid:SetColorTexture(r, g, b, 1) end
    if btn._tBody then btn._tBody:SetColorTexture(r, g, b, 1) end
end

local function onGoalToggleClick(self)
    if CD.Goals and CD.Goals.Toggle and self._goalId then
        CD.Goals.Toggle(self._goalId, self._goalScope)
    end
end

local function onGoalDeleteClick(self)
    if CD.Goals and CD.Goals.Delete and self._goalId then
        CD.Goals.Delete(self._goalId, self._goalScope)
    end
end

local function onTrashEnter(self)
    self:SetBackdropBorderColor(COLORS.crimson[1], COLORS.crimson[2], COLORS.crimson[3], 1)
    paintTrashIcon(self, COLORS.crimson[1], COLORS.crimson[2], COLORS.crimson[3])
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Delete Goal", 0.96, 0.36, 0.36)
    GameTooltip:AddLine("Formally removes this goal from your checklist.", 0.85, 0.90, 0.95, true)
    GameTooltip:Show()
end

local function onTrashLeave(self)
    self:SetBackdropBorderColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], 1)
    paintTrashIcon(self, 0.60, 0.68, 0.78)
    GameTooltip:Hide()
end

local function createTrashButton(parent)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(22, 22)
    styleBox(b, COLORS.bg, COLORS.border)
    -- Little ribbed trash bin icon built from guaranteed WHITE8X8 primitives
    local handle = b:CreateTexture(nil, "ARTWORK")
    handle:SetSize(4, 1.5)
    handle:SetPoint("TOP", b, "TOP", 0, -4)
    b._tHandle = handle

    local lid = b:CreateTexture(nil, "ARTWORK")
    lid:SetSize(12, 1.5)
    lid:SetPoint("TOP", b, "TOP", 0, -6)
    b._tLid = lid

    local body = b:CreateTexture(nil, "ARTWORK")
    body:SetSize(10, 9)
    body:SetPoint("TOP", b, "TOP", 0, -8)
    b._tBody = body

    local rib1 = b:CreateTexture(nil, "OVERLAY")
    rib1:SetSize(1, 6)
    rib1:SetPoint("TOP", body, "TOP", -2, -1.5)
    rib1:SetColorTexture(0.05, 0.08, 0.12, 0.95)

    local rib2 = b:CreateTexture(nil, "OVERLAY")
    rib2:SetSize(1, 6)
    rib2:SetPoint("TOP", body, "TOP", 2, -1.5)
    rib2:SetColorTexture(0.05, 0.08, 0.12, 0.95)

    paintTrashIcon(b, 0.60, 0.68, 0.78)
    b:SetScript("OnEnter", onTrashEnter)
    b:SetScript("OnLeave", onTrashLeave)
    b:SetScript("OnClick", onGoalDeleteClick)
    return b
end

local function refreshGoalsTab(p)
    local goals = CD.Goals
    local scope = p._scope or "CHAR"
    local cOpen, cDone, cTotal = 0, 0, 0
    local aOpen, aDone, aTotal = 0, 0, 0
    if goals and goals.GetCounts then
        cOpen, cDone, cTotal = goals.GetCounts("CHAR")
        aOpen, aDone, aTotal = goals.GetCounts("ACCOUNT")
    end
    p._btnChar:SetActive(scope == "CHAR")
    p._btnAcct:SetActive(scope == "ACCOUNT")
    p._btnChar._label:SetText(cTotal > 0 and string.format("THIS CHAR (%d)", cOpen) or "THIS CHAR")
    p._btnAcct._label:SetText(aTotal > 0 and string.format("ACCOUNT (%d)", aOpen) or "ACCOUNT")

    local openCnt = (scope == "ACCOUNT") and aOpen or cOpen
    local doneCnt = (scope == "ACCOUNT") and aDone or cDone
    p._countLbl:SetText(string.format("|cff34d399%d open|r  ·  |cff94a3b8%d done|r", openCnt, doneCnt))
    p._clearBtn:SetShown(doneCnt > 0)

    local list = goals and goals.GetList(scope) or {}
    for _, r in ipairs(p._rows) do r:Hide() end
    p._empty:SetShown(#list == 0)

    local rowH = 30
    local maxTextW = 560
    for i, item in ipairs(list) do
        local r = p._rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p._content, "BackdropTemplate")
            r:SetSize(732, rowH)

            local cb = CreateFrame("Button", nil, r, "BackdropTemplate")
            cb:SetSize(18, 18)
            cb:SetPoint("LEFT", 8, 0)
            styleBox(cb, COLORS.bg, COLORS.border)
            local chk1 = cb:CreateLine(nil, "OVERLAY")
            chk1:SetThickness(2)
            chk1:SetColorTexture(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
            chk1:SetStartPoint("BOTTOMLEFT", cb, 4, 9)
            chk1:SetEndPoint("BOTTOMLEFT", cb, 7.5, 5)
            local chk2 = cb:CreateLine(nil, "OVERLAY")
            chk2:SetThickness(2)
            chk2:SetColorTexture(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
            chk2:SetStartPoint("BOTTOMLEFT", cb, 7.5, 5)
            chk2:SetEndPoint("BOTTOMLEFT", cb, 14, 13)
            cb._chk1, cb._chk2 = chk1, chk2
            cb:SetScript("OnClick", onGoalToggleClick)
            cb:SetScript("OnEnter", function(self)
                self:SetBackdropBorderColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
            end)
            cb:SetScript("OnLeave", function(self)
                local bc = self._checked and COLORS.emerald or COLORS.border
                self:SetBackdropBorderColor(bc[1], bc[2], bc[3], 1)
            end)
            r._cb = cb

            local hit = CreateFrame("Button", nil, r)
            hit:SetPoint("TOPLEFT", cb, "TOPRIGHT", 8, 4)
            hit:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -120, 2)
            hit:SetScript("OnClick", onGoalToggleClick)
            r._hit = hit

            local txt = hit:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            txt:SetPoint("LEFT", hit, "LEFT", 0, 0)
            txt:SetPoint("RIGHT", hit, "RIGHT", 0, 0)
            txt:SetJustifyH("LEFT")
            txt:SetWordWrap(false)
            txt:SetFont(STANDARD_TEXT_FONT, 10, "")
            r._text = txt

            local strike = hit:CreateTexture(nil, "OVERLAY")
            strike:SetHeight(1.5)
            strike:SetPoint("LEFT", txt, "LEFT", -2, 0)
            strike:SetColorTexture(0.58, 0.68, 0.78, 0.92)
            strike:Hide()
            r._strike = strike

            local meta = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            meta:SetPoint("RIGHT", -36, 0)
            meta:SetWidth(82)
            meta:SetJustifyH("RIGHT")
            meta:SetFont(STANDARD_TEXT_FONT, 9, "")
            meta:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 0.85)
            r._meta = meta

            local trash = createTrashButton(r)
            trash:SetPoint("RIGHT", -6, 0)
            r._trash = trash

            p._rows[i] = r
        end

        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -(i - 1) * (rowH + 3))
        local done = item.done and true or false
        styleBox(r, done and COLORS.bg or COLORS.panel, done and COLORS.border or COLORS.border)

        r._cb._goalId = item.id
        r._cb._goalScope = scope
        r._cb._checked = done
        styleBox(r._cb, done and COLORS.panelHi or COLORS.bg, done and COLORS.emerald or COLORS.border)
        r._cb._chk1:SetShown(done)
        r._cb._chk2:SetShown(done)

        r._hit._goalId = item.id
        r._hit._goalScope = scope
        r._text:SetText(item.text or "")
        if done then
            r._text:SetTextColor(0.48, 0.56, 0.64, 1)
            local sw = math.min(maxTextW, math.max(12, (r._text:GetStringWidth() or 40) + 4))
            r._strike:SetWidth(sw)
            r._strike:Show()
            r._meta:SetText(item.completedAt and ("Done " .. Core.FormatAgo(item.completedAt)) or "Done")
        else
            r._text:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
            r._strike:Hide()
            r._meta:SetText(item.createdAt and Core.FormatAgo(item.createdAt) or "")
        end

        r._trash._goalId = item.id
        r._trash._goalScope = scope
        r:Show()
    end
    p._content:SetHeight(math.max(1, #list * (rowH + 3)))
end

function UI.Refresh()
    if not mainFrame or not mainFrame:IsShown() or not CD.db then return end
    local f = mainFrame
    f._zoneMapBtn:SetActive(CD.settings and CD.settings.showZoneHeat == true)
    for id, btn in pairs(f._tabs) do
        btn:SetActive(id == activeTab)
    end
    local sessOn = Tracker.IsSessionActive()
    f._sessHdrBtn:SetActive(sessOn)
    f._sessHdrBtn._label:SetText(sessOn and "STOP SESSION"
        or (Core.IsBreakerOn("trackTempo") and "START SESSION" or "TRACKING OFF"))
    if f._widgetHdrBtn then
        f._widgetHdrBtn:SetActive(CD.settings and CD.settings.showWidget == true)
    end
    if f._dockHdrBtn then
        f._dockHdrBtn:SetActive(CD.settings and CD.settings.showDockPill == true)
    end

    local lvl = Core.GetPlayerLevel()
    local st = Tracker.GetLiveStats()
    f._statusLbl:SetText(string.format("L%d · %s XP/hr", lvl, Core.FormatXP(st.xpHr)))

    f._pComp:SetShown(activeTab == "COMPASS")
    f._pSess:SetShown(activeTab == "SESSIONS")
    f._pRoutes:SetShown(activeTab == "ROUTES")
    f._pChron:SetShown(activeTab == "CHRONICLE")
    f._pQuest:SetShown(activeTab == "QUESTING")
    f._pGoals:SetShown(activeTab == "GOALS")

    if activeTab == "COMPASS" then
        refreshCompassTab(f._pComp)
    elseif activeTab == "SESSIONS" then
        refreshSessionsTab(f._pSess)
    elseif activeTab == "ROUTES" then
        refreshRoutesTab(f._pRoutes)
    elseif activeTab == "CHRONICLE" then
        refreshChronicleTab(f._pChron)
    elseif activeTab == "QUESTING" then
        refreshQuestingTab(f._pQuest)
    elseif activeTab == "GOALS" then
        refreshGoalsTab(f._pGoals)
    end
end

function UI.Toggle()
    local f = buildMainFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        UI.Refresh()
    end
end

function UI.OpenTab(tabId, subMode)
    if tabId then activeTab = tabId end
    if subMode then compassMode = subMode end
    local f = buildMainFrame()
    f:Show()
    UI.Refresh()
end

-- Floating Boat & Zeppelin Countdown Pill (opt-in toggle via header 'BOAT HUD' or /chron dock)
local dockPill = nil
local function refreshDockPill()
    if not (CD.settings and CD.settings.showDockPill) then
        if dockPill then dockPill:Hide() end
        return
    end
    if not dockPill then
        local d = CreateFrame("Frame", "ChronometryDockPill", UIParent, "BackdropTemplate")
        d:SetSize(354, 32)
        local pos = (CD.settings and CD.settings.dockPillPos) or { point = "TOP", x = 0, y = -108 }
        d:SetPoint(pos.point or "TOP", UIParent, pos.point or "TOP", pos.x or 0, pos.y or -108)
        d:SetFrameStrata("MEDIUM")
        d:SetClampedToScreen(true)
        d:EnableMouse(true)
        d:SetMovable(true)
        d:RegisterForDrag("LeftButton")
        d:SetScript("OnDragStart", function(self) if IsShiftKeyDown() then self:StartMoving() end end)
        d:SetScript("OnDragStop", function(self)
            self:StopMovingOrSizing()
            local pt, _, _, x, y = self:GetPoint()
            if CD.settings then
                CD.settings.dockPillPos = { point = pt, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
            end
        end)
        styleBox(d, COLORS.bg, COLORS.cyan)

        local closeBtn = makeButton(d, "×", 18, 20, function()
            UI.ToggleDockPill()
        end)
        closeBtn:SetPoint("RIGHT", -5, 0)
        closeBtn._label:SetFont(STANDARD_TEXT_FONT, 9, "")
        d._closeBtn = closeBtn

        local markBtn = makeButton(d, "Mark Docked", 78, 20, function(self)
            if self._routeID then
                Tracker.MarkBoatDocked(self._routeID)
                refreshDockPill()
                if mainFrame and mainFrame:IsShown() then UI.Refresh() end
            end
        end)
        markBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
        markBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")
        d._markBtn = markBtn

        local txt = d:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("LEFT", 10, 0)
        txt:SetPoint("RIGHT", markBtn, "LEFT", -6, 0)
        txt:SetJustifyH("LEFT")
        txt:SetWordWrap(false)
        txt:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        d._txt = txt

        dockPill = d
    end

    -- 1) Prefer routes at the player's current dock/zone
    local best = nil
    local routes = Tracker.GetActiveDockRoutes and Tracker.GetActiveDockRoutes() or nil
    if routes and #routes > 0 then
        best = routes[1]
        for _, info in ipairs(routes) do
            if info and info.calibrated then
                if (not best.calibrated) or info.atDock or ((info.etaSec or 9999) < (best.etaSec or 9999)) then
                    best = info
                end
            end
        end
    end

    -- 2) If not standing at a dock, show the soonest calibrated faction boat/zeppelin
    if not best and Travel and Travel.BOAT_ROUTES and Tracker.GetBoatCountdown then
        local facCode = (Core.GetPlayerFaction() == "Horde") and "H" or "A"
        for _, br in ipairs(Travel.BOAT_ROUTES) do
            if br.fac == "N" or br.fac == facCode then
                local info = Tracker.GetBoatCountdown(br.id)
                if info and info.calibrated then
                    if (not best) or info.atDock or ((info.etaSec or 9999) < (best.etaSec or 9999)) then
                        best = info
                    end
                end
            end
        end
    end

    if not best or not best.route then
        styleBox(dockPill, COLORS.bg, COLORS.border)
        dockPill._txt:ClearAllPoints()
        dockPill._txt:SetPoint("LEFT", 10, 0)
        dockPill._txt:SetPoint("RIGHT", dockPill._closeBtn, "LEFT", -6, 0)
        dockPill._txt:SetText("|cff38bdf8[BOAT HUD]|r |cff94a3b8Visit a dock or mark a boat in Routes|r")
        dockPill._markBtn._routeID = nil
        dockPill._markBtn:Hide()
        dockPill:Show()
        return
    end

    local r = best.route
    dockPill._markBtn._routeID = r.id
    dockPill._markBtn:Show()
    dockPill._txt:ClearAllPoints()
    dockPill._txt:SetPoint("LEFT", 10, 0)
    dockPill._txt:SetPoint("RIGHT", dockPill._markBtn, "LEFT", -6, 0)
    if best.calibrated then
        if best.atDock then
            styleBox(dockPill, COLORS.bg, COLORS.emerald)
            dockPill._txt:SetText(string.format("|cff34d399[%s] %s · AT DOCK NOW!|r", r.kind, r.name))
        else
            styleBox(dockPill, COLORS.bg, COLORS.cyan)
            dockPill._txt:SetText(string.format("|cff38bdf8[%s]|r %s · |cffffffffin %s|r", r.kind, r.name, Core.FormatDuration(best.etaSec, true)))
        end
    else
        styleBox(dockPill, COLORS.bg, COLORS.amber)
        dockPill._txt:SetText(string.format("|cfff59e0b[%s]|r %s · |cff94a3b8unmarked|r", r.kind, r.name))
    end
    dockPill:Show()
end

function UI.ToggleDockPill()
    if not CD.settings then return end
    CD.settings.showDockPill = not CD.settings.showDockPill
    refreshDockPill()
    if mainFrame and mainFrame:IsShown() then UI.Refresh() end
    if UI.RefreshBreakerPanel then UI.RefreshBreakerPanel() end
end

-- =========================================================================
-- 5. BREAKER PANEL (Modular ON/OFF switch for every Chronometry module)
-- =========================================================================
-- Every key is a real ChronometryDB.settings boolean read by the feature it names.
-- Reused existing keys: showMinimap, showWidget, showFlightBar, showDockPill.
local BREAKER_DEFS = {
    { section = "HUD & WIDGETS" },
    {
        key  = "showMinimap",
        name = "Minimap Icon",
        desc = "The round CHR button on the minimap ring. Left-click opens the dashboard, Shift-click toggles the Tempo Widget, right-click starts or stops a session, drag to move it.",
        off  = "The minimap button hides at once. Use /chron or the dashboard gear icon instead.",
        cmd  = "/chron minimap",
    },
    {
        key  = "showWidget",
        name = "Compact Tempo Widget",
        desc = "The small floating XP/h · Gold/h pill. Left-click opens Chronometry, right-click starts or stops a session, Shift-drag to move it.",
        off  = "The widget hides at once and stops refreshing. Pace is still tracked while Tempo & Session Tracking is ON.",
        cmd  = "/chron widget",
    },
    {
        key  = "showFlightBar",
        name = "In-Flight Progress Bar",
        desc = "The slim bar that appears while you ride a flight path: origin -> destination, a progress fill and time left (CAL = measured, EST = estimated).",
        off  = "The bar hides at once and no longer appears when you take a flight. Flight times are still measured and saved.",
    },
    {
        key  = "showDockPill",
        name = "Boat & Zeppelin HUD",
        desc = "Opt-in floating countdown pill for the nearest boat, zeppelin or tram: time to next departure, AT DOCK NOW, and a Mark Docked button. OFF by default.",
        off  = "The pill hides at once. Boat timers still calibrate when you cross and stay visible in the Flights & Boats tab.",
        cmd  = "/chron dock",
    },
    {
        key  = "loginBanner",
        name = "Login Chat Banner",
        desc = "Prints a startup summary line in chat when logging in or reloading.",
        off  = "Silent login with zero chat messages on login or /reload (default).",
        cmd  = "/chron breakers",
    },
    { section = "TRAVEL & TRACKING" },
    {
        key  = "mapPinRouting",
        name = "Map Pin Auto-Routing",
        desc = "Ctrl+Click the World Map to drop a pin and the Zone Compass shows a live MAP PIN banner: Direct vs. Hearth ETA, missing Flight Masters and path danger. It re-routes whenever the pin moves.",
        off  = "The banner hides at once and pin changes no longer trigger a re-route. /chron pin still prints a route when you ask.",
        cmd  = "/chron pin",
    },
    {
        key  = "learnFlightPaths",
        name = "Auto-Learn Flight Paths",
        desc = "Each time you open a Flight Master, records which flight paths this character has unlocked. The route planner uses this to skip flights you don't have and to flag [NO FP].",
        off  = "Opening a Flight Master no longer records new nodes. Paths already learned are kept and still used for routing.",
        cmd  = "/chron fps",
    },
    {
        key  = "trackTempo",
        name = "Tempo & Session Tracking",
        desc = "Records XP/hr, projected Gold/hr, kills, Active / Transit / Town time, time per zone, Start/Stop sessions and Level-Up Chronicle entries.",
        off  = "Nothing new is recorded and a running session is stopped and saved. Saved sessions, zone time and the Chronicle are kept. Flight timing is unaffected.",
        cmd  = "/chron start  ·  /chron stop",
    },
    { section = "CROSS-ADDON SYNERGY" },
    {
        key  = "bridgeVigilance",
        name = "Vigilance Danger Bridge",
        desc = "Reads Vigilance enemy-traffic and Rival data (read-only) to add PvP danger tags: the PAYBACK / PVP column, Path PvP on the map pin banner, and route danger on farm hotspots.",
        off  = "Chronometry stops reading Vigilance data and every PvP danger tag disappears. Vigilance itself is not affected.",
    },
    {
        key  = "bridgeAzMet",
        name = "AM Economy & Hotspots",
        desc = "Reads Azeroth Meteorology data (read-only): live AH prices for loot value in Gold/hr, zone farm G/hr and top mob EV in the Compass, and the HOTSPOTS button with travel ETA.",
        off  = "The HOTSPOTS button hides at once and no AzMet data is read. Loot is valued at vendor price. Azeroth Meteorology itself is not affected.",
        cmd  = "/chron heat",
    },
}

-- MINIMAL = main route planner window only (Tempo & Session Tracking is left as it is)
local BREAKER_MINIMAL_OFF = {
    "showWidget", "showFlightBar", "showDockPill", "loginBanner",
    "mapPinRouting", "bridgeVigilance", "bridgeAzMet",
}
local BREAKER_MINIMAL_ON = { "showMinimap", "learnFlightPaths" }

local breakerPanel = nil

local function setBreaker(key, value)
    if not CD.settings or type(key) ~= "string" then return end
    CD.settings[key] = value and true or false
end

local function paintBreakerRow(row)
    local def = row and row._def
    if not def then return end
    local on = Core.IsBreakerOn(def.key)
    local sw = row._switch
    local tr = on and BRK.onTrack or BRK.offTrack
    local bd = on and BRK.onBorder or BRK.offBorder
    sw:SetBackdropColor(tr[1], tr[2], tr[3], tr[4])
    sw:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4])
    sw._thumb:ClearAllPoints()
    sw._txt:ClearAllPoints()
    if on then
        sw._thumb:SetPoint("RIGHT", sw, "RIGHT", -3, 0)
        sw._thumb:SetVertexColor(0.93, 1.00, 0.95, 1)
        sw._thumbEdge:SetVertexColor(0.05, 0.30, 0.18, 1)
        sw._txt:SetPoint("LEFT", sw, "LEFT", 7, 0)
        sw._txt:SetText("ON")
        sw._txt:SetTextColor(0.92, 1.00, 0.95, 1)
        row._name:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
    else
        sw._thumb:SetPoint("LEFT", sw, "LEFT", 3, 0)
        sw._thumb:SetVertexColor(0.46, 0.49, 0.55, 1)
        sw._thumbEdge:SetVertexColor(0.10, 0.11, 0.14, 1)
        sw._txt:SetPoint("RIGHT", sw, "RIGHT", -7, 0)
        sw._txt:SetText("OFF")
        sw._txt:SetTextColor(0.62, 0.66, 0.72, 1)
        row._name:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    end
end

local function refreshBreakerPanel()
    if not breakerPanel or not breakerPanel:IsShown() then return end
    local onCnt, total = 0, 0
    for _, row in ipairs(breakerPanel._rows) do
        paintBreakerRow(row)
        total = total + 1
        if Core.IsBreakerOn(row._key) then onCnt = onCnt + 1 end
    end
    breakerPanel._count:SetText(string.format("|cff34d399%d ON|r  ·  |cff94a3b8%d OFF|r", onCnt, total - onCnt))
end

-- Enforce every breaker on live frames/state immediately. All frames touched are
-- Chronometry-owned, non-secure frames, so this is safe in or out of combat.
local function applyBreakersCore()
    if not CD.settings then return end

    ensureMinimapButton()                            -- Minimap Icon
    refreshWidget()                                  -- Compact Tempo Widget (+ Tempo OFF state)
    updateFlightBar(Tracker.GetActiveFlight())       -- In-Flight Progress Bar (shows now if mid-flight)
    refreshDockPill()                                -- Boat & Zeppelin HUD

    -- Tempo & Session Tracking: OFF stops and saves any running session
    if not Core.IsBreakerOn("trackTempo") and Tracker.IsSessionActive() then
        Tracker.StopSession()
    end

    -- AM Economy & Hotspots (+ Vigilance danger on hotspot rows): bust the 30s cache
    local hotOn = refreshHotspotAvailability(true)
    if hotspotModal and hotspotModal:IsShown() then
        if hotOn then populateHotspotModal(hotspotModal) else hotspotModal:Hide() end
    end

    -- Map Pin banner, Compass PvP/AzMet columns, HOTSPOTS button, header labels
    if mainFrame and mainFrame:IsShown() then UI.Refresh() end
end

local function applyBreakers()
    local ok, err = pcall(applyBreakersCore)
    if not ok then
        print("|cfff87171[Chronometry]|r Breaker apply error: " .. tostring(err))
    end
    refreshBreakerPanel()
end

local function breakerRow_OnEnter(self)
    local def = self._def
    if not def then return end
    self:SetBackdropColor(BRK.cardHi[1], BRK.cardHi[2], BRK.cardHi[3], BRK.cardHi[4])
    self:SetBackdropBorderColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
    local on = Core.IsBreakerOn(def.key)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddDoubleLine(def.name, on and "[ON]" or "[OFF]",
        0.20, 0.85, 0.56,
        on and 0.20 or 0.62, on and 0.85 or 0.66, on and 0.52 or 0.72)
    GameTooltip:AddLine(def.desc, 0.85, 0.90, 0.95, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("When OFF: " .. def.off, 0.96, 0.62, 0.42, true)
    GameTooltip:AddLine("Slash: " .. (def.cmd or "/chron breakers"), 0.22, 0.74, 0.97, true)
    GameTooltip:AddLine("Click anywhere on this row to flip it.", 0.50, 0.58, 0.68)
    GameTooltip:Show()
end

local function breakerRow_OnLeave(self)
    self:SetBackdropColor(BRK.card[1], BRK.card[2], BRK.card[3], BRK.card[4])
    self:SetBackdropBorderColor(COLORS.border[1], COLORS.border[2], COLORS.border[3], 1)
    GameTooltip:Hide()
end

local function breakerRow_OnClick(self)
    local key = self._key
    if not key or not CD.settings then return end
    setBreaker(key, not Core.IsBreakerOn(key))
    applyBreakers()
    if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then breakerRow_OnEnter(self) end
end

local function breakerAllOn_OnClick()
    for _, def in ipairs(BREAKER_DEFS) do
        if def.key then setBreaker(def.key, true) end
    end
    applyBreakers()
    print("|cff34d399[Chronometry]|r Breaker Panel: |cff34d399ALL modules ON|r.")
end

local function breakerDefaults_OnClick()
    Core.ResetBreakersToDefaults()
    applyBreakers()
    print("|cff34d399[Chronometry]|r Breaker Panel reset to factory defaults.")
end

local function breakerMinimal_OnClick()
    for _, k in ipairs(BREAKER_MINIMAL_OFF) do setBreaker(k, false) end
    for _, k in ipairs(BREAKER_MINIMAL_ON) do setBreaker(k, true) end
    applyBreakers()
    print("|cff34d399[Chronometry]|r Breaker Panel: |cff94a3b8MINIMAL|r. Route planner window, minimap icon and flight path learning only.")
end

local function breakerResetPos_OnClick()
    Core.ResetPositions()
end

local function breakerAllOn_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("ALL ON", 0.20, 0.85, 0.56)
    GameTooltip:AddLine("Turns every breaker ON (including the opt-in Widget, Boat HUD, and Login Banner) and applies it right away.", 0.85, 0.90, 0.95, true)
    GameTooltip:Show()
end

local function breakerDefaults_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("DEFAULTS", 0.20, 0.85, 0.56)
    GameTooltip:AddLine("Resets every breaker to its factory default (standard features ON; Compact Widget, Boat HUD, and Login Chat Banner OFF).", 0.85, 0.90, 0.95, true)
    GameTooltip:Show()
end

local function breakerResetPos_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Reset Positions", 0.20, 0.85, 0.56)
    GameTooltip:AddLine("Snaps the dashboard, Compact Widget, Flight Bar, Boat HUD, and CHR minimap icon back to factory positions (/chron reset).", 0.85, 0.90, 0.95, true)
    GameTooltip:Show()
end

local function breakerMinimal_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("MINIMAL", 0.20, 0.85, 0.56)
    GameTooltip:AddLine("Strips Chronometry down to the main route planner window.", 0.85, 0.90, 0.95, true)
    GameTooltip:AddLine("OFF: Tempo Widget, In-Flight Bar, Boat HUD, Map Pin Auto-Routing, Vigilance Danger Bridge, AM Economy & Hotspots.", 0.96, 0.62, 0.42, true)
    GameTooltip:AddLine("ON: Minimap Icon, Auto-Learn Flight Paths. Tempo & Session Tracking stays as it is.", 0.20, 0.85, 0.52, true)
    GameTooltip:Show()
end

local function breakerClose_OnClick()
    if breakerPanel then breakerPanel:Hide() end
end

local function breakerPanel_OnShow()
    refreshBreakerPanel()
end

local function buildBreakerPanel()
    if breakerPanel then return breakerPanel end
    local f = CreateFrame("Frame", "ChronometryBreakerPanel", UIParent, "BackdropTemplate")
    f:SetSize(480, 494)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 10)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    styleBox(f, BRK.bg, COLORS.emerald)
    tinsert(UISpecialFrames, "ChronometryBreakerPanel")

    local hdr = CreateFrame("Frame", nil, f, "BackdropTemplate")
    hdr:SetHeight(28)
    hdr:SetPoint("TOPLEFT", 1, -1)
    hdr:SetPoint("TOPRIGHT", -1, -1)
    styleBox(hdr, BRK.hdrBg, BRK.edge)

    local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", 10, 0)
    title:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    title:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
    title:SetText("CHRONOMETRY // BREAKER PANEL")

    local closeBtn = makeButton(hdr, "×", 20, 18, breakerClose_OnClick)
    closeBtn:SetPoint("RIGHT", -5, 0)

    local minimalBtn = makeButton(hdr, "MINIMAL", 54, 18, breakerMinimal_OnClick)
    minimalBtn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    minimalBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")
    minimalBtn:HookScript("OnEnter", breakerMinimal_OnEnter)
    minimalBtn:HookScript("OnLeave", hideTooltip)

    local defBtn = makeButton(hdr, "DEFAULTS", 58, 18, breakerDefaults_OnClick)
    defBtn:SetPoint("RIGHT", minimalBtn, "LEFT", -4, 0)
    defBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")
    defBtn:HookScript("OnEnter", breakerDefaults_OnEnter)
    defBtn:HookScript("OnLeave", hideTooltip)

    local allOnBtn = makeButton(hdr, "ALL ON", 46, 18, breakerAllOn_OnClick)
    allOnBtn:SetPoint("RIGHT", defBtn, "LEFT", -4, 0)
    allOnBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")
    allOnBtn:HookScript("OnEnter", breakerAllOn_OnEnter)
    allOnBtn:HookScript("OnLeave", hideTooltip)

    local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", 12, -36)
    sub:SetPoint("RIGHT", -12, 0)
    sub:SetJustifyH("LEFT")
    sub:SetFont(STANDARD_TEXT_FONT, 9, "")
    sub:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    sub:SetText("Green = ON  ·  Grey = OFF  ·  Hover any row for full description")

    local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -52)
    sf:SetPoint("BOTTOMRIGHT", -30, 26)
    if sf.SetClipsChildren then sf:SetClipsChildren(true) end
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(440, 1)
    sf:SetScrollChild(content)

    f._rows = {}
    local y = 0
    for _, def in ipairs(BREAKER_DEFS) do
        if def.section then
            local sh = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            sh:SetPoint("TOPLEFT", 4, -(y + 7))
            sh:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
            sh:SetTextColor(COLORS.emerald[1], COLORS.emerald[2], COLORS.emerald[3], 1)
            sh:SetText(def.section)
            local ln = content:CreateTexture(nil, "ARTWORK")
            ln:SetTexture("Interface\\Buttons\\WHITE8X8")
            ln:SetVertexColor(BRK.edge[1], BRK.edge[2], BRK.edge[3], 0.85)
            ln:SetHeight(1)
            ln:SetPoint("LEFT", sh, "RIGHT", 8, 0)
            ln:SetPoint("RIGHT", content, "RIGHT", -4, 0)
            y = y + 24
        else
            local row = CreateFrame("Button", nil, content, "BackdropTemplate")
            row:SetHeight(32)
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -y)
            styleBox(row, BRK.card, COLORS.border)
            row:RegisterForClicks("LeftButtonUp")
            row._key = def.key
            row._def = def

            local nm = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            nm:SetPoint("LEFT", 12, 0)
            nm:SetPoint("RIGHT", -72, 0)
            nm:SetJustifyH("LEFT")
            nm:SetWordWrap(false)
            nm:SetFont(STANDARD_TEXT_FONT, 11, "")
            nm:SetText(def.name)
            row._name = nm

            -- Tactile switch: mouse-transparent so the whole row (switch included) is one click target
            local sw = CreateFrame("Frame", nil, row, "BackdropTemplate")
            sw:SetSize(54, 20)
            sw:SetPoint("RIGHT", -10, 0)
            sw:EnableMouse(false)
            styleBox(sw, BRK.offTrack, BRK.offBorder)
            local edge = sw:CreateTexture(nil, "ARTWORK")
            edge:SetTexture("Interface\\Buttons\\WHITE8X8")
            edge:SetSize(16, 16)
            local thumb = sw:CreateTexture(nil, "OVERLAY")
            thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
            thumb:SetSize(14, 14)
            edge:SetPoint("CENTER", thumb, "CENTER", 0, 0)
            local txt = sw:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            txt:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
            sw._thumb = thumb
            sw._thumbEdge = edge
            sw._txt = txt
            row._switch = sw

            row:SetScript("OnClick", breakerRow_OnClick)
            row:SetScript("OnEnter", breakerRow_OnEnter)
            row:SetScript("OnLeave", breakerRow_OnLeave)
            table.insert(f._rows, row)
            y = y + 34
        end
    end
    content:SetHeight(y + 2)

    local foot = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    foot:SetPoint("BOTTOMLEFT", 12, 9)
    foot:SetFont(STANDARD_TEXT_FONT, 9, "")
    foot:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
    foot:SetText("Flips apply instantly and persist across /reload.")

    local resetPosBtn = makeButton(f, "RESET POS", 66, 18, breakerResetPos_OnClick)
    resetPosBtn:SetPoint("BOTTOMRIGHT", -10, 5)
    resetPosBtn._label:SetFont(STANDARD_TEXT_FONT, 8, "")
    resetPosBtn:HookScript("OnEnter", breakerResetPos_OnEnter)
    resetPosBtn:HookScript("OnLeave", hideTooltip)

    local count = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    count:SetPoint("RIGHT", resetPosBtn, "LEFT", -10, 0)
    count:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    f._count = count

    f:SetScript("OnShow", breakerPanel_OnShow)
    f:Hide()
    breakerPanel = f
    return f
end

UI.ApplyBreakers = applyBreakers

function UI.RefreshBreakerPanel()
    refreshBreakerPanel()
end

function UI.OpenBreakerPanel()
    if not CD.settings then return end
    local f = buildBreakerPanel()
    if not f:IsShown() then f:Show() end
    f:Raise()
    refreshBreakerPanel()
end

function UI.ToggleBreakerPanel()
    local f = buildBreakerPanel()
    if f:IsShown() then
        f:Hide()
    else
        UI.OpenBreakerPanel()
    end
end

-- Periodic 2s UI refresh ONLY while the Chronometry dashboard, Widget, or Boat HUD is active
local uiTicker = nil
local function ensureUITicker()
    if uiTicker or not C_Timer or not C_Timer.NewTicker then return end
    uiTicker = C_Timer.NewTicker(2.0, function()
        if mainFrame and mainFrame:IsShown() then
            UI.Refresh()
        end
        if CD.settings and CD.settings.showWidget then
            refreshWidget()
        end
        if CD.settings and CD.settings.showDockPill then
            refreshDockPill()
        end
    end)
end

-- =========================================================================
-- NATIVE BLIZZARD OPTIONS -> ADDONS PANEL (Esc -> Options -> AddOns)
-- =========================================================================
local optionsRegistered = false
local function registerBlizzardOptions()
    if optionsRegistered then return end
    optionsRegistered = true
    local panel = CreateFrame("Frame", "ChronometryOptionsPanel")
    panel.name = "Chronometry"

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Chronometry  |cff64748bv" .. tostring(CD.VERSION) .. "|r")

    local desc = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    desc:SetWidth(540)
    desc:SetJustifyH("LEFT")
    desc:SetText("Classic wayfinding, Direct vs. Hearthstone router, self-calibrating Flight & Boat timers, cross-alt FP matrix, and XP/hr tempo tracker for WoW: Forever.")

    local openBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    openBtn:SetSize(160, 26)
    openBtn:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -18)
    openBtn:SetText("Open Chronometry")
    openBtn:SetScript("OnClick", function()
        if UI.Toggle then UI.Toggle() end
    end)

    local brkBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    brkBtn:SetSize(170, 26)
    brkBtn:SetPoint("LEFT", openBtn, "RIGHT", 10, 0)
    brkBtn:SetText("Open Breaker Panel")
    brkBtn:SetScript("OnClick", function()
        if UI.OpenBreakerPanel then UI.OpenBreakerPanel() end
    end)

    local rstBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    rstBtn:SetSize(170, 26)
    rstBtn:SetPoint("LEFT", brkBtn, "RIGHT", 10, 0)
    rstBtn:SetText("Reset HUD Positions")
    rstBtn:SetScript("OnClick", function()
        if Core.ResetPositions then Core.ResetPositions() end
    end)

    local cmds = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cmds:SetPoint("TOPLEFT", openBtn, "BOTTOMLEFT", 0, -18)
    cmds:SetWidth(540)
    cmds:SetJustifyH("LEFT")
    cmds:SetText("|cff34d399Slash Commands:|r  /chron (window)  ·  /chron breakers (settings)  ·  /chron fps all  ·  /chron heat  ·  /chron reset")

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, panel.name)
        if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
    elseif InterfaceOptions_AddCategory then
        pcall(InterfaceOptions_AddCategory, panel)
    end
end

-- =========================================================================
-- EVENT SUBSCRIPTIONS
-- =========================================================================
CD.Subscribe(function(event, payload)
    if event == "DB_READY" then
        ensureMinimapButton()
        refreshWidget()
        refreshDockPill()
        ensureUITicker()
        registerBlizzardOptions()
    elseif event == "MINIMAP_TOGGLE" then
        ensureMinimapButton()
        refreshBreakerPanel()
    elseif event == "POSITIONS_RESET" then
        ensureMinimapButton()
        if flightBar then
            flightBar:ClearAllPoints()
            flightBar:SetPoint("TOP", UIParent, "TOP", 0, -72)
        end
        if dockPill then
            dockPill:ClearAllPoints()
            dockPill:SetPoint("TOP", UIParent, "TOP", 0, -108)
        end
        if widgetFrame then
            widgetFrame:ClearAllPoints()
            widgetFrame:SetPoint("TOP", UIParent, "TOP", 0, -36)
        end
        if mainFrame then
            mainFrame:ClearAllPoints()
            mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
        end
    elseif event == "FLIGHT_STATE" or event == "FLIGHT_TICK" then
        updateFlightBar(payload)
    elseif event == "DATA_UPDATED" or event == "ZONE_CHANGED" or event == "SESSION_CHANGED" or event == "WAYPOINT_UPDATED" then
        refreshDockPill()
        if mainFrame and mainFrame:IsShown() then
            UI.Refresh()
        end
        if CD.settings and CD.settings.showWidget then
            refreshWidget()
        end
    end
end)
