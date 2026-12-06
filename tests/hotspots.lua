local messages = {}
function print(message) messages[#messages + 1] = message end

local enabled = true
local spots = {
    { mapID = 1429, cx = 0.6, cy = 0.4, dampedCopperPerHr = 2000, kills = 12, activeSec = 600, lastSeen = 100 },
}
local current = { gx = 4, gy = 6, cx = 0.225, cy = 0.325, dampedCopperPerHr = 1000, kills = 5, activeSec = 250, lastSeen = 90 }
local CD = { Core = {} }
local Core = CD.Core
function Core.IsBreakerOn() return enabled end
function Core.GetAMFarmHotspots() return enabled and spots or {} end
function Core.HasAMFarmBridge() return enabled end
function Core.GetCurrentZone() return "Current Zone" end
function Core.SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end
function Core.FormatGold(value) return tostring(value) .. "c" end
function Core.FormatDuration(value) return tostring(math.floor(value + 0.5)) .. "s" end

C_Map = {
    GetBestMapForUnit = function() return 1411 end,
    GetPlayerMapPosition = function() return { x = 0.22, y = 0.32 } end,
    GetMapInfo = function() return { name = "Destination" } end,
}
AzerothMeteorologyBridge = { GetZoneHeatMap = function(id)
    assert(id == 1411)
    return { current }, current.dampedCopperPerHr
end }
assert(loadfile("TravelData.lua"))("Chronometry", CD)
local Travel = CD.Travel
local route = { directSec = 600, directSteps = {}, hearthReady = false, hearthSec = 200 }
Travel.ComputeRouteToPoint = function() return route end
Travel.EvaluatePathDanger = function() return { level = "HOT", summary = "hearth route" } end

local function spot() return Travel.GetRoutableFarmHotspots(5)[1] end
local result = spot()
assert(result.travelSec == 600 and not result.viaHearth)
assert(result.farmBreakEvenSec == 600 and result.farmBaseline.rate == 1000)
assert(result.lastSeen == 100 and result.farmBaseline.lastSeen == 90)
assert(result.farmBaseline.kills == 5 and result.farmBaseline.activeSec == 250)
Travel.PrintFarmHotspots(5)
assert(messages[#messages]:find("600s farming", 1, true))
assert(messages[#messages]:find("one-way", 1, true))

spots[1].dampedCopperPerHr = 1000
result = spot()
assert(result.farmBreakEvenSec == nil and result.farmBreakEvenReason == "destination not higher than here")
spots[1].dampedCopperPerHr = 500
assert(spot().farmBreakEvenReason == "destination not higher than here")
spots[1].dampedCopperPerHr = 2000
current.kills = 2
assert(spot().farmBreakEvenReason == "current cell needs 3+ kills and a valued sample")
current.kills = 5
current.dampedCopperPerHr = 0
assert(spot().farmBreakEvenSec == nil)
current.dampedCopperPerHr = 1000
current.cx = 0.23
assert(spot().farmBreakEvenReason == "AM grid layout unsupported")
current.cx = 0.225
C_Map.GetPlayerMapPosition = function() return { x = 0.7, y = 0.32 } end
assert(spot().farmBreakEvenReason == "no AM sample in current cell")
C_Map.GetPlayerMapPosition = function() return { x = 1.1, y = 0.32 } end
assert(spot().farmBreakEvenReason == "current position unavailable")
C_Map.GetPlayerMapPosition = function() return nil end
assert(spot().farmBreakEvenReason == "current position unavailable")
C_Map.GetPlayerMapPosition = function() return { x = 0.22, y = 0.32 } end
AzerothMeteorologyBridge.GetZoneHeatMap = function() error("unavailable") end
assert(spot().farmBreakEvenReason == "AM current-cell data unavailable")
AzerothMeteorologyBridge.GetZoneHeatMap = function() return { current } end
route = { hearthSec = 200, hearthReady = false, directSteps = {} }
assert(spot().farmBreakEvenReason == "no available route")
route.hearthReady = true
result = spot()
assert(result.viaHearth and result.travelSec == 200 and result.farmBreakEvenSec == 200)
assert(result.danger and result.danger.summary == "hearth route")
route = { directSec = 0, directSteps = {} }
assert(spot().farmBreakEvenSec == 0)
route.directSec = 600
spots[1].dampedCopperPerHr = 1000.00001
assert(spot().farmBreakEvenReason == "estimate exceeds 100 years")
enabled = false
assert(#Travel.GetRoutableFarmHotspots(5) == 0)
