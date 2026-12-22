# Diced Frontlines

Original turn-based dark-fantasy roguelike. 

## Run locally

Install **LÖVE 11.4 or compatible 11.x**. Extract the source archive, then open the folder that contains `main.lua` in VS Code.

```sh
love .
```

On Windows, if LÖVE is not on PATH, drag this project folder onto `love.exe`, or run in PowerShell:

```powershell
& "C:\Program Files\LOVE\love.exe" .
```

Alternatively open the separately distributed `.love` archive with LÖVE. No external Lua dependencies are required. The executable and Steam integration are not included yet.

## Game rules

- Campaign: three chapters with branching paths. Each ends in a chapter boss. Defeat all three to unlock the final gate and encounter the **Fatebreaker**. Endless is a separate mode with repeating chapter themes and increasing enemy power after chapter 3.
- A map has five rows. Only the next connected row may be entered. Routes may include battles, ambushes (two enemies), mini-bosses, shops, camps or events.
- At the start of each turn, your three class dice are rolled. Assign exactly one die to each slot: attack, guard and skill. The result is fixed until a legal reroll.
- Select an enemy before assigning attack or skill; each slot remembers its target. If an earlier action defeats that target, damage is retargeted to a surviving enemy. Guard is shared against all surviving enemies' attacks and resets next turn.
- Enemy attack values are visible before you commit. Armor reduces non-piercing damage. Defeat all enemies before the enemy turn to avoid their attacks. Each hero skill is shown in battle.
- A successful battle awards gold and XP. Levels grant max HP, healing and attack power; choose one extra reward after non-final battles. Shop stock is generated once per visit.
- The initial five classes are Warrior, Mage, Rogue, Barbarian and Monk. Paladin unlocks after beating a chapter boss, Ranger after a mini-boss, and Necromancer after winning the campaign. Permanent unlocks include starting dice and new shop dice.
- English and Polish can be switched in Settings. Permanent progression and current run are saved together, including map position, shop stock, battle dice, assigned slots and target. New Run asks before replacing an active run.

## Controls

| Key / action                                | Purpose                                                                      |
| ------------------------------------------- | ---------------------------------------------------------------------------- |
| Mouse                                       | Click a menu, map node, enemy, die and action                                |
| Tab, arrows                                 | Keyboard focus; Enter activates a focused control                            |
| 1–8                                        | Class selection; in battle 1–3 selects a die; menu choices 1–5 where shown |
| F1 / F2                                     | Select enemy during combat                                                   |
| A / D / S                                   | Assign selected die to attack / guard / skill                                |
| Click an assigned slot with no die selected | Clear that slot                                                              |
| R                                           | Reroll a selected, unassigned die if a Fate Relic charge is available        |
| Space                                       | Commit turn / leave shop                                                     |
| Esc                                         | Back / save and return to menu                                               |
| F11                                         | Fullscreen                                                                   |

## Files

```
main.lua                 LÖVE callbacks, screen routing, settings
conf.lua                 App configuration and save identity
game/core/battle.lua     Independent battle state machine
game/core/run.lua        Run progression, inventory, rewards and unlocks
game/core/map.lua        Branching map generation and legal movement
game/core/codec.lua      Bounded data-only save format
game/core/save.lua       Save validation and backup recovery
game/data/content.lua    Stable IDs, stats, skills, enemy and item records
game/ui/ui.lua           Virtual 1280×720 canvas, reusable UI and assets
game/ui/screens.lua      English/Polish screens
assets/                  Replaceable graphic paths and bundled fonts
docs/                    Asset contract and development plan
tests/                   Core and headless UI smoke tests
```

## Artwork workflow

Read [docs/ASSET_GUIDE_PL.md](docs/ASSET_GUIDE_PL.md). The numbered prototype does **not** contain final character artwork. At runtime, missing/invalid textures are replaced with a neutral pixel-style marker. Drop the PNG at its documented path and restart the game; no code changes are needed. The original project icon is retained. The bundled DejaVu fonts are distributed with their copyright/license notice in `assets/fonts/LICENSE.txt`.

## Tests / limitations

Run `lua tests/core.lua` and `lua tests/ui_smoke.lua` from the project directory (Lua 5.1+; tested using Lua 5.4). The smoke test uses a mock LÖVE graphics/filesystem API and does not render real frames. Real LÖVE runtime testing on Windows/macOS, visual QA, balance, texture/audio implementation and Steam packaging remain next steps. Saves use the new identity `diced_frontlines_2`; original saves are neither loaded nor overwritten.

See [docs/ROADMAP_PL.md](docs/ROADMAP_PL.md).
