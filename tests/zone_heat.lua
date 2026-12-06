local frames, timers, messages = {}, {}, {}
local now, combat, shapeAvailable = 100, false, false
local methods = {}
local frameMeta = { __index = function(_, key) return methods[key] or function() end end }

function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:GetWidth() return self.width or 1000 end
function methods:GetHeight() return self.height or 600 end
function methods:SetPoint(...) self.point = { ... } end
function methods:SetText(text) self.text = text end
function methods:SetScript(event, fn) self.scripts = rawget(self, "scripts") or {}; self.scripts[event] = fn end
function methods:SetVertexColor(...) self.color = { ... } end
function methods:SetBlendMode(mode) self.blendMode = mode end
function methods:SetTexture(file) self.file = file; self.atlas = nil end
function methods:SetAtlas(atlas) self.atlas = atlas; self.file = nil end
function methods:SetTexCoord(...) self.texcoord = { ... } end
function methods:SetFrameLevel(level) self.level = level end
function methods:GetFrameLevel() return self.level or 20 end
function methods:GetFrameStrata() return "MEDIUM" end
function methods:IsVisible() return self.shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(value) self.shown = value end
function methods:IsShown() return self.shown end
function methods:CreateTexture() return setmetatable({}, frameMeta) end
function methods:CreateFontString() return setmetatable({}, frameMeta) end
function methods:SetScrollChild(child) self.child = child end

