# Diced Frontlines 2.0 — prototype 0.4

Original turn-based dark-fantasy roguelike. Version 0.4 adds mystery map nodes, a guaranteed mini-boss, victory loot, level-up choices, cursed trinkets and combat status effects to the v0.3 foundation.

## Run locally

Install **LÖVE 11.4 or compatible 11.x**. Extract the source archive, then open the folder containing `main.lua` in VS Code.

```sh
love .
```

On Windows, if LÖVE is not on PATH, drag this project folder onto `love.exe`, or run in PowerShell:

```powershell
& "C:\Program Files\LOVE\love.exe" .
```

Alternatively open the separately distributed `.love` archive with LÖVE. No external Lua dependencies are required. Executables and Steam integration are not included yet.

## Combat and progression

- Every class has a **single immutable attack die**. The max face triggers the class special. Monk now has d100; normal damage is ceil(roll / 10) + attack, and rolling 100 triggers Inner Light. Cards still use the real 1–100 result.
- Enemy attack intent is visible. Select a target, then roll. Optional defense dice roll automatically, only one equipped. The Fate Relic permits one attack reroll per battle.
- A turn includes basic dice roll, player strike and surviving enemies' counter animation. Animations are cosmetic; outcomes are saved before animation and cannot be rerolled by quitting.
- Campaign: three branching seven-node chapters; non-shop/non-boss nodes hide encounters until entered. Each route crosses exactly one mini-boss and one chapter boss; then the Fatebreaker. Endless cycles themes with scaling enemies.
- Shops contain single cards, one 42 G sealed pack, healing and random gear. A pack presents three distinct unowned cards; select exactly one. Once paid for, the choices are saved. It cannot be reopened for new cards or refunded. Six card slots; when full, replace one card.
- Card rarities: Common, Uncommon, Rare, Epic, Legendary, Mythic. Rarity governs weight, coverage, effect and price. Higher rarities have fewer unique designs.
- Trinkets are distinct, passive, bound to the run and have a separate five-slot limit. No selling or replacing. Random offers in shops and selected event rewards; each mini-boss offers a choice of 3 distinct unowned trinkets (20 G if slots are full). Four cursed trinkets trade a strong positive stat for a penalty. Only the Purifying Flame event permits removing one.
- Map events are randomized. Roll the class die, see which of three bands applies, then accept the outcome. Results are saved and applied exactly once.
- Achievements unlock cosmetic dice skins. Open Collection -> Achievements & skins. Equip any unlocked skin. No stat/probability changes.
- Normal and multi-enemy wins give gold/XP and a 25% chance of one optional card. Chapter bosses give one of three Rare-or-higher cards plus full healing. All rewards are saved before choices. Every level earned offers 3 distinct eligible stat upgrades; select one. Cards are not upgraded individually.
- Poison and burn deal armor-bypassing damage before enemy counters for 3 and 2 enemy phases respectively; bleed deals damage after the next 2 enemy attacks. Reapplying refreshes durations, retaining the greater potency, without accumulating between turns. Lifesteal heals up to the card amount from actual direct damage.
- Experience, item upgrades and permanent unlocks remain. Passive base guard is capped at 4, special power at 6, with separate trinket bonuses.

## Controls

| Key / action | Purpose |
| --- | --- |
| Mouse | Click a menu, map node, enemy or button |
| Tab, arrows | Keyboard focus; Enter activates a focused control |
| 1–8 | Class selection; 1–7 for map/shop/pack/reward choices where shown |
| F1 / F2 | Select enemy before rolling |
| Space | Roll & attack / keep rolled result / leave shop / roll event |
| R | Reroll attack while awaiting a Fate Relic decision |
| I | Equipment overview during a run |
| Esc | Back / save and return to menu; dismiss modals |
| F11 | Fullscreen |

## Files

```
main.lua                 LÖVE callbacks, animation timer, screen routing
conf.lua                 App configuration and save identity
game/core/battle.lua     Single-die battle state machine
game/core/cards.lua      Card rules, rarity draws, triggers, replacement
game/core/trinkets.lua   Bound trinket inventory and stat bonuses
game/core/status.lua     Poison, burn and bleed duration / ticks
game/core/events.lua     Random roll-driven events
game/core/achievements.lua  Cosmetic achievements and equip rules
game/core/run.lua        Run progression, shop, packs, rewards and unlocks
game/core/map.lua        Branching map generation and legal movement
game/core/codec.lua      Bounded data-only save format
game/core/save.lua       Save validation, migration and backup recovery
game/data/content.lua    All data definitions
game/ui/ui.lua           Virtual 1280×720 canvas, reusable UI and assets
game/ui/screens.lua      English/Polish screens
assets/                  Replaceable graphic paths and bundled fonts
docs/                    Asset contract, combat balance and development plan
tests/                   Core, balance simulation and headless UI tests
```

## Artwork workflow

Read [docs/ASSET_GUIDE_PL.md](docs/ASSET_GUIDE_PL.md). The animations work on both placeholders and custom static PNGs. No final sprite animations or textures are bundled. Dice skins provide different cosmetic colors and support individual files for every skin and die. The original project icon is retained. The bundled DejaVu fonts include their copyright/license notice in `assets/fonts/LICENSE.txt`.

## Saves and testing

Version 0.4 uses `progress_v04.df2` and a separate backup. On first launch, settings, unlocks, achievement counters, selected skin and prior campaign/Endless statistics can be imported from 0.3 (or 0.2/0.1). Older active runs cannot continue under the new map/reward rules. Older saves are left untouched. Pending reward, level, status, pack and event choices are saved in v0.4.

Run `lua tests/core.lua`, `lua tests/ui_smoke.lua` and `lua tests/balance_sim.lua` from the project directory (tested using Lua 5.4). The smoke test uses a mock LÖVE API, not actual graphics. Campaign simulations are heuristic, not human playtesting. Real LÖVE runtime checks, full balancing, final pixel-art textures, sprite animation, audio and Steam packaging remain next steps.
