# Assumptions and Decisions

Every default below fills a gap the design doc leaves undecided. Each entry
names the doc section it fills. Changing any of these is a one-line constant
change in the cited script — none of them is baked into architecture.
Design-doc references are to `docs/design/game_mechanics_design_notes.md`.

## Currency
- **Currency name: `coin`** (doc §16: name undecided). Displayed as e.g. `120 coins`.
  Chosen neutral, no denomination. — `scripts/systems/economy.gd`
- **Starting money: 25 coins** (doc §16 undecided). Enough for ~1 night's cheap
  room + a little food, not enough to skip early work.
- **Starting attributes** (doc §2/§4 undecided): Strength 10, Speed 10,
  Agility 10, Reaction 10, Jump height 1.0 (× baseline), base carry capacity
  15 kg. All on a 0–100-ish scale except jump (multiplier). — `stats.gd`

## Time (§confirmed: 1 day = 20 real minutes; pause/speed cheat-only)
- **Month = 30 in-game days** (doc §8.4/§8.9: calendar length undecided).
  This is the SCP-686 monthly-allowance calendar: one consumption per
  30-day window does not increase deterioration. A "month" is counted from
  the first consumption in that window, not a fixed calendar month — simpler
  and stated explicitly here.
- **Day starts 06:00; night 20:00–06:00.** Dawn/dusk are cosmetic only.
- Time speed cheat: pause / 1× / 4×, F1 menu only. — `time_manager.gd`

## Survival (§9–§11)
- **Water model: two separate values** (doc §11 undecided which it is):
  `hydration` 0–100 (the meter thresholds refer to) and `carried_water_litres`
  (bottles). Drinking a bottle raises hydration; hydration drains over time.
- Hydration drain: 100 → 0 in ~2 in-game days without drinking (faster in hot
  regions, ×1.5). Hunger drain: 100 → 0 in ~3 in-game days. Health regen only
  when hunger > 30 and hydration > 30 and not poisoned/bleeding.
- **Choking** (doc §10): baseline 5% death chance is read as **conditional on
  a choking event** (the doc's own open question; the other reading — 5% per
  bite — would kill a player in minutes and contradicts "baseline"). Choke
  chance per bite of dry food below 80% hydration: `(80 - hydration) / 80 × 25%`
  (0% at 80, 25% at 0). If a choke occurs, death chance = 5% + (80 − hydration)/80 × 15%
  (5% at 80, 20% at 0). Wet food never chokes. A survived choke costs 10 health
  and blocks eating for a few seconds.
- **Sleep:** a night's sleep = 8 in-game hours (advances time; in this
  prototype sleep is an instant-ish transition with event rolls, not 8
  real minutes of waiting — see KNOWN_ISSUES). Forced sleep after 3 days
  awake, wherever the player stands. Recovery from sleep debt: 5 days of
  proper routine restores fully, i.e. 20% of the debt penalty per good night.
- **Sleep-event rolls (per sleep, doc §9.3/§8.7 scope ambiguity — see
  DEFERRED):** SCP-686 bottle — outdoors only, 5% base + 2% per 10 tiles
  deep from the region's town exit, cap 25%; safe sleep is exactly 0%
  (design ruling 2026-12-09, see SCP-686 below). Mysterious potion appears
  (sleep-obtained, higher bad chance) 10% per sleep in unsafe places, 2% in
  safe beds; thug attack while sleeping rough 15%; sneak theft 10% if no
  concealed compartment / valuables unprotected.
