# Chronometry

**Classic wayfinding, Direct vs. Hearthstone route planner, self-calibrating Flight Path & Boat timers, level-aware Zone/Dungeon Compass, XP/hr & Gold/hr tempo tracker, and Leveling Chronicle for World of Warcraft: Forever (`1.60.1`).**

Zero external libraries, zero `COMBAT_LOG_EVENT_UNFILTERED`, and 100% standalone — with optional read-only bridges that pull live Mob EV / Gold/hr from **Azeroth Meteorology** and Zone PvP Traffic from **Vigilance** when installed.

## Features
- **Minimap Ring Button (`CHR`), Compact Widget (`/chron widget`) & Opt-In Boat HUD (`/chron dock`):** Circular emerald minimap badge (Left-Click opens dashboard, Right-Click starts/stops a session, Shift-Click toggles Compact Widget) plus toggleable `XP/h · Gold/h` and Boat/Zeppelin countdown HUDs.
- **Level-Aware Zone & Dungeon Compass (`ZONES | DUNGEONS`):** Dynamically color-codes Classic zones and dungeons against your live level, compares **Direct (From Here)** vs. **Via Hearthstone** travel times using your character's actually **discovered Flight Masters** (`[NO FP]` warnings), displays empirical XP/hr, G/hr, **Commute Payback** minutes, and pulls **Vigilance Path Danger** (`Route HOT / ACTIVE` + Rivals along route legs).
- **World Map Pin (`Ctrl+Click`) Auto-Routing (`/chron pin`) & Farm Hotspots (`/chron heat`):** Drop any map pin to compute Direct vs. Fly+Ride vs. Hearth ETA using your live walk/mount speed, step-by-step transit legs, and Vigilance Path Danger — plus an optional **`HOTSPOTS`** modal pulling live **Azeroth Meteorology** silver/hr farm cells with travel ETA and 1-click routing.
- **Self-Calibrating Flight Path Bar, Cross-Alt FP Matrix (`/chron fps all`) & Boat Oracle:** Slim Flight Progress Bar auto-shows while flying; **`FLIGHTS & BOATS`** compares unlocked Flight Masters across all your characters side-by-side (`[Alts Matrix]`), alongside calibrated boat/tram/zeppelin timers that feed live wait times into routes.
- **Tempo Meter, Efficiency Sessions (`/chron start` | `/chron stop`) & Chronicle:** Tracks live rolling XP/hr, Ding ETA, Kills-to-Ding, Rested bars, Projected Gold/hr, **Active / Transit / Town** split, zone hours, and level-up milestones.

## Quick Start
1. Copy the `Chronometry` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Enable **Chronometry** at Character Select.
3. Click the circular **`CHR`** icon on the minimap ring or run `/chron` (`/chron help` for all commands).

## Support
All features are 100% free and open source with no paywalls or in-game nags. If **Chronometry** smooths out your leveling routes and travel planning and you'd like to support ongoing development of the Forever suite:

- **Patreon:** https://www.patreon.com/Vaehl

## Credits & Authors
**Authors:** **Vaehl & Vane (Gemini)**

Designed, directed, and field-tested by **Vaehl**, and co-authored in collaboration with **Vane** (Google Gemini / Antigravity). Part of the zero-library Forever suite alongside [Azeroth Meteorology](https://github.com/sodamonster01/BetaSoul), [Vigilance](https://github.com/sodamonster01/Vigilance), and [Census and Excise](https://github.com/sodamonster01/censusandexcise).
