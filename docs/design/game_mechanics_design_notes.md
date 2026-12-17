# Open-World Pixel-Art Game — Mechanics Design Notes

**Document status:** Living design reference  
**Last updated:** 2026-12-09  
**Purpose:** Preserve all game mechanics discussed so far. This document distinguishes user-established rules from proposals and unresolved details. It is not a claim that every system is finalized.

## How to read this document

- **Established:** Explicitly described by the user.
- **Locked:** Explicitly marked as locked, or clearly established as canonical.
- **Proposed:** A design or implementation suggestion that has not been accepted as a rule.
- **Undecided / incomplete:** Details still need to be specified.

Do not silently turn proposals into established mechanics.

---

# 1. Game concept and foundation

## Established

- The game is a **2D pixel-art open-world game**.
- The player controls an anthropomorphic fox character.
- The character can move freely in horizontal, vertical, and diagonal directions where the environment allows it.
- The game combines:
  - Exploration.
  - Survival management.
  - Jobs and professions.
  - Incremental progression.
  - Currency and economic progression.
  - Inventory and carrying capacity.
  - Character growth and condition systems.
  - Potions, food, and other consumables.
  - NPC interactions and social consequences.
  - Combat and adventuring.
  - Housing and property progression.
- The game takes inspiration from incremental games: repeatedly performing activities, earning rewards, and continuously improving capabilities and resources.
- Safe work is slower and less profitable than risky adventuring.
- The player can choose how to spend time and pursue progression.
- **Locked core loop:** The game is an open-ended sandbox combining exploration, work, survival management, and adventuring. No single activity is mandatory; players choose which activities to pursue.

## Undecided

- Exact cadence and pacing of the sandbox loop (how activities, time, and progression feed into one another).
- Main objective, story, quests, endings, or whether the game has no fixed ending.
- World size and map structure.
- Whether the world is one continuous map or divided into connected regions.
- Whether the game has multiplayer.
- Target platforms and accessibility requirements.

# 2. Protagonist

## Locked visual design

The canonical protagonist is an adult, female-presenting, stylized anthropomorphic blue fox.

- Height: **180 cm (5 ft 11 in)**.
- Blue fur.
- White markings on muzzle, chest/belly, feet/leg socks, and tail tip.
- Long, messy blue hair reaching approximately mid-back.
- Large, fluffy blue tail.
- Tail tip is white; in the back view, the white portion occupies approximately the lower 40–50%.
- Purple-magenta eyes.
- Small black nose.
- Pointed ears with blue outer fur, pink inner coloring, and a white tuft.
- Plantigrade feet.
- Three toes visible in the front view.
- Outfit: pink two-piece bikini, with a triangle top and side-tie bottoms with bows.
- No hoodie or shorts in the canonical outfit.
- Stylized/toon appearance, not photorealistic.

## Locked palette

- Main blue: `#6B86F7`
- Light blue: `#93A7FD`
- White: `#F9F3FD`
- Pale pink: `#EBC7EB`
- Bikini pink: `#D75EA8`
- Purple: `#7641AF`
- Dark purple: `#6039A3`

## Character sheet requirements previously requested

- Neutral A-pose.
- Flat orthographic front, side, and back views.
- Identical scale across views.
- Neutral face.
- Hair breakdown.
- Tail shape and markings must match the canonical design.

## Undecided

- Starting attributes and their values.
- Character level or experience system.
- Attribute caps and progression rates.
- Whether appearance parameters and gameplay attributes are stored separately.

# 3. World, camera, and movement

## Camera behavior — established

The camera perspective depends on the scene.

- Towns and outdoor areas generally use a top-down / bird's-eye view.
- Tunnels use a flat side-view.
- Camera changes use a simple fade transition:
  1. Fade the screen to black.
  2. Change the camera perspective.
  3. Fade the screen back in.
- The change is not intended to be a continuous camera rotation.
- Jumping is available everywhere.

## Movement — established

- Outdoor/top-down movement supports left, right, up, down, and diagonal movement.
- In a straight tunnel, movement is left/right.
- Up/down movement in tunnels is available where stairs are present.
- Jumping can cross rocks and obstacles.
- Jumping is available in all environments.

## Undecided

- Fade duration and whether movement is locked during a transition.
- Whether every perspective change requires a fade.
- Whether camera changes occur at doors, boundaries, or specific transition points.
- Collision and elevation rules.
- Acceleration, deceleration, and diagonal speed.
- Sprinting and stamina.
- Jump height, duration, and landing rules.
- Fall damage.
- Climbing, swimming, and other traversal.
- Whether outdoor regions can use perspectives other than top-down.
- Whether tunnels can have branches, rooms, or non-horizontal sections.

# 4. Character attributes and physical performance

## Established

