# Deferred Features

Features that are vague, incomplete, or postponed. Each entry says why it
was deferred and what information is needed. Nothing here is silently
dropped — deferred means "not implemented yet, on purpose".

## 1. SCP-686 acquisition scope — RESOLVED 2026-12-09 (design ruling)
- **What:** The 5% chance for a bottle appearing during a sleeping-related
  event (doc §8.7). The doc left the scope (per sleep / per night / per
  sleeping event) unspecified.
- **Ruling implemented:** outdoors only — safe sleep (hotel / rented room /
  owned house) is exactly 0%; outdoors is 5% base + 2% per 10 tiles deep
  from the region's town exit, capped at 25% total. Town outdoors and
  tunnel are flat 5% (no wild depth to measure). Already-owned is 0%.
  See ASSUMPTIONS_AND_DECISIONS.md (SCP-686) for the formula, worked
  examples, and the two flat-5% assumptions. The per-sleep reading stands:
  each sleep rolls once; no per-night de-duplication was specified.
- **Status:** Implemented and tested (21 new checks, suite 226/226).

## 2. Choking death-chance reading — RESOLVED 2026-12-09 (defaults confirmed)
- **What:** Doc §10: "a previously specified 5% death chance applies as a
  baseline choking-related death chance". Undecided whether 5% is conditional
  on a choking event or per bite / another calculation.
- **Implemented:** conditional on a choke event (see ASSUMPTIONS). The other
  reading would make eating lethal within minutes and contradicts the
  doc's own framing.
- **Confirmed 2026-12-09:** the design review covered the open balance defaults and
  said the rest of the defaults are fine; this reading stands as implemented.

## 3. Water model — RESOLVED 2026-12-09 (defaults confirmed)
- Doc §11 leaves open whether "water level" is hydration, bottle contents,
  or a separate meter. Implemented as two values (hydration meter +
  carried litres).
- **Confirmed 2026-12-09:** the design review covered the open balance defaults and
  said the rest of the defaults are fine; this model stands as implemented.

## 4. Resource regeneration clock — real-time vs in-game time (partly resolved 2026-12-09)
- Doc (confirmed 2026-12-09) says resources "regenerate on fixed real-time
  intervals", but the amount/interval is undecided and real-time regen
  cannot be meaningfully tested headless. Prototype regenerates on
  in-game days (+5 units/day, no building).
- **Resolved 2026-12-09 (design ruling): when the game is closed, nothing runs**
  — no offline regen or offline progress of any kind. Verified: saves
  carry no wall-clock timestamp and load applies no catch-up (test:
  "offline: load does not regenerate deposits for a closed period").
