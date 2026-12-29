# Diced Frontlines 2.0 — HUD Overhaul 0.10

Original single-die turn-based roguelike in Lua / LÖVE2D. Version 0.10 is a visual-only overhaul: an arena occupying 55% of the screen, a central chapter-specific tray below the arena, portrait cards in a separate six-slot left panel, illustrated circular action/skill buttons on the right, a compact portrait/HP/crystal HUD, redesigned menu, map, shop, packs, reward selection, inventory and collection screens. Includes 64 action icons, 42 new card illustrations, six rarity frames and four tray textures. Combat rules, seeded runs and schema 9 are unchanged. See [docs/HUD_V10_PL.md](docs/HUD_V10_PL.md). Version 0.9 replaces rolling sprite overlays with 16 UV-textured convex 3D polyhedra, an animated shared chapter-specific tray, synchronized result reveals and material SFX. All combat starts with zero energy; basic actions generate two, and each class has a distinct cap. Most skills are energy-only; a few powerful skills retain cooldowns. Version 0.8 is a complete first-pass visual overhaul: original project-specific dark fantasy artwork, 192×192 sprites with pose-based four-frame animation rows, distinct bosses and phase variants, four illustrated arenas, thematic maps, textured dice and nine skin materials, 42 illustrated cards, 24 relics, merchant and event artwork, a dark fantasy HUD and improved effects. Combat and progression rules are unchanged from v0.7. Version 0.7 turns combat into sequential dice duels: every enemy has its own fixed die, visible intent, actual roll, unique maximum-face special and stagger bar. Class-specific Perfect Guard reactions, action diversity, support enemies, elite/boss cards and enrage reward tactical choices. The action-before-roll class system, statuses, arena animations and automatic victory rewards from v0.6 remain. Procedural maps, 42 cards, 24 trinkets, events, bestiary, seeded runs and difficulty unlocks remain.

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
- Choose one hero-specific action and a target before rolling. Free actions generate 2 energy; skills spend energy and only exceptional skills retain cooldowns. Learn one new skill at levels 3 and 5. Low results interact with each class passive. Optional defense die rolls automatically. Rerolls come from relics, Ward of Ash, Mana Shield or Inner Harmony (maximum 2 total per fight).
- Each chapter has 11–12 columns, 25–40 nodes, variable 8–12-node routes and optional forward shortcuts. The single mini-boss and chapter boss are mandatory. Shops are visible, ordinary encounters remain hidden until visited or revealed by the Oracle. Campaign has 3 chapters and the Fatebreaker; Endless repeats biomes with scaling.
- Shop: single cards, 42 G sealed pack offering 3 distinct cards (choose 1), healing, gear and occasional defense dice/trinkets.
- 42 card designs in six rarities: 12 Common, 10 Uncommon, 8 Rare, 6 Epic, 4 Legendary, 2 Mythic. Six active card slots, no duplicates or card upgrading. Full inventory requires replacement or skipping a reward.
- 24 distinct bound trinkets / five slots. Only purification can remove them. Cursed items give a visible trade-off.
- Poison, burn, bleed, lifesteal, Stun, Weakness (−30% outgoing damage), Vulnerability (+30% incoming direct damage), Freeze (−50% outgoing damage); status amplification, guard-to-damage, max-face damage, status/lifesteal trinkets, gold on specials, extra rerolls and one-use Phoenix resurrection. Status damage bypasses armor; refresh retains the greater potency, not indefinite stacking.
- Gold and XP after victories; 25% chance of one card after normal/multi combat, choose 1/3 trinkets after mini-boss (20 G if full), choose 1/3 Rare+ cards and fully heal after chapter boss. Each level gives one of three stat upgrades.
- 15 event definitions (9 general, 2 specific to each of three biomes), including Oracle map reveal, gambling, random card swap, purification and free-card outcomes. Events may be declined before rolling.
- Enemy intent shows the possible pre-block damage range, defense, healing, support or charging action. Living enemies roll one at a time after the hero; a defeated, broken, stunned or interrupted foe cannot roll. Enemy dice remain fixed across chapters and difficulties; damage strength scales separately. Maximum faces trigger individual specials, minimum faces weaken the base action. Elites and bosses use six separate roll-triggered enemy card designs.
- Each foe has a 100-point Stagger meter. Breaking a foe cancels its next action and exposes it to the next direct hero hit (+25% damage, ignores armor). Break actions also pierce half the target's armor. Changing action family earns +1 damage and +7 stagger; three successive changes earn one energy. High defense rolls trigger the class-specific Perfect Guard reaction. Enemies can protect, heal and buff allies; selected foes enrage from turn 5. Interrupt skills cancel charge/heavy attacks; unused guard expires. Multi encounters contain two or three foes. Boss phases: Lich summons a skeleton and heals; Infernal Overlord burns the hero; Mechanical Titan alternates armor/offense; Fatebreaker has three phases and high-pressure specials in phase III. Bosses resist repeated hard control.
- Victory gold and XP appear on the arena. Only real choices open an arena overlay; otherwise the map opens automatically. Combat speed can be set to ×1, ×1.5 or ×2. Sound effects are optional.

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
| F1 / F2 / F3 | Select enemy before rolling |
| 1–7 (combat) | Select class action |
| Space | Roll selected action / keep rolled result / proceed in other screens |
| R | Attack reroll (when available) |
| L | Expand combat log (mouse wheel scrolls) |
| I | Equipment overview during a run |
| Esc | Back / save and return to menu; dismiss modals |
| F11 | Fullscreen |