Character performance can be affected by:
- Strength.
- Speed.
- Agility.
- Reaction time.
- Jump height and reach.
- Carrying capacity.
- Fatigue and sleep deprivation.
- Injuries and sickness.
- Curses and other status effects.
- Growth and unwanted alterations.
- Consumables such as strength and speed boosts.

Unwanted growth can increase mass and reduce speed, agility, reaction time, jump height, and jump reach.

Normal growth does not inherently cause physical-performance penalties.

Strength gains can compensate for some disadvantages and can increase carrying capacity.

## Undecided

- Complete attribute list.
- Starting values, maximum values, and formulas.
- Whether attributes have levels.
- How attributes improve.
- Whether attribute loss is temporary or permanent in each condition.
- How competing bonuses and penalties combine.

# 5. Growth and unwanted alterations

## Established

Growth can be applied to:
- The whole body.
- A selected body region.

Growth can be:
- Temporary.
- Permanent.

Normal growth does not inherently cause physical-performance demerits.

Unwanted growth or alteration is a separate negative condition:
- It can increase mass.
- It can reduce speed, agility, reaction time, jump height, and jump reach.
- It can create social consequences when visibly noticeable.
- A specific cure is required to reverse it before its treatment deadline.
- If the required cure is not obtained within the specified time, the unwanted alteration becomes permanent.
- Permanent unwanted alterations cannot be reversed through ordinary cures.
- Their appearance may be concealed or visually suppressed, but physical penalties remain.
- Increased strength, speed, or other attributes may compensate for some penalties.

## Undecided

- Exact treatment deadline for each alteration.
- Whether deadlines vary by alteration type or severity.
- Exact growth levels and thresholds.
- Exact penalties at each level.
- Whether permanent unwanted alterations can ever be treated medically.
- How alteration levels affect sprite variants and clothing.

# 6. Health, injuries, sickness, and medical care

## Established

Food and healing potions cannot heal every condition.

- Some injuries and sicknesses require professional medical attention.
- Conditions can be rated by severity.
- Severe conditions require medical attention.
- Some conditions may require medical procedures rather than ordinary consumables.
- Poison can be fatal, particularly when the character already has low health.
- Excessive blood loss can cause death.
- Injuries and sickness can interact with other negative conditions.

## Undecided

- Health maximum and regeneration.
- Injury types and severity scale.
- Sickness types and severity scale.
- Bleeding rules and recovery.
- Medical facilities, doctors, and treatment availability.
- Treatment costs and duration.
- Whether medical procedures restore lost attributes.
- Whether every severe condition is treatable.
- How the player learns that a condition needs professional treatment.

# 7. Potions and consumables

## Established categories

- Healing potions.
- Growth potions.
- Curse / negative-effect potions.
- Mysterious potions.
- Temporary strength boosts.
- Speed boosts.
- Specific cures for particular unwanted alterations or conditions.
- Water and food.

## Mysterious potion

- The player does not know the potion's type before using it.
- A random chance determines which effect occurs.
- A mysterious potion obtained through sleeping-related events has a higher chance of producing a negative effect than one obtained normally.

## Curse examples

- Weakness.
- Slowness.
- Fatigue.
- Dizziness.
- Blackout vision.
- SCP-686.
- Arousal as an abstract gameplay status effect.
- Poison.

## Undecided

- Potion duration and strength.
- Exact probability tables.
- Whether effects stack.
- Whether multiple potions can be active simultaneously.
- Potion identification and crafting.
- Acquisition methods and prices.
- Whether potions have side effects.
- Whether the player can resist or prevent effects.

# 8. SCP-686 — special irreversible condition and drink

SCP-686 has several distinct mechanics. **Carrying it and consuming it are separate states.**

## 8.1 Carrying SCP-686 — established

- The bottle has a Curse of Binding.
- Once it enters the player's inventory, it can never be discarded.
- It cannot be removed from the inventory.
- It permanently occupies one inventory slot.
- Carrying it alone has no other effect.
- **The condition does not begin merely from carrying the bottle.**
- The condition is triggered only after consumption.

## 8.2 Emergency drink — established

- SCP-686 is a never-ending drink.
- It can be consumed infinitely.
- It can be used as an emergency drink when ordinary water is unavailable and the character is close to dehydration.
- It has the bare minimum nutrients needed to sustain survival.
- The character can technically survive on SCP-686 alone.
- However, SCP-686 alone cannot support normal attribute improvement.
- Strength, agility, and other attributes remain at their bare minimum if the character consumes nothing else.
- Improving those attributes requires consuming other food.

## 8.3 Initial condition and symptom onset — established

- Consuming SCP-686 triggers the underlying condition.
- Symptoms appear gradually.
- It takes approximately **2–3 in-game days** for all initial symptoms to appear.
- Once a symptom has fully appeared, it never goes away.
- The underlying condition cannot be reversed through medical procedures.
- Specific potions can initially mitigate some effects, but they do not remove the underlying condition.