- **Death — REWIND, no respawn (design ruling 2026-12-09, doc §20 was
  undecided).** Health ≤ 0 → death screen with one action: "Rewind
  5 minutes — return to just before death". No coin loss, no town
  teleport, no inventory/property loss. Implementation: `GameState`
  keeps a rolling snapshot history of the full saveable state (the
  same dict `save_game()` writes, deep-copied), one snapshot per
  in-game minute, keeping the last 10 in-game minutes. On death the
  newest snapshot at least 5 in-game minutes before death is restored
  (coins, inventory, health/hunger/hydration, position, region, time,
  jobs, growth, SCP-686 state, world/deposits, housing all revert);
  history then restarts at the rewound moment. If fewer than 5
  in-game minutes have elapsed since session start / last load, the
  earliest available snapshot (start-of-session state) is restored.
  Because the snapshot predates it, SCP-686 deterioration (even
  "permanent" deterioration) that occurred inside those 5 minutes is
  also undone. Snapshot granularity: the rewind point is the newest
  minute-boundary snapshot ≥ 5 min before death, so the actual rewind
  is 5–6 in-game minutes, not exactly 5:00 (see KNOWN_ISSUES).
  Scale note: 1 in-game day = 20 real minutes, so 5 in-game minutes
  ≈ 4.2 real seconds of play at 1× — dying costs only a few seconds
  of progress, by the arithmetic of the locked time scale, not by a
  separate choice.
  - **INTERPRETATION FLAG — RESOLVED 2026-12-09:** confirmed
    the rewind reading ("Death resets to 5 minute point earlier"), NOT
    a new-game wipe. No save is deleted on death. A new world is only
    ever started from the repeated-death prompt below, after a
    confirmation.
  - **Repeated-death prompt (design ruling 2026-12-09):** if the
    player dies 10 times in a row, same spot + same cause, in a short
    period, the game prompts "Create a new world?" after the rewind —
    prompt only, the player can ignore it and continue. Definitions
    (all four were left unspecified; these are the defaults, each
    changeable in one word):
    - Same reason = `SurvivalState.death_cause` exact string match
      ("combat", "choking", "starvation", "dehydration", "poison", …).
    - Same spot = same region AND death position within 128 px of the
      previous death position (128 px = 4 tiles at `WorldGen.TILE`
      = 32; a region is 48 tiles / 1536 px wide, so this is a tight
      local area, not the whole region).
    - In a row / short period = a consecutive-death streak. It
      increments only when spot AND cause match the previous death,
      and resets to 0 on: (a) any death with a different spot or
      cause; (b) surviving 30 in-game minutes after a death; (c)
      the prompt being shown/dismissed (a fresh streak of 10 is
      needed to prompt again); (d) starting a new world.
    - Clock subtlety: the streak is NOT measured by in-game clock
      distance between deaths — each rewind moves the clock back ~5
      minutes, which would under-count survival. Instead
      `GameState` accumulates survived in-game seconds since the
      last death in `_streak_alive_game_seconds` (1 real second =
      72 in-game seconds at the locked scale), reset to 0 on every
      death; at 1800 s (30 in-game min) the streak breaks.
    - The streak is meta-progress, not world state: it survives the
      rewind (computed from the death's spot/cause BEFORE the
      snapshot is restored, then re-applied over the snapshot's
      older streak values) and is persisted in the save payload
      (`death_streak` key), so a reload does not silently reset a
      9-death streak.
    - **Conflict in the brief, resolved here:** the task listed
      "reset on loading a save" as a reset trigger AND "prefer
      persisting it in the save so a reload does not silently reset
      a 9-death streak". Both cannot hold. Persistence wins: load
      restores the saved streak (verified by test). If the design wants
      load to reset the streak instead, delete the restore in
      `_apply_save_data()` — one line.
  - **Creating a new world:** reuses the session-start path
    (`GameState.start_new_world()` re-instantiates every system with
    defaults, fresh random seed guaranteed different from the
    abandoned world's, clock day 1 06:00, Millbrook start, starting
    kit, snapshots and streak reset; `main.gd` rebuilds the town on
    `new_world_started`). The "Create new world" button first asks
    for one confirmation ("This abandons the current world. Start a
    new world? Yes / Cancel") — a single tap never destroys the old
    world. Old save slot: NOT overwritten by starting a new world;
    the old world is only lost when the player next saves in the new
    world, so a mistaken "new world" can still be recovered by
    loading the old slot before then.
  — `game_state.gd`, `hud.gd`, `main.gd`,
  `survival.gd` (`revive_at_town()` removed; no respawn path remains)
- **Closed game = nothing runs (design ruling 2026-12-09).** No
  offline progress of any kind: no elapsed-real-time regen, hunger,
  time advance, or job progress computed from wall-clock time between
  sessions. Verified: no wall-clock timestamp is stored in saves and
  no `Time.get_unix` / `OS.get_unix` call exists in the codebase;
  `load_game()` restores stored values exactly. Resource regen stays
  +5 units per in-game day, only while playing, only on unbuilt land.
  — `save_system.gd`, `game_state.gd` (`_apply_save_data`)

## Inventory (§12)
- **Weight limit:** base 15 kg (see stats). Waist bag: 6 item slots, ≤ 3 kg
  of small items; leg weapon attachments: 2 melee weapons. Larger bags are
  purchasable items that add slots/weight allowance.
- **Speed vs weight:** effective speed × (1 − carried/max × 0.5), min ×0.5.
  Over the limit: cannot pick up more; movement ×0.5 and jump disabled.
- **SCP-686 slot:** permanently occupies 1 waist-bag slot once acquired;
  cannot be dropped/discarded/sold/stored. — `inventory.gd`, `scp686.gd`
- **Concealed valuables compartment** (§12): separate accessory slot, holds
  either ≤ 50 coins or 1–2 small jewelry items; contents immune to theft.
  Not purchasable at start (shop item, 150 coins).

## Jobs (§15, confirmed per-job XP)
- Jobs implemented as work interactions at job sites (bakery, blacksmith,
  farm, adventuring/thug-fighting). A work shift = one interaction, ~30
  in-game minutes, pays base rate × (1 + 0.1 × job level) × efficiency.
- Base pay per shift: bakery 8, blacksmith 10, farming 7, adventuring 25
  (risky). Job XP: 10/shift; level up every 100 XP (level = XP/100 + 1).
  Promotion ranks at levels 3/6/10 (apprentice → worker → senior → master),
  each +10% pay and unlocks a new task name (flavour only in prototype).
- Job XP improves pay/efficiency/unlocks/reputation only — never physical
  attributes (confirmed decision). Global reputation = sum of job levels;
  prices × (1 − 0.02 × reputation, floor −20%); NPCs refuse trade below
  reputation −10 (reputation can go negative via public-sleeping concern,
  arousal-in-town, etc.).

## Growth (§5, confirmed)
- **Eligible regions** (doc undecided): whole body + 4 regions
  (`chest`, `hips`, `height`, `tail`). Each natural growth event: every
  eligible, non-unwanted region +1 level. 12 levels total; natural growth
  stops at 10; levels 11–12 carry penalties (speed/agility −10% per level
  above 10, social standing −1 per level) and are reachable only via
  potions (doc undecided how — potion route implemented, see below).
- **Healthy-routine qualification** (doc undecided thresholds): a 100-day
  window qualifies if the player's average hunger ≥ 50, hydration ≥ 50,
  and sleep debt ≤ 1 day on at least 80 of the 100 days. Tracked as a
  rolling daily "healthy day" flag.
- **Growth potions:** timer-advance −20 days; immediate = one growth event
  now; region-specific = +1 level to one named region (may exceed 10, to 12).
- Unwanted-growth regions are excluded from natural growth (confirmed).

## Potions (§7)
- Potion shop sells all types except SCP-686 (confirmed). Prices: healing 15,
  growth (timer) 40, growth (immediate) 120, region-specific 80, strength 30,
  speed 30, cure (specific) 60, mysterious 10.
- **Mysterious potion:** normal: 60% beneficial / 40% negative.
  Sleep-obtained: 30% beneficial / 70% negative (doc: "higher chance of
  negative" — exact split undecided, this is the chosen split).
- Buff durations: strength/speed boosts 1 in-game day. Cures work only on
  the matching alteration and only before its deadline.

## Status effects (§19)
- Arousal (abstract only): speed −10%, encounter +40% in forest/field,
  social standing −1 while active in town, distraction/deception usable
  only vs hostile actors (thugs/enemies), never ordinary NPCs.
- Weakness: strength −30%; slowness: speed −30%; fatigue: all attributes
  −15%; dizziness: reaction −40%, chance to stumble (movement input
  scrambled 10% of the time — prototype: brief speed dip); blackout vision:
  vision radius reduced (HUD darkening overlay); poison: −2 HP per
  in-game hour, fatal at low health. **Poison drain is wired (2026-12-09):
  an active "poison" status drains 48 HP per in-game day (2 HP/hour)
  in `SurvivalState.tick()`, blocks health regen, and can kill at low
  health (death cause "poison").** It is cleared by a cure potion or a
  25-coin clinic visit; poisonous food (wild mushroom) applies it.
- **Bleeding (2026-12-09, added so the status panel is truthful).**
  Severity 1–3, drains 10 HP per in-game day per severity
  (`BLEED_HP_PER_DAY_PER_SEVERITY = 10.0`, `SurvivalState`), blocks regen,
  can kill at low health (death cause "bleeding"). Caused by unblocked
  combat/thug hits (first hit starts sev 1, further hits raise it; blocked
  hits never bleed), severe injuries (sev 2 injury → bleed 1, sev 3 →
  bleed 2), and thug attacks during sleep. Stopped by a healing potion
  (also a cure potion) or a 25-coin clinic visit. `start_bleeding()` never
  lowers an existing bleed; `stop_bleeding()` clears it.

## SCP-686 (§8) — implemented exactly as documented
- **Acquisition scope (design ruling 2026-12-09, chosen option).** The
  bottle only appears when sleeping outside. Safe sleep — hotel room,
  rented room, owned house (`HousingSystem.has_safe_sleep()`) — is
  exactly 0%, regardless of region or depth; the 0% is enforced inside
  `SurvivalState.sleep()` itself, not only in the caller, so a future
  caller passing a non-zero chance cannot reintroduce the old bug (safe
  sleep used to roll 5% too). Outdoors: `min(25%, 5% + 2% × floor(depth
  / 10 tiles))`, where "deep" is the Euclidean distance in tiles from
  the region's town exit (south-edge centre, `(768, 1504)` in a 1536 px
  region — the 2x2 exit pad's centre; pad top-left `(736, 1472)`)
  to the sleep position — `GameState.scp686_chance_for()`.
  Worked examples: at the exit 5%; 9 tiles 5%; 10 tiles 7%; 20 tiles 9%;
  50 tiles 15%; 100 tiles 25%; 110 tiles 25% (capped, not 27%).
  Town outdoors and tunnel: flat 5% — Millbrook is home and the tunnel
  has no town-exit point, so there is no wild depth to measure there.
  Already-owned: 0% — the bottle is unique and never re-triggers
  (`Inventory.acquire_scp686()` is also idempotent, and `SCP686.acquire()`
  just sets a flag, so a roll could not duplicate it anyway).
- Monthly allowance window = 30 days from first consumption in the window.
- Symptom onset: symptoms appear gradually over 2–3 in-game days after
  first consumption (staged: day 1 mild, day 2–3 full initial set).
- Deterioration: each consumption beyond the monthly allowance +1 level
  (0–5). Higher level = shorter symptom-recurrence interval, more severe
  symptoms, potion mitigation × (1 − 0.2 × level), level 5 = no mitigation.
- Worst stage (level 5): movement ×0.25, cannot work jobs or adventure
  effectively, may lose employment; survival on SCP-686 alone possible,
  attributes stay at bare minimum.
- Emergency drink: infinite, +15 hydration / +5 hunger per drink, no
  attribute gain. Bare-minimum nutrients only.
- Mitigation application (2026-12-09): heal amounts (healing potion and
  mysterious-potion heal) are scaled by the mitigation factor once the
  condition was consumed; cure is all-or-nothing, so it is blocked only
  at mitigation 0.0 (worst stage). Strength/speed/growth potions are NOT
  scaled — doc §8.9 leaves which potions mitigate which symptoms open,
  so that mapping is deferred for a design decision rather than invented.

## World (§confirmed)
- **Starting town: handcrafted** — `Millbrook` (name chosen; doc gives no
  name): bakery, blacksmith, farm, potion shop, general shop, hotel
  (rent 5 coins/night), clinic, player-rentable room. Small: ~60×40 tiles.
- **Other regions: procedurally generated, seeded RNG** (`world_gen.gd`),
  seed stored per world; generated layout saved permanently per world
  (JSON in save file) and never regenerated on revisit.
- **Regions:** forest, open field, hot region, cold region, mine/tunnel
  (side-view). Connected by roads + tunnel transitions (fade).
- **Resource deposits:** each deposit has 200 "units"; continuous
  nonstop harvesting depletes in ~200 in-game days (i.e. ~1 unit/day of
  continuous work — implemented as harvest actions consuming units).
  Regeneration: +1 unit per 6 real-time hours? NO — doc says "fixed
  real-time intervals" but amount undecided: chosen +5 units per in-game
  day, only on land with no building. On built land: no regen; demolish
  resumes regen. (Real-time vs in-game-time regen is flagged in DEFERRED —
  the doc says real-time, the prototype ticks regen on in-game days for
  testability; see KNOWN_ISSUES. Closed game: nothing runs at all — no
  offline regen — design ruling 2026-12-09, see Death/Closed-game above.)
- **Land ownership:** any suitable (non-town-core, non-road) land parcel
  can be bought (price by size, 50 coins base + 10/tile); construction
  costs materials + coins; demolish refunds 25% and resumes regen.

## Combat (§18)
- Real-time melee (doc undecided style — chosen real-time, simplest fit
  for top-down). Attack: 0.4 s swing, 10 dmg, range 48 px. Block: hold,
  −70% incoming damage, cannot move while blocking. Enemy (thug): 30 HP,
  6 dmg, simple chase AI. An unblocked thug hit also starts bleeding
  (sev 1, further hits raise it); blocked hits never bleed. Hurt/death/
  injury: injuries have severity 1–3; severity ≥ 2 needs clinic
  treatment (potions/food cannot heal it).

## Medical (§6)
- Severity scale 1–3 (assumption; doc undecided). 1 = potions/food OK.
  2 = clinic visit (25 coins) or specific cure. 3 = clinic procedure
  (80 coins, 1 in-game day). SCP-686 condition is never curable medically.
- **Clinic treatment order (2026-12-09, `GameState.treat_at_clinic()`):**
  worst medical condition first, then bleeding, then poison — each for
  the 25-coin clinic visit price. A healing potion also stops bleeding;
  a cure potion clears poison and stops bleeding.

## Technical decisions
- Godot **4.7.2 stable** (latest 4.x stable verified 2026-12-09 via
  github.com/godotengine/godot/releases, SHA-512 verified).
- GDScript only; systems are plain `RefCounted` classes under
  `scripts/systems/` with no `Node` dependency, so they are unit-testable
  headless; scenes present them.
- Input actions registered at runtime in `GameState._ready()` via
  `InputMap` (avoids fragile serialized `InputEventKey` objects in
  `project.godot`).
- Placeholder visuals: `ColorRect`/`Polygon2D` with semantic node names
  and a `PlaceholderFactory` (`scripts/ui/placeholders.gd`) mapping
  identity → colour/shape, so real art drops in by replacing the factory.
- **Standardised tile blocks (design ruling 2026-12-09).** Tile = 32 px
  (`PlaceholderFactory.TILE`, `WorldGen.TILE`). Every placeholder rect
  occupies whole tiles — sizes and top-left corners are multiples of 32.
  `PlaceholderFactory.make_tiles(identity, w_tiles, h_tiles)` builds them;
  the identity label shows the tile size, e.g. "house 2x2".

  | Identity | Tiles | px |
  |---|---|---|
  | protagonist, NPC, thug | 1×2 | 32×64 |
  | house, bakery, smithy, farm, potion_shop, shop, hotel, clinic | 2×2 | 64×64 |
  | tree | 1×2 | 32×64 |
  | rock, deposit, chest | 1×1 | 32×32 |
  | exit / road pad | 2×2 | 64×64 |
  | road | 2 tiles wide | 64 px |

  Millbrook is re-laid on the grid (buildings on tile boundaries, no
  overlaps, exits reachable, roads 2 tiles wide); region obstacles and
  deposits sit on tile centres, the region exit is a 2×2 pad centred
  `(768, 1504)` at the south edge; the tunnel keeps tile blocks in side
  view (floor 50×10 tiles, ceiling 1 tile tall, stairs/exits 2×2,
  coal deposit 1×1). Spawns are tile-aligned: town `(960, 640)`,
  region `(768, 1408)`, tunnel `(128, 256)`.
- **Visual vs collision separation (visual/collision layer decision).**
  The protagonist visual is a separate `Node2D` layer above the terrain
  (`PlaceholderFactory.make_protagonist()`, `root.z_index = 10`, visual
  box 32×64 with feet origin) while collision stays the `CircleShape2D
  r=12` in `scenes/player.tscn`. Visual size is independent of the
  collision circle and of the tile grid, so a future 2.5-tile-tall
  (32×80) sprite needs no gameplay change — only the factory visual.
  Obstacle collision circles are sized from their tile footprint.
  Verified by test: visual bounds 32×64, collision radius 12.
- **Full status menu (C, design ruling 2026-12-09).** Pure data function
  `GameState.status_report()` → `{"sections": {...}, "lines": [...]}`;
  the HUD only renders the lines. Sections: Vitals, Attributes, Body
  parts, Status effects, Bleeding, Medical conditions, SCP-686, Jobs,
  Reputation, Housing, Growth. Lactation appears as a plain status line
  ("Lactation — active (SCP-686 symptom)") — **no animation difference
  is implemented; the lactation animation variant is deferred** (see
  DEFERRED_FEATURES.md).
- **Full cheat mode (F1, design ruling 2026-12-09).** Every cheat action
  is a `GameState.cheat_*` method (headless-testable); the F1 panel only
  calls them, organised in sub-panels: Items, Conditions, SCP-686,
  Events, Vitals, Teleport, plus the original time pause/speed and
  save/load. Covers: spawn any item in `ItemDatabase` (qty 1, **bypassing
  weight/slot limits — cheat-only bypass**), give/set coins, apply/remove
  any of the 7 status effects, apply/remove any medical condition and
  bleeding on/off, full SCP-686 control (acquire, consume, set
  deterioration 0–5, add/remove symptoms incl. lactation, **FULL reset —
  cheat-only, normal gameplay can never undo SCP-686; the cheat
  deliberately breaks that rule for testing**), trigger growth/injury/
  thug/sleep/death (to test rewind)/advance day/set time, instant heal,
  set attributes, teleport to town/any region/tunnel (via the
  `teleport_requested` signal, main rebuilds the destination). Every
  cheat action logs `"CHEAT: ..."` to the HUD log. Cheats are never
  required for normal play and do not change the save format — a save
  after cheating is just a save of the cheated state.
- Saves: JSON files `user://saves/slot_1.json` … `slot_3.json`, plus
  `user://saves/worlds/<seed>.json` for generated-region persistence.
