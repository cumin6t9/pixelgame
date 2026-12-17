
# Potion, Growth, and Animation Proposals

Status: proposals only. Nothing in this document is locked unless explicitly marked as a firm rule. The main design notes and `docs/dev/ASSUMPTIONS_AND_DECISIONS.md` remain the source of truth for implemented mechanics.

## Firm rule

- A mysterious potion can cause physical alterations. Almost everything may change, but ears are exceptional: they stay unchanged below level 7, may change after level 7, and then do not change again.

The alteration list, level cap, and per-level changes are not decided.

## Proposed modular sprite system

Use layered paper-doll sprites with the same feet anchor and timing. Proposed layer order:

1. Tail back
2. Hair back
3. Legs
4. Torso/hips
5. Arms
6. Head
7. Hair front
8. Outfit top
9. Outfit bottom

A potion state could be represented as discrete part tiers, for example bust, hips, and tail levels. Only affected layers swap; unchanged layers are reused. Ears are a separate layer with two variants total.

Clothing should be an overlay, not baked into the body. Each outfit needs variants for the body tiers it covers; pixel art cannot simply be stretched in-engine without breaking the grid.

Manual production model:

- Draw each distinct part shape once per direction.
- Derive animation frames by applying the same part delta to base frames.
- Flip left/right where the design allows it.
- Use palette swaps for colour-only changes.
- Hand-clean every derived result.

## Proposed growth tiers

Discrete tiers are preferred over continuous growth. Example only:

- Tier A: levels 0-2
- Tier B: levels 3-4
- Tier C: levels 5-6
- Tier D: level 7+, including the ear change

Inside a tier, use scale or palette cues. Distinct art is produced only at tier boundaries. A full redraw for every combination explodes combinatorially, so the tier plus modular-layer plan is the only tractable version.

## Proposed animation expansion

Base set discussed: Idle, Walk, Run, Jump, Hurt, Sit, and Sleep.

Additional proposals:

- Crawling: separate low all-fours cycle, different anchor, tail drag. Expensive and does not reuse Walk legs.
- Limping: Walk variant with asymmetry and lean.
- Pained walk: hunched torso, arms pulled in, crying head layer, Walk legs reused.
- Attacking: type not decided (punch, kick, claw, or tail swipe).
- Blocking/defense: stance plus hit reaction.

Frame counts are not locked. Earlier estimates were planning aids only and must be revisited after canvas, directional coverage, and Idle approval.

## Open questions

- Total potion/growth levels and cap.
- Exact alteration at each level or tier.
- Whether outfits follow every body tier.
- Attack type and animation set.
- Canvas, directional coverage, frame counts, and timing.