## 8.4 Consumption frequency and deterioration — established

- Consuming SCP-686 **once per month** does not increase the deterioration level.
- Consuming it more frequently causes symptoms to progressively worsen.
- Deterioration is permanent.
- Deterioration does not stop or reverse after the player stops consuming SCP-686.
- As deterioration advances:
  - The interval between recurring symptoms becomes shorter.
  - Symptoms become more severe.
  - Potions become progressively less effective.
  - Eventually, no potion can mitigate the symptoms.

The exact interpretation of the monthly allowance, calendar length, and how deterioration is calculated between consumption events still needs implementation rules.

## 8.5 Critical / worst-case condition — established

At the worst possible stage:
- The condition becomes extremely severe.
- Physical alterations reach their highest levels, including unwanted ones.
- Movement becomes extremely limited.
- The character is too weak and physically restricted to adventure effectively.
- The character may be unable to perform ordinary work.
- The character may effectively become jobless.
- The remaining practical activity may be consuming SCP-686 to sustain survival.
- Continuing in that world may no longer be worthwhile to the player.

The player can technically continue surviving, but this is an extreme long-term consequence.

## 8.6 Employment consequences — established

- Persistent symptoms interfere with professions.
- This affects professions involving NPC interaction, which includes almost all jobs currently considered.
- The player can lose employment because of the condition.
- Adventuring becomes impractical or impossible at the worst stage because the character is extremely weak and cannot move properly.
- A theoretical exception could be work that requires little movement and no NPC interaction.
- No specific job of that kind has been identified yet.

## 8.7 Acquisition — established, with one probability detail to clarify

- A bottle can very rarely appear in the player's inventory during a sleeping-related event.
- A **5% chance** was specified for this event.
- The bottle carries the Curse of Binding once it enters the inventory.

**Clarification still needed:** The 5% chance's exact scope (per sleep, per night, or per sleeping event) has not been specified.

## 8.8 Earlier-described effects

The condition has been described as involving:
- Persistent lactation.
- Periodic unwanted growth.
- Random occurrence of the arousal status effect.

These are fictional condition effects and should be handled clinically as game mechanics, not as explicit content.

## 8.9 SCP-686 design questions still open

- Can the bottle be avoided before it enters the inventory?
- What exact event causes it to appear?
- What is the exact deterioration formula?
- Does the monthly rule use a fixed in-game calendar month?
- Does the first consumption count toward the monthly limit?
- How often do symptoms recur at each deterioration stage?
- Which potions mitigate which symptoms at each stage?
- What exactly marks the worst-case threshold?
- Can any NPC or institution recognize the condition?
- Are there any jobs that remain possible at the worst stage?

# 9. Sleep, fatigue, and sleeping anywhere

## 9.1 Sleep requirement — established

- The character must sleep every night to maintain sanity and physical performance.
- Skipping sleep gradually reduces strength, speed, and other attributes.
- Sanity decreases with sleep deprivation.
- After **3 days without sleep**, the character forcibly falls asleep wherever they are.
- This can happen on a street or during combat.
- These rules assume the character is not starving and does not have an active curse or injury.

## 9.2 Recovery — established

- After proper sleep resumes, sleep-deprivation effects take **5 days** to recover completely.
- Recovery assumes the character does everything properly afterward, including eating, sleeping, and receiving appropriate treatment.
- Exact daily recovery amounts have not been specified.

## 9.3 Sleeping anywhere — established

The character can sleep almost anywhere. Sleeping in an unsafe place introduces risks:

| Risk | Established consequence |
|---|---|
| Cold weather | The character needs warmth, such as a campfire or equivalent |
| Enemy attack | Enemies may attack the sleeping character |
| Thug attack | Thugs can attack and take carried loot |
| Sneak theft | Thieves can steal goods without waking the character |
| NPC concern | NPCs may become concerned when they see the character sleeping there |
| Mysterious potion | A mysterious potion may appear in the inventory; if obtained this way, it has a higher chance of bad effects |
| SCP-686 bottle | A bottle may very rarely appear, with a stated 5% chance |

## Undecided

- Sleep duration.
- Bed quality and sleep quality.
- Whether the player can wake voluntarily.
- Whether sleeping restores health.
- Safe sleeping locations.
- Campfire fuel and duration.
- Temperature thresholds.
- Enemy and thief selection rules.
- Whether sleep can be interrupted.
- Exact scope of the 5% SCP-686 bottle chance.

# 10. Food, hunger, and nutrition

## Established