function CreateFrame(_, name, parent)
    local frame = setmetatable({ name = name, parent = parent }, frameMeta)
    frames[#frames + 1] = frame
    return frame
end
function InCombatLockdown() return combat end
function GetTime() return now end
function print(message) messages[#messages + 1] = message end
function CreateFromMixins(base)
    local copy = {}
    for k, v in pairs(base) do copy[k] = v end
    return copy
end
MapCanvasDataProviderMixin = {
    OnAdded = function(self, owner) self.owner = owner end,
}
C_Timer = {
    NewTicker = function(_, fn)
        local ticker = { callback = fn, cancelled = false }
        function ticker:Cancel() self.cancelled = true end
        timers[#timers + 1] = ticker
        return ticker
    end,
}

local canvas = setmetatable({ width = 1000, height = 600 }, frameMeta)
WorldMapFrame = setmetatable({ shown = true, mapID = 1414 }, frameMeta)
function WorldMapFrame:GetMapID() return self.mapID end
function WorldMapFrame:GetCanvas() return canvas end
function WorldMapFrame:GetPinFrameLevelsManager()
    return { GetValidFrameLevel = function() return 20 end }
end
function WorldMapFrame:AddDataProvider(provider)
    self.provider = provider
    provider:OnAdded(self)
end

local children = {
    [1414] = {
        { mapID = 1411, name = "Durotar" },
        { mapID = 1438, name = "Teldrassil" },
        { mapID = 1439, name = "Darkshore" },
        { mapID = 1440, name = "Ashenvale" },
    },
    [1415] = { { mapID = 1429, name = "Elwynn Forest" } },
}
local rectangles = {
    [1411] = { 1414, 0.10, 0.32, 0.10, 0.35 },
    [1438] = { 1414, 0.55, 0.85, 0.10, 0.35 },
    [1439] = { 1414, 0.10, 0.40, 0.55, 0.85 },
    [1440] = { 1414, 0.55, 0.85, 0.55, 0.85 },
    [1441] = { 1414, 0.90, 0.98, 0.85, 0.98 },
    [1429] = { 1415, 0.10, 0.40, 0.10, 0.40 },
}
local function zoneAt(mapID, x, y)
    for id, rect in pairs(rectangles) do
        if rect[1] == mapID and x >= rect[2] and x <= rect[3] and y >= rect[4] and y <= rect[5] then
            return id
        end
    end
end
C_Map = {
    GetMapArtID = function(id) return id end,
    GetMapChildrenInfo = function(id) return children[id] or {} end,
    GetMapRectOnMap = function(id, mapID)
        local rect = rectangles[id]
        if rect and rect[1] == mapID then return rect[2], rect[3], rect[4], rect[5] end
    end,
    GetMapInfoAtPosition = function(mapID, x, y)
        local id = zoneAt(mapID, x, y)
        if id then return { mapID = id } end
    end,
    GetMapHighlightInfoAtPosition = function(mapID, x, y)
        local id = zoneAt(mapID, x, y)
        if id == 1439 and not shapeAvailable then return nil end
        if id == 1429 then return 0, "test-atlas", 1, 1, 0.1, 0.2, x, 0.1 end
        return id, nil, 0.8, 0.9, 0.1, 0.2, x, 0.1
    end,
}

local callbacks = {}
local function hasMessageSince(start, text)
    for i = start, #messages do
        if messages[i]:find(text, 1, true) then return true end
    end
    return false
end
local CD = {
    Core = { FormatDuration = function(value) return tostring(value) .. "s" end },
    settings = {},
    db = { zoneTime = {
        ["Durotar"] = { total = 90, active = 40, transit = 30, town = 20 },
        ["Teldrassil"] = { total = 30 },
        ["Darkshore"] = { total = 200 },
        ["Ashenvale"] = { total = 0 },
        ["Elwynn Forest"] = { total = 45 },
        ["Unknown"] = { total = 900 },
    } },
    Subscribe = function(fn) callbacks[#callbacks + 1] = fn end,
}

assert(loadfile("ZoneHeat.lua"))("Chronometry", CD)
callbacks[1]("DB_READY")
assert(CD.settings.showZoneHeat == false and WorldMapFrame.provider)
CD.ZoneHeat.Toggle()
local layer, legend
for _, frame in ipairs(frames) do
    if rawget(frame, "textures") then layer = frame end
    if rawget(frame, "rows") then legend = frame end
end
assert(layer and legend and layer.shown and legend.shown)
assert(layer.parent == canvas and layer:GetFrameLevel() == 19)
assert(#layer.textures == 2 and #legend.rows == 2)
assert(layer.textures[1].file == 1411 and layer.textures[1].blendMode == "ADD")
assert(layer.textures[1].color[1] == 1 and layer.textures[1].color[2] == 0.15 and layer.textures[1].color[4] == 0.45)
assert(layer.textures[1].texcoord[2] == 0.8 and layer.textures[1].texcoord[4] == 0.9)
assert(layer.textures[2].file == 1438 and layer.textures[2].blendMode == "ADD")
assert(layer.textures[2].color[1] == 0.35 and layer.textures[2].color[2] == 1 and layer.textures[2].color[4] == 0.45)
assert(legend.rows[2].swatch.color[2] == 1 and legend.rows[2].swatch.color[4] == 1)
assert(legend.status.text:find("1 recorded zone", 1, true))
assert(CD.db.zoneTime["Durotar"].total == 90)

CD.db.zoneTime["Teldrassil"].total = 60
timers[#timers].callback()
assert(layer.textures[2].color[1] == 1 and layer.textures[2].color[2] == 0.65 and layer.textures[2].color[4] == 0.45)
shapeAvailable = true
timers[#timers].callback()
assert(#legend.rows == 2)
now = now + 31
timers[#timers].callback()
assert(#legend.rows == 3 and layer.textures[1].file == 1439)
children[1414][5] = { mapID = 1441, name = "No Zone Hit" }
CD.db.zoneTime["No Zone Hit"] = { total = 10 }
local lookup = C_Map.GetMapInfoAtPosition
C_Map.GetMapInfoAtPosition = function(mapID, x, y)
    if zoneAt(mapID, x, y) == 1441 then return { mapID = 1440 } end
    return lookup(mapID, x, y)
end
WorldMapFrame.provider:OnMapChanged()
local statusStart = #messages + 1
CD.ZoneHeat.Status()
assert(hasMessageSince(statusStart, "no exact zone hit in sampled rectangle"))
assert(hasMessageSince(statusStart, "Sample Darkshore (#1439): file 1439"))
assert(hasMessageSince(statusStart, "blend ADD"))
assert(#legend.rows == 3)
C_Map.GetMapInfoAtPosition = lookup
CD.db.zoneTime["No Zone Hit"] = nil
WorldMapFrame.mapID = 1415
WorldMapFrame.provider:OnMapChanged()
assert(layer.shown and legend.shown and #legend.rows >= 1)
assert(layer.textures[1].atlas == "test-atlas" and layer.textures[1].shown and not layer.textures[2].shown)
assert(layer.textures[1].blendMode == "ADD" and layer.textures[1].color[4] == 0.45)
assert(legend.rows[1].entry.name == "Elwynn Forest" and legend.rows[1].shown)
statusStart = #messages + 1
CD.ZoneHeat.Status()
assert(hasMessageSince(statusStart, "atlas test-atlas"))
WorldMapFrame.mapID = 947
WorldMapFrame.provider:OnMapChanged()
assert(not layer.shown and not legend.shown and timers[#timers].cancelled)

WorldMapFrame.mapID = 1414
combat = true
WorldMapFrame.provider:OnMapChanged()
assert(not layer.shown)
combat = false
frames[1].scripts.OnEvent(frames[1], "PLAYER_REGEN_ENABLED")
assert(layer.shown and layer.textures[1].file == 1439 and layer.textures[1].blendMode == "ADD")
local api = C_Map.GetMapRectOnMap
C_Map.GetMapRectOnMap = nil
WorldMapFrame.provider:OnMapChanged()
local start = #messages + 1
CD.ZoneHeat.Status()
assert(not layer.shown and not legend.shown and hasMessageSince(start, "Required map APIs are missing"))
C_Map.GetMapRectOnMap = api
WorldMapFrame.provider:OnMapChanged()
assert(layer.shown)
local childrenAPI = C_Map.GetMapChildrenInfo
C_Map.GetMapChildrenInfo = function() error("client map data unavailable") end
WorldMapFrame.provider:OnMapChanged()
start = #messages + 1
CD.ZoneHeat.Status()
assert(legend.shown and not layer.textures[1].shown)
assert(hasMessageSince(start, "client map data unavailable"))
C_Map.GetMapChildrenInfo = childrenAPI
WorldMapFrame.provider:OnMapChanged()
assert(layer.textures[1].shown)
WorldMapFrame.mapID = 1429
WorldMapFrame.provider:OnMapChanged()
assert(not layer.shown and not legend.shown and timers[#timers].cancelled)
for _, unsupportedID in ipairs({ 12, 13 }) do
    WorldMapFrame.mapID = unsupportedID
    WorldMapFrame.provider:OnMapChanged()
    assert(not layer.shown and not legend.shown)
end
WorldMapFrame.mapID = 1414
canvas.width = 0
WorldMapFrame.provider:OnMapChanged()
assert(not layer.shown and not timers[#timers].cancelled)
start = #messages + 1
CD.ZoneHeat.Status()
assert(hasMessageSince(start, "canvas has no size"))
canvas.width = 1000
timers[#timers].callback()
assert(layer.shown)
WorldMapFrame.mapID = 947
WorldMapFrame.provider:OnMapChanged()
start = #messages + 1
CD.ZoneHeat.Status()
assert(hasMessageSince(start, "expected Kalimdor 1414 or Eastern Kingdoms 1415"))
WorldMapFrame.mapID = 1414
WorldMapFrame.provider:OnMapChanged()
VigilanceMapOverlay = setmetatable({ shown = true }, frameMeta)
function VigilanceMapOverlay:GetFrameLevel() return 2520 end
start = #messages + 1
CD.ZoneHeat.Status()
assert(hasMessageSince(start, "Vigilance map overlay shown; frame level 2520"))
assert(VigilanceMapOverlay.shown)
WorldMapFrame.provider:OnHide()
assert(not layer.shown and timers[#timers].cancelled)
WorldMapFrame.provider:OnShow()
assert(layer.shown)
CD.ZoneHeat.Toggle()
assert(not layer.shown and not legend.shown and timers[#timers].cancelled)
assert(VigilanceMapOverlay.shown)
WorldMapFrame.provider:OnMapChanged()
assert(not layer.shown)
assert(CD.settings.showZoneHeat == false)

CD.Tracker = {
    IsSessionActive = function() return false end,
    GetLiveStats = function() return { xpHr = 0, activePct = 0 } end,
}
CD.Travel = {}
CD.Travel.GetCompassList = function() return {} end
CD.VERSION = "test"
CD.Core.IsBreakerOn = function() return true end
CD.Core.GetPlayerLevel = function() return 1 end
CD.Core.GetPlayerFaction = function() return "Alliance" end
CD.Core.GetCurrentZone = function() return "Durotar" end
CD.Core.HasAMFarmBridge = function() return false end
CD.Core.GetHearthstoneCooldown = function() return 0, true end
CD.Core.GetBindLocationName = function() return "Home" end
CD.Core.FormatXP = function(value) return tostring(value) end
UIParent = setmetatable({}, frameMeta)
tinsert = table.insert
UISpecialFrames = {}
assert(loadfile("UI.lua"))("Chronometry", CD)
CD.UI.OpenTab("CHRONICLE")
local main
for _, frame in ipairs(frames) do
    if rawget(frame, "_zoneMapBtn") then main = frame end
end
assert(main and main._zoneMapBtn.parent == main._tabs.CHRONICLE.parent)
assert(main._zoneMapBtn._label.text == "ZONE MAP")
CD.UI.OpenTab("COMPASS")
assert(main._zoneMapBtn.parent.shown ~= false)
local toggled = false
CD.ZoneHeat.Toggle = function() toggled = true end
main._zoneMapBtn.scripts.OnClick()
assert(toggled)

CD.Core.FormatGold = function(value) return tostring(value) .. "c" end
CD.Core.FormatAgo = function(value) return tostring(value) .. " ago" end
CD.Travel.GetRoutableFarmHotspots = function()
    return {
        { zone = "Durotar", cx = 0.2, cy = 0.3, dampedCopperPerHr = 2000, rawCopperPerHr = 2000,
          confidence = 1, kills = 10, activeSec = 600, killsPerHr = 60, topMobs = {}, travelSec = 600,
          routeSummary = "", lastSeen = 100, farmBaseline = { rate = 1000, kills = 5, activeSec = 250, lastSeen = 90 },
          farmBreakEvenSec = 600 },
        { zone = "Elwynn", cx = 0.4, cy = 0.5, dampedCopperPerHr = 500, rawCopperPerHr = 500,
          confidence = 1, kills = 5, activeSec = 250, killsPerHr = 60, topMobs = {},
          routeSummary = "", farmBreakEvenReason = "no AM sample in current cell" },
    }
end
main._pComp._btnHot.scripts.OnClick()
local modal
for _, frame in ipairs(frames) do
    if frame.name == "ChronometryFarmHotspots" then modal = frame end
end
assert(modal and modal.shown and #modal._rows == 2)
assert(modal._rows[1]._breakEven.text:find("600s farming", 1, true))
assert(modal._rows[2]._breakEven.text:find("no AM sample in current cell", 1, true))
local tooltip = {}
GameTooltip = {
    SetOwner = function() end,
    AddLine = function(_, text) tooltip[#tooltip + 1] = text end,
    AddDoubleLine = function(_, label, value) tooltip[#tooltip + 1] = label .. " " .. value end,
    Show = function() end,
}
modal._rows[1].scripts.OnEnter(modal._rows[1])
assert(table.concat(tooltip, "\n"):find("Last recorded kill: 100 ago", 1, true))
assert(table.concat(tooltip, "\n"):find("Current cell sample: 5 kills", 1, true))
assert(table.concat(tooltip, "\n"):find("Return travel and fees excluded", 1, true))

CD.Questing = {
    IsEventAvailable = function() return true end,
    GetTitle = function() return "Test quest" end,
    GetData = function()
        return { top = { id = 42, xp = 250 }, zones = {
            Durotar = { seconds = 1800, xp = 300, unknownXP = 50, levels = { [10] = { xp = 250, maxXP = 1000 } } },
        } }
    end,
}
CD.UI.OpenTab("QUESTING")
assert(main._pQuest.shown and not main._pChron.shown)
assert(main._pQuest._top.text:find("Test quest", 1, true))
assert(main._pQuest._rows[1]._top.text:find("600 XP/hr", 1, true))
assert(main._pQuest._rows[1]._detail.text:find("25.0%", 1, true))
assert(main._pQuest._rows[1]._detail.text:find("Level unknown: 50 XP", 1, true))
CD.QuestNPCs = { GetCount = function() return 7 end, EventsAvailable = function() return true end }
CD.UI.OpenTab("CHRONICLE")
assert(main._pChron._npcInfo.text:find("quest windows opened: 7", 1, true))
assert(main._pChron._npcInfo.text:find("This character", 1, true))
CD.QuestNPCs.EventsAvailable = function() return false end
CD.UI.Refresh()
assert(main._pChron._npcInfo.text:find("event or identity API unavailable", 1, true))
