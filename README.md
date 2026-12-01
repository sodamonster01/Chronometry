# Chronometry

**Classic wayfinding, Direct vs. Hearthstone route planner, self-calibrating Flight Path & Boat timers, level-aware Zone/Dungeon Compass, XP/hr & Gold/hr tempo tracker, and Leveling Chronicle for World of Warcraft: Forever (`1.60.1`).**

Zero external libraries, zero `COMBAT_LOG_EVENT_UNFILTERED`, and 100% standalone — with optional read-only bridges that pull live Mob EV / Gold/hr from **Azeroth Meteorology** and Zone PvP Traffic from **Vigilance** when installed.

## Features
- **Minimap Ring Button (`CHR`) & Compact Widget Mode (`/chron widget`):** Draggable emerald minimap button (Left-Click opens dashboard, Right-Click starts/stops a session, Shift-Click toggles Widget Mode) plus a sleek single-line **`XP/h · Gold/h`** HUD pill.
- **Level-Aware Zone & Dungeon Compass (`ZONES | DUNGEONS`):** Dynamically color-codes Classic zones and dungeons (`Grey / Green / Yellow / Orange / Red`) against your live level, compares **Direct (From Here)** vs. **Via Hearthstone** travel times side-by-side (inn-name & Hearthstone CD aware, highlighting when hearthing saves time), and displays empirical XP/hr, G/hr, **Commute Payback** minutes, and optional Vigilance PvP heat (`foes/hr`).
- **Self-Calibrating Flight Path Bar & Boat/Tram/Zeppelin Oracle:** Slim Flight Progress Bar appears automatically while flying and refines every flight leg to your exact measured seconds on Forever. Boat, Tram, and Zeppelin cycle cards auto-calibrate on crossings or via 1-click `Mark Docked` (`/chron boat`).
- **Tempo Meter & Efficiency Sessions (`/chron start` | `/chron stop`):** Tracks live rolling XP/hr, Ding ETA, Kills-to-Ding, Rested bars, Projected Gold/hr (valued via live AzMet prices when installed), and your **Active / Transit / Town** percentage split.
- **Leveling Chronicle & Zone Time Ledger:** Automatically logs total time and empirical XP/hr in every zone you visit, plus permanent level-up milestones.

## Quick Start
1. Copy the `Chronometry` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Enable **Chronometry** at Character Select.
3. Click **`CHR`** on the minimap ring or run `/chron` (`/chron help` for all commands).

## Support
All features are 100% free and open source with no paywalls or in-game nags. If **Chronometry** smooths out your leveling routes and travel planning and you'd like to support ongoing development of the Forever suite:

- **Patreon:** https://www.patreon.com/Vaehl

## Credits & Authors
**Authors:** **Vaehl & Vane (Gemini)**

Designed, directed, and field-tested by **Vaehl**, and co-authored in collaboration with **Vane** (Google Gemini / Antigravity). Part of the zero-library Forever suite alongside [Azeroth Meteorology](https://github.com/sodamonster01/BetaSoul) and [Vigilance](https://github.com/sodamonster01/Vigilance).