- The character must eat to maintain health and support growth needs.
- Overeating is not possible.
- Body-fat accumulation from food is excluded to avoid requiring additional character assets.
- Available food is healthy unless it is poisonous.
- Food supports growth and general survival.
- Poisonous food can cause harm.

## Choking rule — established

Choking can occur when the character tries to eat while the water level is below 80%.

- At 80% or above: no choking from eating.
- Below 80%: choking is possible.
- Choking chance depends on water level and food type.
- Dry food has a choking chance.
- Wet food has no choking chance.
- A previously specified 5% death chance applies as a baseline choking-related death chance, with the chance increasing as water level decreases.

## Undecided

- Hunger meter and consumption frequency.
- Food categories and nutritional values.
- Food spoilage.
- Cooking and preparation.
- Poison identification.
- Food prices and availability.
- Exact choking probability curve.
- Whether the 5% death chance is conditional on a choking event or calculated another way.

# 11. Water and hydration

## Established

- Water is a meaningful survival resource.
- The player carries water in bottles.
- A bottle can have a defined capacity, for example 2 liters.
- Carrying more bottles increases carried weight and reduces speed.

## Water thresholds — established as described

| Water level | Effect |
|---|---|
| Above 80% | Cannot choke while eating |
| 60% | Warning level |
| Below 20% | Dehydration can occur in hot regions after a prolonged period without drinking |

## Undecided

- Whether “water level” means hydration, bottle contents, or a separate meter.
- Whether hydration and carried water are separate variables.
- Water consumption rate.
- Environmental effects on hydration.
- Water collection and refill locations.
- Purification.
- Other beverages.
- Exact dehydration progression and recovery.

# 12. Inventory, carrying weight, and storage

## Established

- Carry weight has a strict limit.
- Carrying more weight reduces speed.
- Strength boosts can increase the carrying limit by a few kilograms.
- Growth that includes permanent strength gain can increase carrying capacity.
- Packing efficiently and managing inventory space matter.
- The character does not start with a large bag.

## Starting equipment

- Small waist bag for small items and a small bottle.
- Leg attachments for carrying melee weapons.

## Progression and storage

- Larger bags can be purchased later.
- Items can be stored at home in chests or other storage systems.
- SCP-686, once in inventory, permanently occupies one slot due to its Curse of Binding.

## Concealed valuables compartment

A special accessory can conceal valuables:
- Stored valuables cannot be stolen or taken by thugs, even while the character sleeps.
- Capacity is very limited.
- It can hold a specified limited amount of currency **or** one or two small pieces of jewelry.
- It is not a replacement for normal inventory capacity.

For implementation and documentation, this can be treated as a limited protected storage compartment.

## Undecided

- Exact weight limit and bag capacity.
- Item dimensions and slot sizes.
- Item stacking.
- Weapon attachment limits.
- Inventory UI.
- Item durability and dropping.
- Storage capacity and access.
- Whether any events other than theft can affect stored items.

# 13. Clothing, equipment, and appearance

## Established

- Clothing can conceal visible physical alterations.
- Heavy clothing can conceal proportions.
- Expensive magical clothing can suppress visible proportions significantly.
- Concealment does not remove physical-performance penalties.
- Outfit should be separate from the body artwork in the proposed sprite pipeline.
- Clothing variants may be needed for different character body sizes.

## Undecided

- Clothing and armor categories.
- Equipment slots.
- Defensive properties.
- Warmth and weather protection.
- Clothing durability and damage.
- Outfit restrictions.
- Prices and acquisition.
- Magical clothing rules.
- Whether clothing can be stolen.
- How equipment affects profession performance.

# 14. NPCs, social standing, respect, and reputation

## Established

NPCs can react to the character's appearance and behavior.

### Appearance reactions
- NPCs react to proportions when the character is less clothed and the proportions are significantly noticeable.
- The noticeable threshold is associated with the point where physical performance begins to suffer.
- Heavy clothing and magical clothing can conceal visible alterations.
- Concealment does not remove physical penalties.

### Behavior reactions
- More modest presentation and behavior generally lead NPCs to respect the character more.
- Careless or inappropriate conduct around ordinary NPCs can decrease respect.
- NPCs may become concerned when the character sleeps in public.
- Distraction or deception mechanics have been discussed for hostile actors, not ordinary NPCs.

### Economic consequences
- Poor reputation can increase prices.
- Some NPCs may refuse to trade.

## Possible social-stat distinction — proposed, not confirmed

| Possible stat | Proposed meaning |
|---|---|
| Charisma | Ability to influence others in social interactions |
| Social status | Current standing in society |
| Respect | An individual NPC's opinion |
| Reputation | General public perception |

This four-stat distinction has not been confirmed as the final system.

## Undecided

- Global vs regional reputation.
- NPC memory and relationship tracking.
- Price calculation.
- Social groups and local norms.
- Disguise rules.
- Reputation recovery.
- Whether crimes or theft affect standing.
- Friendship, rivalry, and hostility systems.

