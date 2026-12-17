# Contributing to pixelgame

Thanks for your interest. Issues and pull requests are welcome.

## Setup

Requires Godot **4.7.2 stable**.

```sh
git clone https://github.com/cumin6t9/pixelgame.git
cd pixelgame
godot --headless --path . --import   # once, fresh clone: build class cache
godot --path .
```

## Tests

```sh
godot --headless --path . --import
godot --headless --path . scenes/test_suite.tscn
```

The suite is headless and deterministic; new systems logic should come with checks in the existing harness. CI runs the same import + suite on every push and
pull request; please make sure it passes locally before opening a PR.

## Pull requests

- Keep changes scoped: one fix or feature per PR, with a short
  explanation of what changed and why.
- Match the existing GDScript style; no new addons/dependencies without
  discussing it in an issue first.
- Update docs (README / docs/STATUS.md) when behaviour or controls change.
- Note honestly what you verified: headless tests, editor run, playtest.

## Licence of contributions

This project is a derivative work based on SCP-686 by BeeDee (SCP Wiki) and is released under CC BY-SA 3.0 (see LICENSE and NOTICE). By contributing you agree your contribution is licensed under CC BY-SA 3.0 with attribution preserved. Do not add assets whose provenance/licence is unclear — see ASSET_PROVENANCE.md; external assets need source, author/service, licence/terms, redistribution permission, and attribution recorded before they are added.
