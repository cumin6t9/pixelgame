# Known Issues

## Open
- **Sleep is a fast-forward, not simulated time.** Sleeping advances the
  clock 8 in-game hours instantly with event rolls, rather than simulating
  8 hours of world time. Consequence: nothing else in the world advances
  during sleep except the clock. Acceptable for the prototype; a real
  sleep simulation (or explicit "time passes" bookkeeping) is needed
  before world-simulation claims are made.
- **Resource regeneration ticks on in-game days, not real time.** The doc
  says fixed real-time intervals; the prototype uses in-game days for
  testability (see DEFERRED_FEATURES.md §4). Closed game is settled
  separately: nothing runs while closed — no offline catch-up exists
  (verified 2026-12-09: no timestamp in saves, no wall-clock reads,
  load restores stored values exactly).
- **Death-rewind snapshot granularity.** Snapshots are taken once per
  in-game minute, so the rewind point is the newest minute-boundary
  snapshot at least 5 in-game minutes before death — the actual rewind
  is 5–6 in-game minutes, not exactly 5:00. Finer snapshots (e.g. every
  10 in-game seconds) would tighten this at the cost of more copying.
- **Headless rendering limits.** The test suite runs systems headless;
  visual/camera/fade behaviour is exercised only by loading scenes, not
  by pixel verification. Run the game in the editor to eyeball scenes.
- **Procedural regions are placeholder-dense, not designed.** Generated
  regions place trees/rocks/resources by seeded RNG with no biome shaping
  beyond a per-region palette and density. Playable, not pretty.
- **No export templates installed.** Desktop export is untested; only
  in-editor/headless runs are verified.
- **Tunnel side-view is a separate scene with left/right-only movement,**
  but stairs (up/down where present, doc §3) are represented only as a
  transition trigger, not as climbable geometry.
- **SCP-686 25% cap is unreachable inside a region.** "Deep" is measured
  from the region's town exit, and a 48×48-tile region's farthest corner
  is only ~52 tiles away (sqrt(768² + 1504²) px ≈ 1689 px ≈ 52 tiles),
  so the highest chance reachable in normal play is 15% (5% + 2% × 5).
  The 25% cap only bites at 100+ tiles, i.e. positions outside region
  bounds. If the design wants deep sleep to actually reach 25%, the bonus
  per 10 tiles (or the region size) has to change — the formula itself
  is correct per the ruling as stated.

## Resolved
- **2026-12-09 — SCP-686 potion mitigation now applied.** `PotionSystem`
  scales heal amounts by `scp686.potion_mitigation()` (healing potion and
  mysterious-potion heal) when the condition was consumed, and blocks
  cure at mitigation 0.0 (worst stage). `GameState.use_item` passes
  `scp686` in the potion context. 6 new test checks; suite 129/129.
  Scope note: strength/speed/growth potions are NOT scaled — the doc
  (§8.9) leaves which potions mitigate which symptoms open, so no
  per-effect mapping was invented. See ASSUMPTIONS_AND_DECISIONS.md §SCP-686.