# 15. Jobs, professions, and incremental progression

## Established

The player can perform several jobs to earn currency and respect.

Examples:
- Bakery.
- Blacksmith.
- Farming.
- Adventuring.
- Fighting thugs or other enemies.

### Safe jobs
- Do not normally require fighting.
- Earn less money.
- Progress more slowly.
- Provide a safer income source.

### Adventuring
- Riskier than ordinary employment.
- Can earn more.
- Can involve hostile encounters, injury, lost loot, or death.

### Incremental-game influence
- Repeated activities produce income and rewards.
- The player can improve their situation over time.
- Safe and risky activities have different reward/risk profiles.

### SCP-686 employment interaction
- Persistent symptoms can interfere with work.
- Most currently considered jobs involve NPC interaction.
- The condition can cause the player to lose employment.
- Adventuring becomes impractical at the worst stage because the character is too weak and movement is severely limited.
- A low-movement job with no NPC interaction might theoretically remain possible, but no concrete example has been established.

## Proposed progression grouping — not locked

- Character progression: strength, speed, agility, growth, and conditions.
- Professional progression: job-specific skills.
- Economic progression: currency, equipment, bags, housing, and property.

## Undecided

- Complete profession list.
- Work schedules and hours.
- Job requirements.
- Pay rates and reward formulas.
- Professional skill levels.
- Tools and materials required.
- Whether employment can be automated.
- Hiring employees.
- Business ownership.
- Production while away from a worksite.
- Job loss and reemployment rules.
- Whether jobs can be combined.

# 16. Currency and economy

## Established

- Jobs and adventuring earn currency.
- Currency is used to buy goods, equipment, bags, accommodation, and property.
- Poor reputation can raise prices.
- Some NPCs may refuse to trade.
- Medical treatment may become an important expense.
- The player needs to accumulate money to progress from temporary accommodation to property ownership.

## Undecided

- Currency name and denominations.
- Starting money.
- Prices and balance.
- NPC income and spending.
- Shop inventory and restocking.
- Buying and selling rules.
- Rent and recurring expenses.
- Taxes.
- Supply and demand.
- Business ownership and passive income.
- Whether the economy continues while the player is elsewhere.

# 17. Housing and property

## Established

- The player starts without a home.
- Early accommodation can be a hotel or rented room/tenant arrangement.
- Later, after accumulating enough currency, the player can buy a house or land.
- A home can contain chests and other storage systems.

## Undecided

- Hotel and rent prices.
- Payment schedules and consequences of non-payment.
- Property prices and purchase rules.
- Construction and land development.
- Furniture and storage upgrades.
- Home security.
- NPC visits.
- Property income.
- Multiple properties.
- Whether property can be lost.

# 18. Combat and hostile encounters

## Established

- Adventuring can involve fighting thugs and enemies.
- Thugs can attack the player while sleeping and take carried loot.
- Sneak thieves can steal items without waking the player.
- Combat can cause injury or death.
- Attack, block, and defense animations have been discussed.
- Certain status effects increase enemy encounter probability.
- The arousal status effect increases enemy encounter probability by 40% in forests or open fields.

## Undecided

- Combat style: real-time, turn-based, or hybrid.
- Controls and targeting.
- Weapons and damage.
- Enemy health and attributes.
- Enemy behavior.
- Blocking, dodging, and hit detection.
- Armor and defense.
- Combat rewards and loot.
- Escape mechanics.
- Enemy respawning.
- Ranged weapons.
- Whether all enemies can attack while the player sleeps.

# 19. Status effects and condition interactions

## Known effects

| Condition | Known gameplay effect |
|---|---|
| Weakness | Reduces physical capability |
| Slowness | Reduces movement speed |
| Fatigue | Reduces performance |
| Dizziness | Negative status effect |
| Blackout vision | Reduces visibility |
| Poison | Can become fatal |
| Sleep deprivation | Reduces attributes and sanity |
| Unwanted growth | Can reduce physical performance |
| Dehydration | Can threaten survival |
| Severe injury | Requires medical attention |
| Arousal | Reduces speed by 10%, changes movement, attracts unwanted attention, and affects social standing |
| SCP-686 | Persistent condition with permanent deterioration after repeated consumption |

Multiple negative conditions can interact. Several simultaneous conditions, especially alongside starvation, injury, or low health, can overwhelm the character.

## Arousal status — abstract gameplay definition

- A slight physical alteration, not ordinary growth.
- Changes movement patterns.
- Reduces movement speed by 10%.
- Emits a scent that attracts unwanted attention.
- Reduces social standing.
- Increases enemy encounter probability by 40% in forests and open fields.
- In town, social standing decreases if NPCs witness the character in this state.
- The user has specified that distraction/seduction-like mechanics are only relevant to hostile actors such as enemies, thugs, and bad actors, not ordinary NPCs. Keep this represented as abstract distraction/deception gameplay.

