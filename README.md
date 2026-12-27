# Diced Frontlines 2.0 — prototype 0.5

Original single-die turn-based roguelike in Lua / LÖVE2D. Version 0.5 adds procedural branching maps, 42 cards, 24 trinkets, build synergies, boss phases, 15 events, bestiary, run history, deterministic seeds, unlockable difficulties and more permanent unlocks.

## Run locally

Install **LÖVE 11.4 or compatible 11.x**. Extract the source archive, then open the folder containing `main.lua` in VS Code.

```sh
love .
```

On Windows, drag the project folder or the separately distributed `.love` file onto `love.exe`, or run in PowerShell:

```powershell
& "C:\Program Files\LOVE\love.exe" .
```

No external Lua dependencies. Steam integration and native executables are not included yet.

## Gameplay

- Eight classes, each with a single immutable attack die. Maximum triggers the class special. Monk d100 normal damage is ceil(roll/10) + attack; cards still use the real 1–100 result.
- Optional defense die rolls automatically; only one equipped. Attack rerolls from Fate Relic and Broken Hourglass (maximum 2 per battle).
- Each chapter has 11–12 columns, 25–40 nodes, variable 8–12-node routes and optional forward shortcuts. The single mini-boss and chapter boss are mandatory. Shops are visible, ordinary encounters remain hidden until visited or revealed by the Oracle. Campaign has 3 chapters and the Fatebreaker; Endless repeats biomes with scaling.
- Shop: single cards, 42 G sealed pack offering 3 distinct cards (choose 1), healing, gear and occasional defense dice/trinkets.
- 42 card designs in six rarities: 12 Common, 10 Uncommon, 8 Rare, 6 Epic, 4 Legendary, 2 Mythic. Six active card slots, no duplicates or card upgrading. Full inventory requires replacement or skipping a reward.
- 24 distinct bound trinkets / five slots. Only purification can remove them. Cursed items give a visible trade-off.
- Poison, burn, bleed, lifesteal; status amplification, guard-to-damage, max-face damage, status/lifesteal trinkets, gold on specials, extra rerolls and one-use Phoenix resurrection. Status damage bypasses armor; refresh retains the greater potency, not indefinite stacking.
- Gold and XP after victories; 25% chance of one card after normal/multi combat, choose 1/3 trinkets after mini-boss (20 G if full), choose 1/3 Rare+ cards and fully heal after chapter boss. Each level gives one of three stat upgrades.
- 15 event definitions (9 general, 2 specific to each of three biomes), including Oracle map reveal, gambling, random card swap, purification and free-card outcomes. Events may be declined before rolling.
- Boss phases: Lich summons a skeleton; Infernal Overlord applies Burn to the hero; Mechanical Titan alternates armor/offense; Fatebreaker has three phases and reacts to high rolls in phase III.

## Meta progression and seeds

- Collection includes paginated card/trinket/skin catalogs, Bestiary (16 enemy types, encounter counts, kills, base stats/traits after discovery) and Run History (last 50 won/lost/abandoned runs, seed, class, gear, chapter, battles, level, damage, turns, special attacks and rooms).
- Standard is available immediately; win Standard to unlock Veteran, win Veteran to unlock Nightmare. Existing campaign wins unlock Veteran on migration.
- Unlocks add new loot to **future runs**. Card and trinket unlock conditions are shown in collection. Defense d6 can still unlock during the run after a chapter boss.
- Seed: enter a numeric/text seed in hero selection or leave empty for a random seed. Maps for each chapter derive independently from the seed. Combat/shop/reward/event RNG state is serialized. Same seed, class, difficulty, starting unlocks, game version and choices reproduce gameplay. Unlocking loot or taking another path can change encounters/loot; the chapter map layouts remain fixed. Replay seed is accessible in history details.

## Controls

| Key / action | Purpose |
| --- | --- |
| Mouse | Click a menu, map node, enemy or button |
| Tab, arrows / Enter | Focus and select controls |
| Mouse wheel / + / − buttons | Map zoom |
| ‹ / › map buttons | Horizontal pan |
| 1–8 | Class / visible map / shop / reward choices |
| F1 / F2 | Select enemy before rolling |
| Space | Roll & attack / keep rolled result / continue |
| R | Attack reroll (when available) |
| I | Equipment overview during a run |
| Esc | Back / save and return to menu; dismiss modals |
| F11 | Fullscreen |

## Files

```
main.lua                 LÖVE callbacks, input and animation scheduler
conf.lua                 App configuration and save identity
game/core/rng.lua        Serializable seeded PRNG
game/core/map.lua        Procedural DAG generation, shortcuts and reveal
game/core/battle.lua     Single-die combat / boss phases
game/core/status.lua     Poison, burn and bleed
game/core/cards.lua      Card rules, rarity and triggers
game/core/trinkets.lua   Bound items and effects
game/core/events.lua     Biome-specific roll-driven events
game/core/progress.lua   Difficulties, unlocks, bestiary, history
game/core/achievements.lua  Cosmetic achievements and equip rules
game/core/run.lua        Run progression, shop, rewards and state transitions
game/core/codec.lua      Bounded data-only save format
game/core/save.lua       Validation, migration and backup
game/data/content.lua    All data definitions
game/ui/ui.lua           Virtual 1280×720 canvas
game/ui/screens.lua      English/Polish screens
assets/                  Replaceable graphic paths, placeholder fallback and fonts
docs/                    Art contract, combat balance and development plan
tests/                   Core, seeded simulations and mock UI tests
```

## Artwork workflow

Read [docs/ASSET_GUIDE_PL.md](docs/ASSET_GUIDE_PL.md). Stable IDs and placeholder paths allow custom art to be added later. Existing animations are code-driven movement / dice rotation / pack reveal; final sprite animations, graphics and audio are not provided. The original project icon and DejaVu fonts (with included license) remain.

## Saves and testing

Version 0.5 uses `progress_v05.df2` and backup. On first launch, settings, unlocked classes, selected skin and prior achievement counters migrate from v0.4 (or older). Old active runs cannot continue under the new map and seed rules; old saves remain untouched. Detailed history and bestiary begin collecting from v0.5.

Run from project directory:
```sh
lua tests/core.lua
lua tests/ui_smoke.lua
lua tests/balance_sim.lua
```
Tested using Lua 5.4, simulated campaigns and mocked graphics API. Real LÖVE rendering, human playtesting, final balancing/artwork and Steam packaging remain next steps.
