# Stage 1 — Character Spec

**Source of truth:** canonical blue fox model sheet, ~180 cm. The reference sheet itself is not distributed with this repository.
**Secondary reference:** white fox sheet, ~170 cm, headshot framing only. It is also not distributed here.
**Pixel style references only, not final art:** blue pixel concept and sprite-sheet references (not distributed). Both look AI-generated pixel-style. Final pixel art must be real, hand-cleaned pixel art.
**Style target (confirmed 2026-12-09):** high-detail modern pixel art like *Changed* (Steam 814540) — detailed character designs, not 8/16-bit retro chunky style. "Pixel game" here means the pixel-art technique, not old hardware limits.

**Status:** APPROVED 2026-12-09 for identity / proportions / palette / outfit (§1–§7). All §7 resolutions confirmed, eye colour purple-magenta, foot plantigrade. Pixel canvas and frame counts were REOPENED 2026-12-09 — see §9.4 and §10. Stage 2 may proceed on request — do not auto-chain.

## 1. Identity lock

- Adult anthropomorphic fox, female-presenting, stylized / toon, not photoreal.
- Height: **180 cm (5'11")** — the canonical sheet scale. the secondary sheet's 170 cm is rejected, see §5.1.
- Fur: blue base, white markings.
- Hair: long, messy, blue, to mid-back / waist in back view.
- Tail: large, fluffy, blue with white tip, separate rigged chain in 3D.
- Eyes: purple / magenta-purple. See §5.3 — brief says purple, sheet reads magenta-pink.
- Outfit: pink two-piece, triangle top + side-tie bottoms. No hoodie / shorts — those belong to the secondary sheet only.

## 2. Proportions — approximate, not traced

Views are not true orthographic, so these are ranges from the the canonical sheet front/side/back, not pixel-perfect measurements.

- Total: ~6.5–7 heads tall, ears included. Head (chin to ear tip) ~1 unit.
- Ears: tall, pointed, ~0.9–1.0 head-height above skull, set wide.
- Torso: bust wide, waist narrow, hips widest point of torso. Front view: hip width > bust width > waist width. Side view: bust depth moderate, hip / thigh depth largest.
- Legs: long, plantigrade flat feet. Thigh is the thickest leg segment, calf tapers, ankle narrow, paw foot wide with 3 visible toes in front view.
- Arms: slender, hands to mid-thigh in front view. No hand close-up exists — see §6.
- Hair volume: back view is widest — hair mass extends beyond shoulders, to mid-back. Front view hair frames face and falls past chest.
- Tail: attaches at sacrum / low back, just above buttocks. Length: tip reaches mid-calf to just below knee in back view. Width at widest: ~0.8× hip width. White tip is roughly the lower 40–50% of tail length in back view, less in side view — see §5.6.

## 3. Palette — sampled from the canonical sheet, approximate

Sampled from the 7-swatch row in the canonical sheet (centres averaged 11×11 px). AI sheet has shading / compression, so treat as base colours to lock, not exact print values.

| Use | Hex (sampled) |
|---|---|
| Fur blue, main | #6B86F7 |
| Fur blue, light / highlight | #93A7FD |
| White fur / muzzle / chest / socks / tail tip | #F9F3FD |
| Pale pink-lavender, inner ear / soft shade | #EBC7EB |
| Pink, bikini | #D75EA8 |
| Purple, eye / deep shade | #7641AF |
| Dark purple, eye / outline shade | #6039A3 |

Pixel palette to be derived from these 7 + shades: proposed 16–32 colours total, locked at the pixel-art gate. Do not add new hues without approval.

## 4. Silhouette notes

- Read at a glance: tall ears + long messy hair + huge tail with white tip.
- Front silhouette: ears → hair flare → narrow waist → wide hips/thighs → white socks → paw feet. Tail visible behind left leg (viewer left) in front view.
- Side silhouette: hair mass behind head, bust forward, tail sweeping back and down.
- Back silhouette: hair covers upper back, tail dominates lower half, white tip is the brightest shape.
- Pixel scale: hair must simplify to 3–4 large shapes, tail to 2 shapes (blue base + white tip), face to ears + eyes + muzzle. No fine hair strands at sprite size.

## 5. Outfit

- Top: pink triangle bikini top, thin straps, tied at back (side view shows back tie).
- Bottom: pink side-tie bikini bottoms, ties at both hips, small bows.
- No shoes, no hoodie, no shorts, no belt in canonical version.
- Pixel version: same two pieces, ties readable as 2–3 px bows at sprite scale.

## 6. Face and expressions

- Face: the canonical sheet Face (Neutral) is primary for colour and features. the secondary sheet headshot is framing / neutral-expression reference only — see §7.1, it cannot be used for colour.
- Features: small black nose, short white muzzle, purple/magenta eyes with heavy upper lash, small closed-mouth smile in neutral.
- Ears: blue outside, pink inner with white tuft at base.
- 6 expressions in the canonical sheet, top row left→right: neutral / soft smile, laughing (eyes closed, mouth open), blushing / embarrassed (eyes half-closed, pink cheeks). Bottom row: angry, surprised (wide eyes, open mouth), sad / eyes closed, head down.
- Missing: inside of mouth (teeth / tongue) for open-mouth blendshapes, paw pads, hand palm/back close-ups. Must be decided before final face work.

## 7. Contradictions between views — proposed resolutions

### 7.1 Face source conflicts with colour
Brief arbitration says Face: the secondary sheet neutral headshot, but the secondary sheet is the white fox — white fur, gold eyes, black ear clip, hoodie. the canonical sheet has its own Face (Neutral), blue, magenta eyes, no clip.
**Resolution:** Use the secondary sheet only for framing and neutral expression (mouth closed, gaze level). Take all colour, ear, muzzle and eye design from the canonical sheet. 

### 7.2 Height: 170 cm vs 180 cm
the secondary sheet: ~170 cm (5'7"). the canonical sheet: ~180 cm (5'11").
**Resolution:** 180 cm, per canonical the canonical sheet. 

### 7.3 Fur / eye / outfit are different characters in the secondary sheet vs the canonical sheet
the secondary sheet: white fur, gold eyes, dark hoodie + white tank + denim shorts + belt, black ear clip.
the canonical sheet: blue fur, magenta-purple eyes, pink bikini, no clip.
**Resolution:** the canonical sheet wins on every point. the secondary sheet contributes nothing except headshot framing. If you intended the secondary sheet as an alternate outfit, say so — do not assume.

### 7.4 Eye colour: brief vs sheet
Brief §1 says purple eyes. the canonical sheet eyes read magenta-pink with purple shadow (#7641AF / #6039A3 in palette, eye itself pinker).
**Resolution:** Lock eye iris as purple-magenta, base #7641AF, highlight pink. 

### 7.5 Tail white-tip extent differs by view
Back view: white tip ~45% of tail. Side view: white tip smaller / lower, blue covers more. Front view: tail mostly hidden, tip white at lower left.
**Resolution:** Use back view. White tip = lower 40–50%, with a jagged fur boundary, not a straight line.

### 7.6 Hair length / volume differs by view
Front: hair to chest / waist at sides. Side: hair to mid-back, full. Back: hair to mid-back, very voluminous, covers shoulders.
**Resolution:** Use back view for volume, side view for depth. Hair length to mid-back, not to waist.

### 7.7 Bust / hip ratio differs front vs side
Front view hips wider than bust. Side view bust depth reads larger relative to hips than front suggests.
**Resolution:** Use front view for width, side view for depth, per brief arbitration. Do not average them into a third shape.

### 7.8 Pixel refs contradict the brief frame counts
Sprite sheet (sprite-sheet reference, not distributed): Idle 2 frames, Walk 3, Run 2, Jump / Hurt / Sit / Sleep 1 each.
Brief §5 Stage 4: Idle ~4, Walk 6–8, Run 6–8.
Pixel concept (pixel-concept reference, not distributed): also exaggerates bust / hip vs model sheet, different poses (arm raised, sitting), 5-colour swatch vs 7-colour sheet.
**Resolution:** Treat both pixel images as style / pose inspiration only. Frame counts follow the brief, not the sheet. 
**REOPENED 2026-12-09:** per pixelgame design doc §24, "the list and frame counts are not finalized" — final animation frame counts and timing, and directional coverage, are undecided in the repo. The ~120-frame set in §10 is a local proposal only, not a repo lock.

### 7.9 Foot / toe count
Front view shows 3 toes per foot. Side view shows a single paw shape, no toe separation. No paw-pad close-up.
**Resolution:** Plantigrade, 3 toes front, pads to be designed during character production and approved — not invented silently now.

## 8. Missing / ambiguous — do not guess

- Hand palm/back, finger count in detail, paw pads.
- Inside mouth for laughing / surprised blendshapes.
- True orthographic views — current views have slight perspective.
- Ear clip: present in the secondary sheet only. Proposed: omit. 
- Back tie detail for bikini top, and whether bottom ties are bows or knots.

## 9. Decisions and open items

Confirmed 2026-12-09:

1. Plantigrade feet.
2. Height 180 cm; canonical blue design and pink bikini win; secondary sheet is headshot framing only.
3. Purple-magenta eyes.

Still open:

1. **Pixel canvas:** no canvas is locked. Candidates discussed: 96, 128, 192, and 256 px. The current Godot protagonist placeholder is 32x64 px (1x2 tiles), so a square sprite canvas needs an explicit visual-overhang decision. See the game design notes, section 24.
2. **Pixel palette size:** derive 16-32 colours from the seven base colours; exact cap is not locked.
3. **Base mesh:** scratch build vs a licence-checked CC0/CC-BY base with custom head, ears, tail, and paws. No base is chosen.
4. **Fur:** stylized fur cards vs Blender hair curves/groom. Decide before final character production.
5. **Production route:** current working approach is 3D first, then convert to pixel assets with hand cleanup. Each stage still needs explicit approval before the next begins.

## 10. Gate

**APPROVED 2026-12-09, PARTIALLY REOPENED 2026-12-09.** §9.1–9.3 locked: plantigrade confirmed, 180 cm / blue / bikini / the secondary sheet framing-only confirmed, eyes purple-magenta confirmed. §9.4 pixel canvas REOPENED — no canvas locked, per pixelgame design doc §24 (see §9.4). §9.5–9.8 remain open for Stage 3/4 gates. Character-production stages start only on explicit request — do not auto-chain.

**Movement — REOPENED 2026-12-09, repo is truth:** pixelgame design doc §3 is mixed perspective — towns/outdoors top-down, tunnels flat side-view — not "4-way top-down only". §24 leaves directional coverage, final frame counts and timing undecided. The earlier local note below is therefore a proposal only, not a lock: 4-way top-down, pixel first via Route B (hand-drawn keys, no 3D dependency), full set ~120 frames: Idle 16, Walk 32, Run 32, Jump 16, Hurt 8, Sit 4, Sleep 12, MVP Idle + Walk first, review Idle before Walk. Do not cite canvas, frame counts, or top-down-only movement as locked facts until the design notes are updated.