## Undecided

- Whether effects stack.
- Severity levels.
- Status display and notifications.
- NPC detection rules.
- Whether effects pause during sleep.
- Conflicting-effect resolution.
- Maximum simultaneous conditions.
- Resistance and immunity.

# 20. Death, saving, and long-term consequences

## Established death possibilities

The player can die through:
- Starvation.
- Excessive blood loss.
- Poison, especially at low health.
- Curse overload or combinations of negative conditions.
- Dehydration.
- Choking.
- Combat.
- Other hazards that may be added later.

The user emphasizes that interacting conditions can combine and become more dangerous.

## SCP-686 and restart consequences

- The underlying SCP-686 condition cannot be removed through medical procedures.
- Restarting the game is the only way to eliminate it completely.
- The player may choose not to restart because of accumulated wealth, social standing, land, property, and other hard-earned progress.

## Undecided

- Whether ordinary death causes a restart or respawn.
- Whether inventory or currency is lost.
- Whether property persists.
- Checkpoints.
- Manual or automatic saving.
- Multiple save slots.
- Whether conditions persist after loading.
- Permadeath options.
- Whether the game has endings.

# 21. World environments and exploration

## Established environment types and features

- Towns.
- Roads.
- Buildings.
- Grass and outdoor terrain.
- Stones and obstacles.
- Forests.
- Open fields.
- Tunnels.
- Hot regions.
- Cold regions.

Environmental interactions:
- Cold weather affects sleeping and requires warmth.
- Hot regions can contribute to dehydration.
- Forests and open fields have specific encounter-probability interactions.
- Tunnels use side-view camera mode.
- Jumping is available everywhere.

## Undecided

- World map, dimensions, and region boundaries.
- Biomes.
- Weather and seasons.
- Environmental hazards.
- Exploration rewards.
- Fast travel.
- Map interface.
- Random events.
- NPC population and schedules.
- World simulation over time.
- Region-specific resources and economies.

# 22. Crafting, gathering, and production

## Mentioned or implied, but not yet specified

Professions such as farming, baking, and blacksmithing suggest possible production systems.

Potential activities, not yet confirmed as mechanics:
- Gathering resources.
- Farming crops.
- Processing materials.
- Baking food.
- Forging equipment.
- Crafting potions.
- Repairing equipment.

## Undecided

- Resource types.
- Tools.
- Recipes.
- Production times.
- Quality levels.
- Crafting stations.
- Ingredient requirements.
- Resource regeneration.
- Farming seasons.
- Product storage.
- Selling and distribution.

# 23. Quests, story, and goals

No quest or story structure has been established.

## Undecided

- Main storyline.
- Side quests.
- Dynamic quests.
- Factions.
- Antagonists and bosses.
- Endings.
- Achievements and milestones.
- Whether the player can ignore a central story indefinitely.

# 24. Animation and pixel-art asset pipeline

## Animation concepts discussed

Original animation ideas:
- Idle.
- Walk.
- Run.
- Jump.
- Hurt.
- Sit.
- Sleep.

Additional ideas:
- Crawl: distinct low-profile all-fours cycle, different anchor, tail dragging; not simply a reused walk animation.
- Limp: walk variant with asymmetry, lean, and a longer hold on the injured leg.
- Pained walk: reuse walk legs with changed head/torso/arm layers.
- Attack: possible windup, strike, and recovery frames.
- Block/defense: stance and hit reaction.
- Additional state-specific animation variants.

The list and frame counts are not finalized.

## Proposed modular character construction — not locked

Possible layers:
- Tail behind body.
- Hair behind body.
- Legs.
- Torso/hips.
- Arms.
- Head.
- Hair in front.
- Outfit top.
- Outfit bottom.

A modular paper-doll approach could allow only affected layers to change when growth or a condition changes.

Clothing should not be baked into the body art. Different body sizes may require outfit variants rather than runtime stretching, since stretching pixel art can break the pixel grid.

A tiered body-size/animation system was suggested but has not been accepted as final.

## Pixel-art pipeline context

- A Python converter lives at `tools/pixel/image_to_pixel.py`.
- It can crop, remove backgrounds by color distance, resize to a target height, and quantize to a locked palette.
- A converted image from a 96-color process was a better starting point than code-drawn polygons, but still needs manual cleanup for noise, eyes, tail, and outlines.
- Canvas resolution discussion included 96, 128, 192, and 256 pixels. No final resolution is locked; 192 was suggested as a possible compromise, while 128 and 96 were noted as easier to clean up.
- SVG can be useful as an editable master for shapes and variants, but rasterized SVG output may have antialiased edges and does not automatically enforce a pixel grid or palette.

