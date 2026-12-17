# pixelgame — Fox Game

[![CI](https://github.com/cumin6t9/pixelgame/actions/workflows/ci.yml/badge.svg)](https://github.com/cumin6t9/pixelgame/actions/workflows/ci.yml)
[![Licence: CC BY-SA 3.0](https://img.shields.io/badge/licence-CC%20BY--SA%203.0-blue.svg)](LICENSE)
[![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf.svg)](https://godotengine.org/)

**Open-world 2D pixel-art sandbox RPG prototype in Godot 4 / GDScript** —
exploration, survival, jobs, economy, housing, combat, potions, growth,
and the SCP-686 condition, played as an adult blue fox in a small town
with procedurally seeded regions around it.

> **Status: systems prototype, not yet human-playtested.** Gameplay logic
> is implemented and headless-tested; visuals are semantic placeholders
> (`ColorRect` / `Polygon2D`), there is no final pixel art and no playable
> demo yet. See [`docs/STATUS.md`](docs/STATUS.md) and
> [`docs/ROADMAP.md`](docs/ROADMAP.md).
>
> **Content note:** suggestive themes, adult protagonist; lactation and
> arousal appear as abstract status systems. No explicit content.

## Features (implemented, headless-verified)

- Millbrook town + 5 seeded procedural regions + tunnel side-view
- Movement, jump, interact, combat (attack/block), NPCs, housing/land
- Survival (food/water/sleep), inventory/weight, per-job XP, economy
- Growth, potions, status effects, SCP-686, medical/clinic, saves
- Full status menu (**C**) and cheat/debug menu (**F1**)
- Gameplay logic in plain GDScript systems under `scripts/systems/`, so
  final art can be swapped in without rewriting gameplay
- Pixel-art and Blender helper tools under `tools/`

The protagonist's identity, proportions, palette, and outfit are locked
in [`docs/character/stage-01-spec.md`](docs/character/stage-01-spec.md);
the primary design source of truth is
[`docs/design/game_mechanics_design_notes.md`](docs/design/game_mechanics_design_notes.md).

## Quickstart

Requires Godot **4.7.2 stable** (verify with `godot --version`). No other
dependencies to run the game; the optional art tools under `tools/` need
Python/Pillow or Blender (see their README files).

```sh
git clone https://github.com/cumin6t9/pixelgame.git
cd pixelgame
godot --headless --path . --import   # once, fresh clone: build class cache
godot --path .                       # editor, then press F5 / Run
```

Headless smoke run: `godot --headless --path . --quit-after 5`
(main scene: `scenes/main.tscn`).

## Tests

```sh
godot --headless --path . --import
godot --headless --path . scenes/test_suite.tscn
```

The suite prints PASS/FAIL per check and a final tally, then quits.
CI runs the same import + suite on every push and pull request.

## Controls (defaults)

| Action | Keys |
|---|---|
| Move | WASD / Arrow keys (diagonals allowed) |
| Jump | Space |
| Interact | E |
| Attack | J / Left mouse |
| Block | K / Right mouse |
| Sleep | B (sleep where you stand — risky in the open) |
| Inventory | Tab / I |
| Status menu | C |
| Pause | Esc / P |
| Cheat / debug menu | F1 |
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

## Roadmap

1. Human editor playtest (the main gate) — fix what it finds first.
2. Sprite canvas/art-direction decision, approved Idle frame, palette
   and animation coverage lock.
3. Replace placeholder visuals after the art gate passes.
4. Playable demo / export presets, verified on desktop.

## Contributing

Issues and pull requests are welcome — see
[CONTRIBUTING.md](CONTRIBUTING.md). Good starting points are labelled
[`good first issue`](https://github.com/cumin6t9/pixelgame/labels/good%20first%20issue).

## Licence and attribution

This game is a derivative work based on
[SCP-686](https://scpwiki.com/scp-686) by BeeDee, from the
[SCP Wiki](https://scpwiki.com). In line with the
[SCP Wiki licensing guide](https://scpwiki.com/licensing-guide), this
work is released under the Creative Commons Attribution-ShareAlike 3.0
Unported licence (CC BY-SA 3.0); see [`LICENSE`](LICENSE) for the full
legal text and [`NOTICE`](NOTICE) for attribution details. Contributions
are accepted under the same licence.
