local _, CD = ...
local Core = CD.Core

CD.QuestNPCs = {}
local QuestNPCs = CD.QuestNPCs
local available = type(UnitGUID) == "function"
local questEvents = { "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE" }

local function characterSet(create)
    if not CD.db or not CD.charKey then return nil end
    if type(CD.db.questNPCs) ~= "table" then
        if not create then return nil end
        CD.db.questNPCs = {}
    end
    local set = CD.db.questNPCs[CD.charKey]
    if type(set) ~= "table" and create then
        set = {}
        CD.db.questNPCs[CD.charKey] = set
    end
    return set
end

function QuestNPCs.GetCount()
    local count = 0
    for _ in pairs(characterSet(false) or {}) do count = count + 1 end
    return count
end

function QuestNPCs.EventsAvailable()
    return available
end

local frame = CreateFrame("Frame")
for _, event in ipairs(questEvents) do
    if not pcall(frame.RegisterEvent, frame, event) then
        available = false
    end
end
if not available then
    print("|cffffa500[Chronometry]|r A quest window event or NPC identity API is unavailable; the quest NPC count may be incomplete.")
end

frame:SetScript("OnEvent", function(_, event, questStartItemID)
    if event == "QUEST_DETAIL" and
        ((Core.IsSecret and Core.IsSecret(questStartItemID))
            or (questStartItemID ~= nil and questStartItemID ~= 0)) then
        return
    end
    local guid = Core.SafeCall(UnitGUID, "questnpc") or Core.SafeCall(UnitGUID, "npc")
    if type(guid) ~= "string" then return end
    local id = guid:match("^Creature%-[^%-]+%-[^%-]+%-[^%-]+%-[^%-]+%-(%d+)%-[^%-]+$")
    if not id or tonumber(id) == 0 then return end
    local set = characterSet(true)
    if set and not set[id] then
        set[id] = true
        CD.Notify("DATA_UPDATED")
    end
end)
