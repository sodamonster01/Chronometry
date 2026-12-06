local _, CD = ...
local Core = CD.Core

CD.Questing = {}
local Questing = CD.Questing
local pending = {}
local requestedTitles = {}
local lastLevelChange = nil
local eventAvailable = true

local function characterData()
    if not CD.db or not CD.charKey then return nil end
    if type(CD.db.questing) ~= "table" then CD.db.questing = {} end
    local data = CD.db.questing[CD.charKey]
    if type(data) ~= "table" then
        data = { zones = {}, started = time() }
        CD.db.questing[CD.charKey] = data
    end
    return data
end

local function currentZone()
    local zone = Core.SafeCall(GetRealZoneText)
    if type(zone) ~= "string" or zone == "" then zone = Core.SafeCall(GetZoneText) end
    if type(zone) == "string" and zone ~= "" then return zone end
end

local function zoneData(data, zone)
    local rec = data.zones[zone]
    if not rec then
        rec = { seconds = 0, xp = 0, unknownXP = 0, levels = {} }
        data.zones[zone] = rec
    end
    return rec
end

function Questing.GetData()
    return characterData()
end

function Questing.IsEventAvailable()
    return eventAvailable
end

function Questing.GetTitle(id)
    local data = characterData()
    if data and data.top and data.top.id == id and data.top.title then return data.top.title end
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = Core.SafeCall(C_QuestLog.GetTitleForQuestID, id)
        if type(title) == "string" and title ~= "" then
            if data and data.top and data.top.id == id then data.top.title = title end
            return title
        end
        if C_QuestLog.RequestLoadQuestByID and not requestedTitles[id] then
            requestedTitles[id] = true
            Core.SafeCall(C_QuestLog.RequestLoadQuestByID, id)
        end
    end
    return "Quest #" .. tostring(id)
end

function Questing.Tick()
    local data = characterData()
    if not data then return end
    local zone = currentZone()
    if zone then
        local rec = zoneData(data, zone)
        rec.seconds = rec.seconds + 1
    end
end

local function settleReward(item)
    if item.ambiguous then return end
    local level = Core.SafeCall(UnitLevel, "player")
    local maxXP = Core.SafeCall(UnitXPMax, "player")
    if level ~= item.level or maxXP ~= item.maxXP then return end
    local levels = item.rec.levels
    local rec = levels[item.level]
    if not rec then
        rec = { xp = 0, maxXP = item.maxXP }
        levels[item.level] = rec
    elseif rec.maxXP ~= item.maxXP then
        rec.maxXP = false
    end
    item.rec.unknownXP = item.rec.unknownXP - item.xp
    rec.xp = rec.xp + item.xp
    CD.Notify("DATA_UPDATED")
end

local frame = CreateFrame("Frame")
local ok = pcall(frame.RegisterEvent, frame, "QUEST_TURNED_IN")
if not ok then
    eventAvailable = false
    print("|cffffa500[Chronometry]|r QUEST_TURNED_IN is unavailable; quest XP cannot be recorded.")
end
pcall(frame.RegisterEvent, frame, "PLAYER_LEVEL_UP")
pcall(frame.RegisterEvent, frame, "QUEST_DATA_LOAD_RESULT")
frame:SetScript("OnEvent", function(_, event, questID, xp)
    local now = GetTime()
    if event == "QUEST_DATA_LOAD_RESULT" then
        local data = characterData()
        if xp and data and data.top and data.top.id == questID then
            Questing.GetTitle(questID)
            CD.Notify("DATA_UPDATED")
        end
        return
    end
    if event == "PLAYER_LEVEL_UP" then
        lastLevelChange = now
        for _, item in ipairs(pending) do item.ambiguous = true end
        return
    end
    if not Core.IsBreakerOn("trackTempo") then return end
    local data = characterData()
    if not data then return end
    if (Core.IsSecret and (Core.IsSecret(questID) or Core.IsSecret(xp)))
        or type(questID) ~= "number" or questID <= 0 or type(xp) ~= "number" or xp < 0 then
        data.invalidEvents = (data.invalidEvents or 0) + 1
        if data.invalidEvents == 1 then
            print("|cffffa500[Chronometry]|r A quest turn-in had unavailable or invalid reward data; it was not recorded.")
        end
        CD.Notify("DATA_UPDATED")
        return
    end
    local zone = currentZone() or "Unknown turn-in zone"
    local rec = zoneData(data, zone)
    rec.xp = rec.xp + xp
    rec.unknownXP = rec.unknownXP + xp
    if not data.top or xp > data.top.xp then
        data.top = { id = questID, xp = xp }
    end

    local level = Core.SafeCall(UnitLevel, "player")
    local maxXP = Core.SafeCall(UnitXPMax, "player")
    -- Settle after 2s unless a level-up fires before or during the window.
    if xp > 0 and type(level) == "number" and level > 0
        and type(maxXP) == "number" and maxXP > 0
        and (not lastLevelChange or now - lastLevelChange > 2)
        and C_Timer and C_Timer.After then
        local item = { rec = rec, xp = xp, level = level, maxXP = maxXP }
        pending[#pending + 1] = item
        C_Timer.After(2, function()
            settleReward(item)
            for i, candidate in ipairs(pending) do
                if candidate == item then table.remove(pending, i); break end
            end
        end)
    end
    CD.Notify("DATA_UPDATED")
end)