## Files

```
main.lua                 LÖVE callbacks, input and animation scheduler
conf.lua                 App configuration and save identity
game/core/rng.lua        Serializable seeded PRNG
game/core/map.lua        Procedural DAG generation, shortcuts and reveal
game/core/battle.lua     Single-die combat / stagger / boss phases
game/core/replay.lua     Sequential presentation timeline
game/core/status.lua     Damage-over-time and control effects
game/core/sfx.lua        Optional combat sound effects
game/core/cards.lua      Card rules, rarity and triggers
game/core/trinkets.lua   Bound items and effects
game/core/events.lua     Biome-specific roll-driven events
game/core/progress.lua   Difficulties, unlocks, bestiary, history
game/core/achievements.lua  Cosmetic achievements and equip rules
game/core/run.lua        Run progression, shop, rewards and state transitions
game/core/codec.lua      Bounded data-only save format
game/core/save.lua       Validation, migration and backup
game/data/content.lua    Persistent data definitions
game/data/actions.lua    Class actions, passives, Perfect Guard, learned skills
game/data/enemy_combat.lua  Enemy dice, specials and cards
game/ui/ui.lua           Virtual 1280×720 canvas / dark fantasy interface
game/ui/visual.lua       Artwork, sprite sheets, parallax, effects and rarity frames
game/ui/screens.lua      English/Polish screens
assets/                  Complete starter art pack and replaceable texture paths
art_sources/             Original generated atlases (source ZIP only)
tools/build_art.py       Optional offline conversion of atlases into game assets
docs/                    Art contract, combat balance and development plan
tests/                   Core, seeded simulations and mock UI tests
```

## Artwork workflow

Read [docs/ART_V08_PL.md](docs/ART_V08_PL.md) and [docs/ASSET_GUIDE_PL.md](docs/ASSET_GUIDE_PL.md). Sprite cells are exactly 192×192 px. All runtime images can be replaced using stable filenames; no Python or external dependencies are required to run the game. The source archive includes the generated source atlases and an optional offline asset conversion script. The project-specific first-pass artwork uses separate generated idle, attack, guard and special poses where available; four-frame rows combine these key poses with pixel-sampled transformations for idle, attacks, hurt and death. Boss phase variants use different poses, palettes and coded auras. Dice are actual convex 3D models with engraved UV-number textures, projected by a software 3D renderer inside LÖVE2D. The animation uses a predetermined seeded result, decelerating spin and damped bounces, not independent physics RNG. d100 has 100 faces. Material SFX and maximum cues are new; no music added. See [docs/DICE_V09_PL.md](docs/DICE_V09_PL.md).

## Saves and testing

Versions 0.9 and 0.10 use schema 9 and `progress_v09.df2` (plus backup). Existing v0.7/v0.8 saves are migrated without overwriting the old files. Active battle energy/cooldowns are adjusted, and an already rolled skill remains payable. Older versions retain permanent-profile migration behavior.

Run from project directory:
```sh
lua tests/core.lua
lua tests/ui_smoke.lua
lua tests/combat_v06.lua
lua tests/main_v06.lua
lua tests/combat_v07.lua
lua tests/main_v07.lua
lua tests/visual_v08.lua
lua tests/balance_sim.lua
```
See [COMBAT_V07_PL.md](docs/COMBAT_V07_PL.md), [TEST_REPORT_V07_PL.md](docs/TEST_REPORT_V07_PL.md) and [TEST_REPORT_V08_PL.md](docs/TEST_REPORT_V08_PL.md). Tested using Lua 5.4, simulated campaigns and mocked graphics API. Real LÖVE rendering, human playtesting, final balancing/artwork and Steam packaging remain next steps.
