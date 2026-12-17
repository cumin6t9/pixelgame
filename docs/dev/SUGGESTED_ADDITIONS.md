# Suggested Additions

Proposals only. None of these is an established mechanic and none has been
implemented as a major new system on the basis of this list. Each entry
explains why it could improve the game. Design review decides; implementation
would go through the normal design-review-then-build path.

## Gameplay completeness
1. **A minimal quest/introduction arc** — the doc locks an open-ended
   sandbox with no mandatory activity (§1), but a first-hour guided arc
   ("earn your first room, buy your first bag") would teach survival/jobs
   without making anything mandatory afterwards. Risk: conflicts with the
   "no single activity mandatory" lock if it gates progress — keep it
   optional and skippable.
2. **Cooking / food preparation** — doc §10 says food is healthy unless
   poisonous, but gives no cooking. Turning raw farm produce into wet food
   (which cannot choke, §10) would make the choking/hydration loop
   meaningfully playable instead of a pure tax.
3. **Water sources** — wells, rivers, rain collection. Hydration is a core
   survival meter (§11) but the doc never says where water comes from.
   Without sources, the loop is "buy bottles forever".
4. **A low-movement, no-NPC job** — doc §8.6 says one could theoretically
   exist at the worst SCP-686 stage but none is identified. E.g. sorting /
   mending work done alone at home. Without it, worst-stage SCP-686 is a
   soft-lock on income, which the doc itself flags as "continuing may no
   longer be worthwhile".

## Quality of life
5. **In-game help / codex** — every threshold (80/60/20 water, 3-day
   forced sleep, 5-day recovery, 100-day growth) is invisible in play.
   A codex that records discovered rules would prevent unfair deaths.
6. **Autosave on sleep + on region transition** — the doc leaves saving
   undecided (§20); autosaving at natural breakpoints is the least
   surprising default and protects against the 20-minute day length.
7. **Weight/speed readout on the HUD** — carrying weight reduces speed
   (§12) but the player cannot see the cost until they feel it. A small
   encumbrance bar makes the tradeoff legible.
8. **Sleep-event summary screen** — "while you slept…" listing theft,
   potion/bottle appearances, and NPC concern, instead of silent inventory
   changes. The 5% SCP-686 appearance in particular should never be silent.

## Supporting systems
9. **Weather system** — cold/hot regions exist (§21) but weather is
   undecided. Even simple rain/heat waves would give the hydration and
   cold-sleeping rules something to interact with.
10. **Region map / fast travel between discovered towns** — several large
    regions connected by roads/tunnels (§confirmed). Without a map, the
    world is unnavigable at prototype scale.
11. **Reputation recovery path** — poor reputation raises prices and can
    block trade (§14), but recovery is undecided. Some visible way back
    (donations, good deeds, time) prevents a reputation death spiral.

## Technical / architectural
12. **Data-driven item/job/NPC tables (JSON or Resources)** — currently
    hard-coded in GDScript for prototype speed. Moving definitions to
    Resources would let balance tuning happen without code edits.
13. **Deterministic RNG stream per system** — world gen, sleep events,
    and combat currently share the global RNG. Separate streams would make
    tests reproducible and stop a sleep roll from shifting world gen.
14. **Headless CI check (`godot --headless --check-only` + test scene)**
    on every commit — cheap now while the project is small; prevents
    script rot as systems multiply.
15. **Save-version migration** — saves are JSON with a `version` field.
    Add a migration step before the save format changes again, or old
    saves will silently break.
