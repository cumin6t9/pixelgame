# Status

Systems prototype, headless-verified, **not yet human-playtested**.
Godot 4.7.2, GDScript, placeholder tile blocks (32 px tiles; player
1x2, buildings 2x2), full status menu on **C**, full cheat menu on
**F1**, headless test suite in `scenes/test_suite.tscn`.

Implemented: Millbrook town + 5 seeded procedural regions + tunnel
side-view, movement/jump/interact, survival (food/water/sleep),
inventory/weight, per-job XP, economy/reputation, housing/land,
growth, potions, status effects (poison 48 HP/day, bleeding
10 HP/day/severity, both can kill), SCP-686, combat, medical, saves.

## Design rulings (implemented)

Detail in `dev/ASSUMPTIONS_AND_DECISIONS.md`.

- Death = no respawn; rewind to a snapshot ~5 in-game minutes before
  death (5-6 min in practice, snapshot granularity). No coin loss.
- 10 deaths in a row, same spot (same region, within 128 px) + same
  cause, prompts "Create a new world?" — ignorable; creating asks one
  confirmation and does not overwrite the old save until the next save.
- When the game is closed, nothing runs — no offline regen/progress.
- SCP-686 bottle only appears when sleeping outside (hotel, home, or house
  sleep is exactly 0%): 5% + 2% per 10 tiles deep from the region's
  town exit, cap 25%; town outdoors and tunnel flat 5%; already-owned
  0%. Cheat mode can fully reset SCP-686; normal play never can.
- Balance defaults confirmed, including choking 5% conditional on a
  choke event and water as hydration meter + carried litres.
- Lactation is a status only for now; its animation variant is a
  future asset task (`dev/DEFERRED_FEATURES.md` section 16).
- Player visual is a separate layer over the terrain (feet origin), so
  a taller sprite (e.g. 2.5 tiles) needs no gameplay change.

## Open questions

1. **SCP-686 cap reachability:** a 48x48-tile region's farthest corner
   is ~52 tiles from the exit, so the highest reachable chance is 15%,
   not 25%. Leave it, steepen the per-10-tiles bonus, or enlarge
   regions? (`dev/KNOWN_ISSUES.md`)
2. **Resource regen clock while playing:** the design notes describe
   fixed real-time intervals; the prototype ticks +5/in-game-day. Real
   interval/amount undecided, and whether regen runs during sleep.
   Closed-game is settled: nothing runs. (`dev/DEFERRED_FEATURES.md`
   section 4)
3. **Art direction landing:** final pixel art, canvas size, frame
   counts, and directional coverage are undecided; the working
   approach is 3D-first-then-convert (see `art-pipeline.md`). Needs a
   decision before assets are integrated.

## Next step

Human editor playtest — the main gate. Walk Millbrook, open **C**
(status) and **F1** (cheat), work a shift, buy, sleep rough deep in a
region, fight a thug, bleed, use the clinic, die and rewind, save/load.
Everything so far is headless-verified only; visual layout, camera,
and feel are unproven. Fix what the playtest finds before adding
features.