## Undecided

- Final sprite resolution.
- Final animation frame counts and timing.
- Layer anchors and ordering.
- Directional coverage.
- Collision boxes.
- How body changes map to animation variants.
- Outfit compatibility.
- Which assets are hand-authored vs tool-generated.

# 25. Engine and technical architecture

- Engine: Godot 4.7.2, GDScript. The prototype implements the systems in
  plain GDScript classes under `scripts/systems/`, with scenes for the
  town, procedural regions, tunnel, player, and the headless test suite.
- Rendering: 2D placeholder visuals pending final pixel art; gameplay
  logic is independent of the visual layer.
- Save data: versioned JSON, three slots.
- Multiplayer: none; single-player desktop prototype.
- Target platforms and accessibility requirements remain undecided.

# 26. Highest-priority unresolved design questions

These are likely to affect many systems and should be resolved before detailed balancing or implementation.

1. **Core gameplay loop:** What does the player repeatedly do, and what motivates the next activity?
2. **World structure:** How are regions, towns, outdoor areas, and tunnels connected?
3. **Time system:** How does in-game time pass during travel, work, sleep, and other actions?
4. **Water model:** Is the water percentage hydration, bottle contents, or two separate values?
5. **Combat:** What are the controls, weapons, damage rules, and enemy behaviors?
6. **Character attributes:** What are the complete stats, starting values, caps, and formulas?
7. **Medical system:** What conditions exist, how severe are they, and what treatments are available?
8. **Economy:** What are the prices, wages, recurring expenses, and balance rules?
9. **Jobs:** What does the player actually do during a shift, and how does professional progression work?
10. **Inventory:** What are the exact weight, slot, and item-size rules?
11. **Saving and death:** What happens to the character and accumulated progress after death?
12. **SCP-686 balancing:** What exact calendar and deterioration rules govern its monthly consumption allowance and escalating symptoms?

# 27. Suggested implementation order — proposal only

This is a suggested development sequence, not a locked project plan.

1. Foundation: movement, camera transitions, collision, interaction, time, and basic animation.
2. Basic survival: health, food, water, sleep, fatigue, and environment.
3. Inventory and economy: weight, storage, currency, shops, and purchases.
4. World activities: jobs, gathering, crafting, farming, housing, and adventuring.
5. Advanced character systems: growth, unwanted alterations, curses, medical treatment, and status interactions.
6. Social and world simulation: NPC schedules, reputation, respect, reactions, and random events.
7. Long-term progression: property, professional development, major consequences, quests, and endings.

---

# Change log

## 2026-12-09

- Consolidated the current game mechanics into this living document.
- Added camera fade-to-black transitions between perspectives.
- Confirmed jumping is available everywhere.
- Clarified SCP-686's Curse of Binding: once in inventory, it cannot be discarded and occupies one slot permanently.
- Clarified that carrying SCP-686 alone does not trigger its condition; consumption triggers it.
- Added gradual symptom onset over 2–3 in-game days.
- Clarified that fully appeared symptoms never disappear.
- Added the once-per-month consumption rule that does not increase deterioration.
- Clarified that more frequent consumption causes permanent, irreversible deterioration.
- Added minimum-nutrition survival function and the need for ordinary food to improve attributes.
- Added escalating symptoms, shortened recurrence intervals, eventual loss of potion mitigation, and worst-case physical limitation.
- Added employment consequences, including likely job loss and inability to adventure at the worst stage.
- Recorded that a low-movement job without NPC interaction is only a theoretical possibility; no example has been identified.

# Decision log

- **2026-12-09 — Core gameplay loop locked:** Open-ended sandbox combining exploration, work, survival management, and adventuring, with no single mandatory activity.


## Decisions confirmed — 2026-12-09

### Core gameplay loop
- The game is an open-ended sandbox combining exploration, work, survival, and adventuring.
- No single activity is mandatory; players choose how to spend their time.

### Growth and progression
- Natural character growth occurs every 100 in-game days, provided the protagonist maintains healthy routines: eating, sleeping, and working properly.
- Growth potions can accelerate the growth process.
- Growth potions are available from the potion shop.
- The potion shop sells every potion type except SCP-686.
- Job XP is specific to the job being performed. Working one job does not increase experience in another job.
- The exact job XP progression, levels, unlocks, and whether non-job attributes improve separately remain undecided.

### Economy
- Money is earned through work, including ordinary jobs and adventuring.
- Money is required to afford necessities and other purchases, including shelter and food.

### Time
- Time passes continuously in real time, with day/night cycles.

### Survival
- Survival mechanics are core systems. Ignoring hunger, hydration, sleep, health, and related needs can eventually cause serious consequences.

