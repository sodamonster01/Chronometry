local now, notices = 1000, 0
function time() return now end

local CD = {
    db = {},
    charKey = "Vigil-Realm",
    Core = {
        GetPlayerKey = function() return CD.charKey end,
    },
    Notify = function() notices = notices + 1 end,
}

assert(loadfile("Goals.lua"))("Chronometry", CD)
local Goals = CD.Goals

-- Empty state
local o, d, t = Goals.GetCounts("CHAR")
assert(o == 0 and d == 0 and t == 0)
assert(Goals.Add("   ", "CHAR") == nil)

-- Add sample goals for current character
local g1 = Goals.Add("  Reach Level 14  ", "CHAR")
local g2 = Goals.Add("Level up First Aid in City", "CHAR")
local g3 = Goals.Add("Get blues from mailbox", "CHAR")
assert(g1.text == "Reach Level 14" and not g1.done)
assert(g2.id == g1.id + 1 and g3.id == g2.id + 1)
o, d, t = Goals.GetCounts("CHAR")
assert(o == 3 and d == 0 and t == 3 and notices == 3)

-- Check / uncheck toggles strikethrough state & completedAt
now = 1060
Goals.Toggle(g2.id, "CHAR")
assert(g2.done == true and g2.completedAt == 1060)
o, d, t = Goals.GetCounts("CHAR")
assert(o == 2 and d == 1 and t == 3)

Goals.Toggle(g2.id, "CHAR")
assert(g2.done == false and g2.completedAt == nil)
Goals.Toggle(g1.id, "CHAR")
Goals.Toggle(g3.id, "CHAR")
o, d, t = Goals.GetCounts("CHAR")
assert(o == 1 and d == 2 and t == 3)

-- Formal delete via trash bin removes only that goal
assert(Goals.Delete(g1.id, "CHAR") == true)
assert(Goals.Delete(9999, "CHAR") == false)
assert(#Goals.GetList("CHAR") == 2)
o, d, t = Goals.GetCounts("CHAR")
assert(o == 1 and d == 1 and t == 2)

-- ClearCompleted removes remaining checked goals
assert(Goals.ClearCompleted("CHAR") == 1)
assert(#Goals.GetList("CHAR") == 1 and Goals.GetList("CHAR")[1].id == g2.id)

-- Account scope is shared across characters while CHAR scope is isolated
local acctGoal = Goals.Add("Mail linen to tailor alt", "ACCOUNT")
assert(acctGoal and #Goals.GetList("ACCOUNT") == 1)
CD.charKey = "Nymira-Realm"
assert(#Goals.GetList("CHAR") == 0)
assert(#Goals.GetList("ACCOUNT") == 1)

print("goals tests passed")
