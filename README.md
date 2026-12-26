# Diced Frontlines 2.0 — prototype 0.2

Original turn-based dark-fantasy roguelike. This build replaces the 0.1 dice assignment system with a fixed class die, maximum-roll special attacks, optional defense dice and passive trigger cards.

## Run locally

Install **LÖVE 11.4 or compatible 11.x**. Extract the source archive, then open the folder that contains `main.lua` in VS Code.

```sh
love .
```

On Windows, if LÖVE is not on PATH, drag this project folder onto `love.exe`, or run in PowerShell:

```powershell
& "C:\Program Files\LOVE\love.exe" .
```

Alternatively open the separately distributed `.love` archive with LÖVE. No external Lua dependencies are required. Executables and Steam integration are not included yet.

## Combat and progression

- Every class has a **single immutable attack die**. Attack = rolled value + attack stat. Roll the maximum to perform its class special instead of the usual attack, adding special damage and class-specific effects. The d1 Monk always triggers a weaker special.
- Enemy attack intent is visible. Select a target, then press Roll & attack. An optional defense die rolls once automatically, and its result is added to passive guard. Guard is spent against surviving enemies and resets next turn.
- Without the Fate Relic, one click resolves the turn. If you have a reroll charge, the game pauses after rolling so you can keep the result or reroll your attack once per battle. Defense is never rerolled. Cards and special attacks resolve from the **final** roll only.
- Campaign: three chapters with branching paths and a chapter boss each, then the Fatebreaker. Endless cycles themes with scaling enemies.
- Shops have two card offers (if enough unowned cards remain), healing and other gear. If a better defense die is eligible, it appears in 35% of shop visits. d4 costs 30 G, d6 46 G (after first chapter boss), d8 65 G (after campaign victory). Only one is equipped; buying a stronger one replaces it.
- Cards are passive triggers, purchased with gold, active during the current run. They activate on exact shown faces (or a contiguous set of faces), at most once per turn each. Up to 3 active cards; no duplicate cards. A fourth card requires discarding one without refund. Trigger faces and potency depend on the class die, preventing small dice from triggering full-strength effects every turn.
- Common, rare and epic cards vary in price, potency and trigger coverage. See docs/COMBAT_BALANCE_PL.md.
- Experience, rewards, item upgrades and permanent unlocks remain. Passive guard is capped at 4, special power at 6. Higher defense dice unlock for subsequent runs; class dice cannot be swapped.

## Controls

| Key / action | Purpose |
| --- | --- |
| Mouse | Click a menu, map node, enemy or button |
| Tab, arrows | Keyboard focus; Enter activates a focused control |
| 1–8 | Class selection; 1–5 for map/shop/reward choices where shown |
| F1 / F2 | Select enemy before rolling |
| Space | Roll & attack / keep rolled result / leave shop |
| R | Reroll attack while awaiting a Fate Relic decision |
| Esc | Back / save and return to menu |
| F11 | Fullscreen |

## Files

```
main.lua                 LÖVE callbacks, screen routing, settings
conf.lua                 App configuration and save identity
game/core/battle.lua     Single-die battle state machine
game/core/cards.lua      Card rules, trigger faces and effects
game/core/run.lua        Run progression, shop, rewards and unlocks
game/core/map.lua        Branching map generation and legal movement
game/core/codec.lua      Bounded data-only save format
game/core/save.lua       Save validation, migration and backup recovery
game/data/content.lua    Class dice, stats, skills, enemy, card and item records
game/ui/ui.lua           Virtual 1280×720 canvas, reusable UI and assets
game/ui/screens.lua      English/Polish screens
assets/                  Replaceable graphic paths and bundled fonts
docs/                    Asset contract, combat balance and development plan
tests/                   Core, balance simulation and headless UI tests
```

## Artwork workflow

Read [docs/ASSET_GUIDE_PL.md](docs/ASSET_GUIDE_PL.md). Graphics have not been redesigned; existing asset paths are preserved, with new card paths in assets/cards/. Missing/invalid textures show neutral placeholders. PNGs can be replaced without code changes. The original project icon is retained. The bundled DejaVu fonts include their copyright/license notice in `assets/fonts/LICENSE.txt`.

## Saves and testing

Version 0.2 uses `progress_v02.df2` and a separate backup. On first launch, settings and permanent unlocks can be imported from 0.1; an old active run cannot be continued under the new combat rules. The 0.1 save is left untouched.

Run `lua tests/core.lua`, `lua tests/ui_smoke.lua` and `lua tests/balance_sim.lua` from the project directory (tested using Lua 5.4). The smoke test uses a mock LÖVE API, not actual graphics. The campaign simulation uses a deterministic heuristic, not human playtesting. Real LÖVE runtime checks, full balancing, animations, final textures, audio and Steam packaging remain next steps.
