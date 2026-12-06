local frames, guids, notices = {}, {}, 0
function CreateFrame()
    local frame = { events = {} }
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:SetScript(_, callback) self.callback = callback end
    frames[#frames + 1] = frame
    return frame
end
function UnitGUID(unit) return guids[unit] end
local CD = {
    db = {},
    charKey = "One-Realm",
    Core = {
        SafeCall = function(fn, ...) if fn then return fn(...) end end,
        IsSecret = function() return false end,
    },
    Notify = function() notices = notices + 1 end,
}
assert(loadfile("QuestNPCs.lua"))("Chronometry", CD)
local frame = frames[1]
local function fire(event, ...)
    if frame.events[event] then frame.callback(frame, event, ...) end
end
local function creature(id, spawn)
    return "Creature-0-42-0-123-" .. id .. "-" .. spawn
end

assert(CD.QuestNPCs.GetCount() == 0 and not CD.db.questNPCs)
guids.target = creature(999, "0001")
fire("PLAYER_TARGET_CHANGED")
fire("GOSSIP_SHOW")
fire("MERCHANT_SHOW")
fire("QUEST_DETAIL")
assert(CD.QuestNPCs.GetCount() == 0 and not CD.db.questNPCs)

guids.questnpc = creature(12, "AAA")
fire("QUEST_GREETING")
assert(CD.QuestNPCs.GetCount() == 1 and notices == 1)
fire("QUEST_DETAIL")
guids.questnpc = creature(12, "BBB")
fire("QUEST_PROGRESS")
fire("QUEST_COMPLETE")
assert(CD.QuestNPCs.GetCount() == 1 and notices == 1)

guids.questnpc = creature(13, "AAA")
fire("QUEST_DETAIL", 1234)
assert(CD.QuestNPCs.GetCount() == 1)
fire("QUEST_DETAIL", 0)
assert(CD.QuestNPCs.GetCount() == 2 and notices == 2)
guids.questnpc = nil
guids.npc = creature(15, "AAA")
fire("QUEST_DETAIL", 0)
assert(CD.QuestNPCs.GetCount() == 3 and notices == 3)
guids.npc = nil

guids.questnpc = "Player-1-1234"
fire("QUEST_COMPLETE")
guids.questnpc = "GameObject-0-42-0-123-1234-AAAA"
fire("QUEST_PROGRESS")
guids.questnpc = "Creature-0-42-0-123-0-AAAA"
fire("QUEST_PROGRESS")
guids.questnpc = "Creature-malformed"
fire("QUEST_DETAIL")
assert(CD.QuestNPCs.GetCount() == 3)

CD.Core.IsSecret = function(value) return value == "secret" end
guids.questnpc = creature(14, "AAA")
fire("QUEST_DETAIL", "secret")
assert(CD.QuestNPCs.GetCount() == 3)
CD.Core.IsSecret = function() return false end

CD.charKey = "Two-Realm"
assert(CD.QuestNPCs.GetCount() == 0)
guids.questnpc = creature(12, "CCC")
fire("QUEST_DETAIL")
assert(CD.QuestNPCs.GetCount() == 1)
CD.charKey = "One-Realm"
assert(CD.QuestNPCs.GetCount() == 3)
assert(loadfile("QuestNPCs.lua"))("Chronometry", CD)
assert(CD.QuestNPCs.GetCount() == 3)

local originalCreateFrame = CreateFrame
function CreateFrame()
    local failed = originalCreateFrame()
    function failed:RegisterEvent(event)
        if event == "QUEST_PROGRESS" then error("unsupported event") end
        self.events[event] = true
    end
    return failed
end
assert(loadfile("QuestNPCs.lua"))("Chronometry", CD)
assert(not CD.QuestNPCs.EventsAvailable() and CD.QuestNPCs.GetCount() == 3)

print("quest NPC tests passed")
