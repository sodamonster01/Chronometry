local now, level, currentXP, maxXP = 100, 10, 500, 1000
local zone, enabled, title = "Durotar", true, nil
local timers, events, requests = {}, {}, {}
function GetTime() return now end
function time() return 1000 + now end
function UnitLevel() return level end
function UnitXP() return currentXP end
function UnitXPMax() return maxXP end
function GetRealZoneText() return zone end
function GetZoneText() return zone end
function CreateFrame()
    local frame = {}
    function frame:RegisterEvent(event) events[event] = true end
    function frame:SetScript(_, callback) self.callback = callback end
    _G.questFrame = frame
    return frame
end
C_Timer = { After = function(delay, callback) timers[#timers + 1] = { at = now + delay, callback = callback } end }
C_QuestLog = {
    GetTitleForQuestID = function() return title end,
    RequestLoadQuestByID = function(id) requests[#requests + 1] = id end,
}
local CD = {
    db = { zoneTime = { Durotar = { total = 10000, xp = 99999 } } },
    charKey = "One-Realm",
    Core = {
        SafeCall = function(fn, ...) if fn then return fn(...) end end,
        IsBreakerOn = function() return enabled end,
    },
    Notify = function() end,
}
assert(loadfile("Questing.lua"))("Chronometry", CD)
local quest = CD.Questing
local function event(name, ...)
    assert(events[name])
    questFrame.callback(questFrame, name, ...)
end
local function advance(seconds)
    now = now + seconds
    local ready, waiting = {}, {}
    for _, timer in ipairs(timers) do
        if timer.at <= now then ready[#ready + 1] = timer else waiting[#waiting + 1] = timer end
    end
    timers = waiting
    for _, timer in ipairs(ready) do timer.callback() end
end

quest.Tick()
local data = quest.GetData()
assert(data.zones.Durotar.seconds == 1 and data.zones.Durotar.xp == 0)
event("QUEST_TURNED_IN", 42, 100, 0)
assert(data.zones.Durotar.xp == 100 and data.zones.Durotar.unknownXP == 100)
assert(data.top.id == 42 and data.top.xp == 100)
assert(quest.GetTitle(42) == "Quest #42" and #requests == 1)
quest.GetTitle(42)
assert(#requests == 1)
title = "A Real Quest"
event("QUEST_DATA_LOAD_RESULT", 42, true)
assert(data.top.title == "A Real Quest")
advance(2)
assert(data.zones.Durotar.unknownXP == 0)
assert(data.zones.Durotar.levels[10].xp == 100 and data.zones.Durotar.levels[10].maxXP == 1000)

event("QUEST_TURNED_IN", 43, 80)
event("PLAYER_LEVEL_UP", 11)
level, maxXP, currentXP = 11, 1200, 100
advance(2)
assert(data.zones.Durotar.unknownXP == 80)
assert(data.zones.Durotar.levels[10].xp == 100)
event("QUEST_TURNED_IN", 44, 500)
assert(data.zones.Durotar.unknownXP == 580 and data.top.id == 44)
advance(3)
currentXP = 100
event("QUEST_TURNED_IN", 45, 200)
advance(2)
assert(data.zones.Durotar.unknownXP == 580)
assert(data.zones.Durotar.levels[11].xp == 200 and data.zones.Durotar.levels[11].maxXP == 1200)
assert(data.top.id == 44) -- top is one reward, not cumulative quest XP

zone = nil
event("QUEST_TURNED_IN", 46, 10)
assert(data.zones["Unknown turn-in zone"].xp == 10)
quest.Tick()
assert(data.zones["Unknown turn-in zone"].seconds == 0)
enabled = false
event("QUEST_TURNED_IN", 47, 900)
assert(data.top.id == 44)

enabled, zone = true, "Elwynn Forest"
CD.charKey = "Two-Realm"
quest.Tick()
local other = quest.GetData()
assert(other ~= data and other.zones["Elwynn Forest"].seconds == 1 and not other.top)
event("QUEST_TURNED_IN", 50, 0)
assert(other.top.id == 50 and other.top.xp == 0 and data.top.id == 44)

CD.Travel = {}
CD.Core.GetCurrentZone = function() return zone or "Azeroth" end
CD.Core.GetPlayerLevel = function() return level end
local tick
C_Timer.NewTicker = function(_, callback) tick = callback; return {} end
assert(loadfile("Tracker.lua"))("Chronometry", CD)
event("PLAYER_ENTERING_WORLD")
assert(tick)
tick()
assert(other.zones["Elwynn Forest"].seconds == 2)
currentXP = 900
event("PLAYER_XP_UPDATE")
assert(other.zones["Elwynn Forest"].xp == 0)
enabled = false
tick()
assert(other.zones["Elwynn Forest"].seconds == 2)

print("questing tests passed")
