# Implementation Progress

## Completed
- [x] 2026-12-09 — Project scaffold: Godot 4.7.2 verified
  (`4.7.2.stable.official.ed1daf0bf`, SHA-512 checked), `project.godot`,
  `.gitignore`, docs skeleton, design-doc copy in `docs/design/`.
- [x] 2026-12-09 — All 17 gameplay systems implemented as plain
  `RefCounted` GDScript classes (`scripts/systems/`): time, stats,
  survival (hunger/hydration/choking/forced sleep), inventory
  (weight/slots/SCP-686 binding/chest), items, jobs (per-job XP, pay,
  ranks, global reputation), economy (coin, reputation pricing),
  NPCs (schedules, respect, trade refusal), growth (100-day events,
  12 levels, cap 10, potion routes), potions (incl. mysterious with
  sleep-obtained bad chance), status effects (incl. abstract arousal),
  SCP-686 (binding, onset, monthly window, deterioration, worst stage),
  world gen (seeded, persisted, finite deposits, regen/build rules),
  housing (hotel/room/land/build/demolish), combat (melee, block,
  thugs, sleep theft), medical (severity 1–3, clinic), save (JSON,
  3 slots, versioned).
- [x] 2026-12-09 — Death rewind + closed-game ruling (design ruling): respawn
  removed (`GameState.die()` → `rewind_after_death()`,
  `SurvivalState.revive_at_town()` deleted, HUD death panel is now
  "Rewind 5 minutes", main scene rebuilds the rewound region and
  restores the snapshot position; `GameState.player_position` is now
  synced from the live player every frame so snapshots hold a real
  position). Rolling snapshots: full save payload, 1 per in-game
  minute, last 10 minutes kept; rewind restores the newest snapshot
  ≥ 5 in-game minutes before death, or the earliest snapshot if < 5
  minutes elapsed — including SCP-686 deterioration inside the window.
  Closed game: verified no offline catch-up exists (no timestamp in
  saves, no wall-clock reads); regen stays +5/in-game-day while
  playing only. Interpretation flag recorded in
  ASSUMPTIONS_AND_DECISIONS.md and DEFERRED_FEATURES.md §5 ("fully
  reset" read as rewind, not a new-game wipe — confirmed the same day. Other
  defaults confirmed unchanged at that point (choking conditional,
  water = hydration + carried litres); the SCP-686 5%-per-sleep default
  was later superseded by the acquisition-scope ruling below
  (outdoors only, distance-scaled).
- [x] 2026-12-09 — Repeated-death new-world prompt (confirmed
  rewind reading): `GameState` tracks a consecutive-death streak
  (same cause exact string + same region within 128 px, 30-in-game-min
  survival gap breaks it, measured by an accumulated alive-seconds
  counter, not the rewound clock). At 10 deaths the HUD prompts
  "Create a new world?" after the rewind; Continue dismisses it and
  resets the streak, Create asks one confirmation then
  `start_new_world()` re-instantiates all systems with a fresh seed
  (guaranteed different), day 1 06:00, Millbrook start, starting kit.
  The streak survives rewinds and is persisted in saves (load restores
  it — the brief's load-reset line conflicts with its persist
  preference; persistence wins, see ASSUMPTIONS). Old save file is not
  overwritten until the next save in the new world. 53 new checks.
- [x] 2026-12-09 — SCP-686 acquisition scope (chosen option):
  outdoors only, 5% + 2% per 10 tiles deep from the region's town exit,
  cap 25%; safe sleep exactly 0% (fixed the bug where the safe branch
  also rolled 5% — now enforced inside `SurvivalState.sleep()`); town
  outdoors and tunnel flat 5%; already-owned 0% (roll suppressed, and
  `Inventory.acquire_scp686()` was already idempotent). Chance computed
  by pure `GameState.scp686_chance_for()` and wired through
  `sleep_now()`; 21 new checks.
- [x] 2026-12-09 — Scenes + wiring: main scene (Millbrook handcrafted
  town: bakery/smithy/farm/potion shop/general store/hotel/clinic,
  8 NPCs, 5 region exits), procedural region builder, side-view
  tunnel builder, player (4-way + diagonals, jump-everywhere with
  obstacle clearing, attack/block, interact radius, camera),
  CameraTransition (fade–switch–fade), HUD (bars, clock, coins,
  log, inventory/shop/cheat/death panels), autoloads GameState +
  TimeManager, runtime-registered input map.
- [x] 2026-12-09 — Standardised tile blocks + full status menu + full
  cheat mode (a three-part design instruction). **Blocks:** tile = 32 px;
  every placeholder rect is a whole number of tiles (protagonist/NPC/
  thug 1×2, every building 2×2, tree 1×2, rock/deposit/chest 1×1, exit/
  road pad 2×2, roads 2 tiles wide); `PlaceholderFactory.make_tiles()`
  + `BLOCK_TILES` + tile-size labels ("house 2x2"); Millbrook re-laid
  on the grid, region exit 2×2 centred `(768, 1504)`, tunnel in whole
  tiles; player visual is a separate `Node2D` layer (`z_index = 10`)
  above terrain while collision stays `CircleShape2D r=12`, so a
  2.5-tile-tall sprite later needs no gameplay change. **Status menu
  (C):** pure-data `GameState.status_report()` with 11 sections
  (Vitals, Attributes, Body parts, Status effects, Bleeding, Medical
  conditions, SCP-686, Jobs, Reputation, Housing, Growth); lactation
  shown as a plain status line, no animation change (variant deferred).
  **Bleeding + poison drains (real systems, so the panel is truthful):**
  poison 48 HP/day, bleeding 10 HP/day per severity, both block regen
  and can kill; cures are healing/cure potion and the 25-coin clinic
  visit; unblocked thug hits bleed, blocked hits do not; poisonous
  food adds the poison status. **Cheat mode (F1):** every action is a
  `GameState.cheat_*` method with sub-panels (Items, Conditions,
  SCP-686, Events, Vitals, Teleport) — spawn any item (limits bypassed),
  coins, apply/remove any status/condition/bleeding, full SCP-686
  control incl. cheat-only full reset, growth/injury/thug/sleep/death/
  time triggers, instant heal, set attributes, teleport (via
  `teleport_requested` signal); every action logs `CHEAT: ...`.
  116 new checks (suite 226 → 342).

## In progress
- Playtesting in the editor (visual check of town/region/tunnel,
  interaction flow end-to-end).

## Next tasks
1. Editor playtest: walk Millbrook, work a shift, buy/sleep, exit to a
   region, harvest, fight a thug, save/load via F5/F9.
3. Data-drive item/job/NPC tables (SUGGESTED_ADDITIONS.md §12).
4. Sleep-event summary screen (§8 there).

## Test log
| Date | Command | Result |
|---|---|---|
| 2026-12-09 | `godot --version` | `4.7.2.stable.official.ed1daf0bf` ✓ |
| 2026-12-09 | SHA-512 of `Godot_v4.7.2-stable_linux.x86_64.zip` vs `SHA512-SUMS.txt` | OK ✓ |
| 2026-12-09 | `godot --headless --path . --import` | exit 0, no script errors ✓ |
| 2026-12-09 | `godot --headless --path . scenes/test_suite.tscn` | **123 passed, 0 failed**, exit 0 ✓ |
| 2026-12-09 | `godot --headless --path . --quit-after 5` (main scene) | exit 0, 0 errors ✓ |
| 2026-12-09 | SCP-686 mitigation applied in `PotionSystem` (heal scaled, cure blocked at 0.0); `GameState` passes `scp686` in ctx; 6 new checks | **129 passed, 0 failed**, exit 0 ✓ |
| 2026-12-09 | Death rewind (5 in-game min, no respawn) + closed-game rule; 23 new checks (rewind restores coins/health/position/region/clock, <5-min edge case, SCP-686 deterioration undone, no offline catch-up); main-scene smoke | **152 passed, 0 failed**, exit 0 ✓ |
| 2026-12-09 | Repeated-death prompt: 10 same-spot same-cause deaths → new-world prompt (ignore/continue resets streak, confirm → fresh world, new seed); 53 new checks (prompt at 10 not 9, cause/spot/region resets, 60 px same spot, 30-min survival gap, streak survives rewind + save/load, new-world fresh state + different seed); import + main-scene smoke | **205 passed, 0 failed**, exit 0 ✓ |
| 2026-12-09 | SCP-686 acquisition scope (chosen option): outdoors only, 5% + 2% per 10 tiles deep from region town exit, cap 25%; safe sleep exactly 0% (bug fixed — safe branch used to roll 5% too, now enforced in `SurvivalState.sleep()`); town/tunnel outdoors flat 5%; already-owned 0%; 21 new checks (exact chance values incl. 110-tile cap, Euclidean depth, seeded safe/0%/100% rolls, `sleep_now()` wiring); import + main-scene smoke | **226 passed, 0 failed**, exit 0 ✓ |
| 2026-12-09 | Standardised tile blocks (32 px, `make_tiles`, Millbrook re-laid, region exit `(768, 1504)`, visual/collision separation verified) + full status menu (C, 11 sections from `status_report()`) + bleeding/poison drains (48 / 10-per-sev HP/day, kill at low health, potion/clinic cures) + full cheat mode (F1 sub-panels, every `cheat_*` headless, `CHEAT:` logging); 116 new checks; import + main-scene smoke | **342 passed, 0 failed**, exit 0 ✓ |
