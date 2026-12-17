# pixelgame — Fox Game

Open-world 2D pixel-art sandbox prototype built with Godot 4.7.2 and
GDScript. The player is an adult blue fox (180 cm; identity, proportions,
palette, and outfit locked in `docs/character/stage-01-spec.md`):
exploration, survival, jobs, economy, growth, potions, NPCs, housing,
combat, and the SCP-686 condition. The primary design source of truth is
`docs/design/game_mechanics_design_notes.md`.

**Status:** systems prototype with semantic placeholder visuals only
(`ColorRect` / `Polygon2D` placeholders). Not yet human-playtested, no
final pixel art, no playable demo. Gameplay logic lives in plain GDScript
systems under `scripts/systems/` so art can be swapped later without
rewriting gameplay. See `docs/STATUS.md` and `docs/ROADMAP.md`.

**Content note:** suggestive themes and an adult protagonist in a bikini
outfit; lactation and arousal appear as abstract status systems. No
explicit content.

## Requirements

- Godot **4.7.2 stable** (editor binary, headless-capable). Verify with
  `godot --version`.
- No other dependencies to run the game. The optional art tools under
  `tools/` need Python/Pillow or Blender; see their README files.

## Run

A fresh clone needs one headless import first so Godot generates its
class cache:

```sh
godot --headless --path . --import   # once, fresh clone only
godot --path .                       # editor, then press F5 / Run
# or headless smoke run (runs main scene briefly):
godot --headless --path . --quit-after 5
```

Main scene: `scenes/main.tscn`.

## Tests

```sh
godot --headless --path . --import
godot --headless --path . scenes/test_suite.tscn
```

The suite prints PASS/FAIL per check and a final tally, then quits.
CI runs the same import + suite on every push and pull request.

## Controls (defaults; registered at runtime by `GameState`)

| Action | Keys |
|---|---|
| Move | WASD / Arrow keys (diagonals allowed) |
| Jump | Space (works everywhere; clears obstacles while airborne) |
| Interact | E |
| Attack | J / Left mouse |
| Block | K / Right mouse |
| Sleep | B (sleep where you stand — risky in the open) |
| Inventory | Tab / I |
| Status menu (vitals, attributes, body parts, conditions, SCP-686, jobs, housing, growth) | C |
| Pause | Esc / P |
| Cheat / debug menu (time, save/load, Items, Conditions, SCP-686, Events, Vitals, Teleport) | F1 |
| Save / Load slot 1 | F5 / F9 |

## Project layout

```
project.godot            Godot 4.7 project, main scene, autoloads
scenes/                  main.tscn, player.tscn, test_suite.tscn
scripts/
  main.gd                Scene orchestration
  autoload/              GameState (owns all systems, input map), TimeManager
  systems/               Plain GDScript classes: time, stats, survival,
                         inventory, items, jobs, economy, npcs, growth,
                         potions, status, scp686, world_gen, housing,
                         combat, medical, save
  entities/              player, interactable, town/region/tunnel builders
  ui/                    hud, placeholders, camera transition
docs/
  STATUS.md              Current status, design rulings, open questions
  ROADMAP.md             Playtest, art gates, demo
  design/                Game design notes and proposals
  character/             Character spec and pipeline brief
  art-pipeline.md        Art approach, gates, provenance boundary
  dev/                   Implementation log, decisions, deferred features,
                         suggested additions, known issues
tools/pixel/             Pixel conversion and Idle blockout tools
tools/blender/           Headless GLB inspection/render tools
tests/                   Headless GDScript test harness
ASSET_PROVENANCE.md      Included/excluded asset provenance
LICENSE, NOTICE          CC BY-SA 3.0 licence and attribution
```

## Licence and attribution

This game is a derivative work based on
[SCP-686](https://scpwiki.com/scp-686) by BeeDee, from the
[SCP Wiki](https://scpwiki.com). In line with the
[SCP Wiki licensing guide](https://scpwiki.com/licensing-guide), this
work is released under the Creative Commons Attribution-ShareAlike 3.0
Unported licence (CC BY-SA 3.0); see `LICENSE` for the full legal text
and `NOTICE` for attribution details.