- **Still open:** the real interval/amount *while playing* (real-time
  intervals vs the prototype's +5/in-game-day), and whether regen runs
  during sleep/fast-forward as well as normal play.

## 5. Death consequences / permadeath — RESOLVED 2026-12-09 by design ruling
- Doc §20 was undecided (respawn vs restart, losses, checkpoints,
  permadeath). **Ruling: no respawn — death rewinds in-game time
  5 minutes.** Implemented: rolling snapshots, rewind to the newest
  snapshot ≥ 5 in-game minutes before death, no coin loss, no town
  teleport; earliest snapshot if < 5 minutes elapsed. See
  ASSUMPTIONS_AND_DECISIONS.md (Death) for the mechanism and the
  interpretation flag.
- **INTERPRETATION FLAG — RESOLVED 2026-12-09:** confirmed
  the rewind reading ("Death resets to 5 minute point earlier"), NOT
  a new-game wipe. No save is deleted on death.
- **Repeated-death prompt — implemented 2026-12-09 (design ruling):** 10
  deaths in a row, same spot (same region, within 128 px) + same cause
  (exact `death_cause`), with no 30-in-game-minute survival gap,
  prompts "Create a new world?" after the rewind. The player can ignore
  it and continue (streak resets, fresh 10 needed to prompt again);
  "Create new world" asks for one confirmation, then starts a fresh
  world with a new seed via the session-start path. The streak survives
  rewinds and is persisted in saves. Definitions, the load-reset vs
  persist conflict (persistence wins), and old-save behaviour are in
  ASSUMPTIONS_AND_DECISIONS.md (Death).

## 6. Unwanted-growth treatment deadlines
- Doc §5: a specific cure is required before a deadline; after it the
  alteration is permanent. Deadlines per alteration type/severity are
  undecided. Implemented: each unwanted alteration gets a 10-day deadline
  (assumption) and one matching cure potion. Needs: per-type deadlines and
  whether permanent alterations are ever medically treatable.

## 7. Growth levels 11–12 — how reached, exact penalties
- Doc: natural growth stops at 10; levels 11–12 carry penalties; how they
  are reached is undecided. Implemented: reachable only via region-specific
  / immediate growth potions, with −10% speed/agility per level above 10.
  Needs: exact penalties and intended acquisition path.

## 8. Medical system detail
- Injury/sickness types, severity scale values, treatment costs/durations,
  which conditions are treatable, how the player learns a condition needs
  a professional. Prototype has a 1–3 severity scale and a clinic with two
  price tiers. Needs: the real condition list and treatment table.

## 9. Quests / story / endings
- Doc §23: no quest or story structure established. None implemented.
  Needs: whether the game has any story, quests, or endings at all.

## 10. NPC memory, relationships, factions
- Doc §14 undecided: global vs regional reputation (implemented global, per
  confirmed decision), NPC memory, friendship/rivalry, social groups,
  disguise, crime consequences. Prototype NPCs have schedules, a respect
  value, and trade refusal; no persistent per-NPC relationship memory.
  Needs: which of these systems are wanted.

## 11. Crafting / gathering / production detail
- Doc §22: mentioned/implied only (farming, baking, blacksmithing suggest
  production). No recipes, tools, stations, or quality levels specified.
  Prototype jobs are abstract work interactions; no crafting system.
  Needs: resource types, recipes, stations, production times.

## 12. Economy detail
- Doc §16 undecided: prices/balance, shop restocking, rent schedules,
  taxes, supply/demand, business passive income, economy simulation while
  away. Prototype has fixed shop prices with a reputation modifier and
  flat rent. Needs: the intended economy model.

## 13. Housing detail
- Doc §17 undecided: rent prices/schedules, non-payment consequences,
  property prices/purchase rules, furniture, security, NPC visits,
  multiple properties, loss of property. Prototype: hotel 5/night, room
  rent, land purchase by size, basic construction/demolish. Needs: the
  full housing rules.

## 14. Combat detail
- Doc §18 undecided: combat style (implemented real-time melee as an
  assumption), weapons/damage tables, enemy attributes/AI, blocking/
  dodging/hit detection, armor, loot, escape, respawning, ranged weapons.
  Prototype has one enemy type (thug) with chase AI. Needs: the intended
  combat design.

## 15. Multiplayer / platforms / accessibility / localization
- Doc §1/§25 undecided. Not implemented; single-player desktop prototype.
  Needs: target platforms and any accessibility requirements before work.

## 16. Final pixel art / animation
- Deliberately not done: placeholder visuals only. Real art is gated on
  Idle-frame approval in the character pipeline (Stage 1 spec
  locked; Idle v0.1/v0.2 unapproved). The `PlaceholderFactory` is the
  integration point. Needs: approved Idle frame, then Walk, then the rest
  of the ~120-frame set.
- **Lactation animation variant (design ruling 2026-12-09).** Lactation
  is a status only for now: it appears as a plain line in the status
  menu ("Lactation — active (SCP-686 symptom)") and causes NO animation
  difference in the prototype. A future animation variant (e.g. a
  different idle/walk pose when lactation is active) is a future
  asset/animation task, explicitly NOT implemented — it needs the real
  pixel-art set first, and a design decision on what the variant looks
  like.

## 17. Sleep duration / quality, campfires, temperature
- Doc §9 undecided: sleep duration, bed quality, voluntary waking, whether
  sleep restores health, safe locations, campfire fuel/duration,
  temperature thresholds, interruption rules. Prototype: sleep = 8 in-game
  hours, quality by location (bed > room > rough). Needs: the real rules.

## 18. SCP-686 open questions (doc §8.9)
- Avoidability before it enters inventory; exact triggering event;
  exact deterioration formula; fixed calendar month vs window; whether
  first consumption counts toward the monthly limit; recurrence intervals
  per stage; which potions mitigate which symptoms per stage; worst-case
  threshold definition; NPC/institution recognition; jobs possible at the
  worst stage. Implemented with documented assumptions; each needs a
  a design decision to finalize.