### World structure
- The world consists of several large regions connected by roads, tunnels, and other transitions.

## Remaining design questions
- Character attributes: Which attributes exist, and how do they improve?
- Job progression: What does job-specific XP unlock, and does each job have its own level/rank?
- Natural growth: What exactly grows every 100 days, how is "healthy routine" evaluated, and does each 100-day period grant a fixed amount or a variable amount?
- Time scale: How many real-world minutes correspond to one in-game day?
- Time controls: Can players pause, speed up, or slow down time?
- Survival tuning: What are the exact needs, thresholds, and consequences?
- World regions: How many regions are planned, and are they handcrafted, procedural, or a mix?
- Region transitions: Are roads and tunnels seamless, or do they use loading/fade transitions?


### Progression, growth, time, and world generation — confirmed 2026-12-09

#### Job experience and progression
- Each job has its own independent XP progression.
- Job XP provides all of the following within that job:
  - Higher pay
  - Faster/more efficient work
  - New tasks, recipes, or job-specific abilities
  - Access to higher-level positions or promotions
- Job progression also contributes to broader character progression through increased NPC respect, social status, and salary.
- Job progression does not directly improve physical attributes.

#### Character attributes
- Physical attributes improve through equipment, potions, and permanent upgrades only.
- Repeatedly performing a job does not independently train physical attributes.

#### Natural growth
- Natural growth occurs every 100 in-game days when the protagonist maintains the required healthy routine.
- At each natural growth event, all eligible body regions grow by a fixed amount.
- Regions subject to unwanted growth are excluded from ordinary natural growth.
- The exact eligible regions, fixed growth amount, and health/routine evaluation remain undecided.

#### Growth potions
- Different potion types can have different growth functions:
  - Advance the natural growth timer
  - Trigger an immediate growth event
  - Target specific body regions
- The potion shop sells every potion type except SCP-686.

#### Time
- One complete in-game day takes 20 real-world minutes.
- Normal gameplay uses continuous real-time simulation and day/night cycles.
- Time pausing or acceleration is available only through cheats or a creative menu, similar to Minecraft.

#### World generation
- Regions are procedurally generated.
- The world is composed of several large regions connected by roads, tunnels, and other transitions.
- The exact generation method, region count, biome distribution, and persistence of generated regions remain undecided.


### Growth qualification, levels, reputation, and procedural persistence — confirmed 2026-12-09

#### Healthy routine qualification
- A natural growth event qualifies only if all relevant needs remain above their minimum thresholds.
- The exact needs included, threshold values, and whether the condition must be maintained continuously throughout all 100 days remain to be specified.

#### Growth levels
- There are 12 total growth levels.
- Each eligible region advances by one level at a natural growth event.
- Natural growth stops at level 10.
- The final two levels (11 and 12) carry penalties.
- The exact penalties and how levels 11–12 can be reached, given the natural-growth cap at level 10, remain undecided.

#### Growth potion behavior
- A timer-advancing potion reduces the remaining time by a fixed number of in-game days.
- Region-specific potions can affect a particular region.
- Some specific potions can cause instantaneous growth.
- Exact timer reduction amounts, potion names, region targeting rules, and instantaneous-growth conditions remain undecided.

#### Global reputation
- Progress in any job improves the protagonist's overall standing everywhere.
- Job progression therefore contributes to global NPC respect and social status, rather than being limited to reputation within that profession.

#### Procedural world generation and persistence
- The starting area is handcrafted.
- Other regions are procedurally generated.
- Once a region is generated, its layout is permanently saved for that world rather than regenerated on each visit.
- Natural resources such as coal in mines, stones, and wood regenerate over time.
- Natural resources do not regenerate on land where a building has been constructed.
- Exact regeneration rates, resource limits, and the treatment of partially built or demolished structures remain undecided.


### Starting area, resources, construction, and property — confirmed 2026-12-09

#### Starting area
- The starting area is a small handcrafted town.
- It contains basic shops, jobs, and accommodation.

#### Resource regeneration and depletion
- Natural resources regenerate on fixed real-time intervals.
- Resource deposits are finite and can eventually run out.
- A deposit takes approximately 200 in-game days of continuous, nonstop mining or collection to become depleted.
- The exact relationship between regeneration and depletion is not yet defined: regeneration may replenish deposits while they are being depleted, or may apply only under certain conditions. The real-time regeneration interval and amount also remain undecided.

#### Buildings and land
- Constructing a building prevents natural resource regeneration on the occupied land.
- The player can demolish a building, after which natural regeneration can resume.

#### Player property and construction
- The player can own almost any suitable land.
- The player can use owned land for custom construction and businesses.
- Exact land-claim rules, purchase costs, zoning/suitability restrictions, and construction requirements remain undecided.
