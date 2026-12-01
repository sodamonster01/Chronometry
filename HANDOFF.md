# Cadence — HANDOFF (v0.1.0)

**Target Client:** World of Warcraft: Forever (`1.60.1`, `## Interface: 16001`)  
**Live Workspace Path:** `World of Warcraft/_forever_/Interface/AddOns/Cadence/`  
**SavedVariables:** `CadenceDB`  
**Optional Read-Only Bridges:** `AzerothMeteorologyDB` (Mob EV, Farm G/hr, live AH loot pricing), `VigilanceDB` (Zone Enemy Traffic `foes/hr`)  
**Footprint:** 4 standalone Lua modules (`Core.lua`, `TravelData.lua`, `Tracker.lua`, `UI.lua`), zero external libraries, zero `COMBAT_LOG_EVENT_UNFILTERED`.

---

## Architecture (4 Modules)
1. **`Core.lua`** — Safe WoW 12.x (`Forever 1.60.1`) API wrappers (`IsSecret`, `SafeCall`, `GetHearthstoneCooldown`), formatters, `CadenceDB` init, read-only cross-addon bridges (`GetAzMetItemValue`, `GetAzMetZoneIntel`, `GetVigilanceZoneTraffic`), and `/cad` / `/cadence` slash commands.
2. **`TravelData.lua`** — Classic Vanilla 33-zone & 18-dungeon catalog, 52-hub Alliance/Horde transit graph (Flight Masters, Deeprun Tram, Boats, Zeppelins, overland rides), self-calibrating Dijkstra shortest-path solver (`ComputeShortestPath`), level band evaluator (`GREY` / `GREEN` / `YELLOW` / `ORANGE` / `RED`), Direct vs. Hearth dual comparison (`CompareDirectVsHearth`), and Commute Payback calculator (`CalcCommutePayback`).
3. **`Tracker.lua`** — Self-calibrating Flight Path timer (`TakeTaxiNode` hook + `UnitOnTaxi` watcher), self-calibrating Boat/Tram/Zeppelin cycle clock (auto-calibrates on water crossing + 1-click `Mark Docked` / `/cad boat`), 1-second Active / Transit / Town Tempo classifier, per-zone time & XP/hr accumulator, rolling 15m XP/hr + Kills-to-Ding + Rested XP tracker, unified Efficiency Sessions (`StartSession` / `StopSession` with AzMet-linked projected G/hr), and automatic Level-Up Chronicle (`PLAYER_LEVEL_UP`).
4. **`UI.lua`** — Obsidian + Emerald/Gold theme matching AzMet & Vigilance:
   - **`CAD` Minimap Ring Button** (`28×28`, default angle `173°` right underneath `VIG` `144°` and `AM` `115°`, draggable; Left-Click toggles Dashboard, Right-Click starts/stops Session, hover shows live XP/hr, Ding ETA, Tempo %, Current Zone time, and Hearth CD).
   - **Slim Live Flight Progress Bar** (`CadenceFlightBar`, Shift-draggable, auto-shows only while `UnitOnTaxi`).
   - **4-Tab Dashboard (`CadenceFrame`, `780×500`):** `ZONE COMPASS` (`ZONES | DUNGEONS`, `IN-RANGE | ALL`), `TEMPO & SESSIONS` (4 KPIs + 3-segment Active/Transit/Town bar + saved session log), `FLIGHTS & BOATS` (cycle cards + calibrated flight path table), `CHRONICLE` (Zone Time ledger + Level-Up timeline).

## Forever 1.60.1 Engine Safety Rules
- Zero `COMBAT_LOG_EVENT_UNFILTERED`; all event registrations wrapped in `pcall`.
- Guard `issecretvalue()` via `Core.IsSecret` / `Core.SafeCall` on unit, chat, and cooldown reads.
- Zero per-refresh UI closures; zero idle `OnUpdate` frames (1s lightweight ticker in `Tracker.lua`, 2s UI refresh ticker that no-ops when `CadenceFrame` is hidden).
- Validate with `python AzerothMeteorology/tools/lint.py Cadence` before `/reload`.
