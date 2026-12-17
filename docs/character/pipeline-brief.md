
# Character Pipeline Brief

## Goal

Produce one original character in two faithful versions:

1. A stylized 3D model suitable as the source for game assets.
2. A real pixel-art sprite set, hand-cleaned on a fixed grid with a limited palette.

The character is an adult anthropomorphic blue fox with white markings, long messy blue hair, a large fluffy tail with a white tip, purple-magenta eyes, plantigrade feet, and a pink two-piece outfit with side ties. The detailed identity, proportions, palette, silhouette, outfit, and resolved reference contradictions are in `stage-01-spec.md`.

## Rules

- Do not redesign the character. The approved spec is the source of truth.
- Reference sheets are concept references, not ground truth, and are not included in this repository.
- Concept/diffusion output and image-to-3D output are never final art. Image-to-3D may be used only as blockout reference.
- Final pixel art must be hand-cleaned pixel art: one canvas size, one pixel grid, no anti-aliased blur, and no mixed pixel sizes.
- Stop at every stage gate for review. Do not chain stages automatically.
- Record the licence and provenance of every external asset in `../../ASSET_PROVENANCE.md` before it is used.
- Prefer FOSS tools that can be scripted headlessly.

## Reference arbitration

Where reference sheets disagree:

- Body width: canonical front view.
- Body depth and profile: canonical side view.
- Tail and hair volume: canonical back view.
- Face framing: secondary neutral headshot.
- Colour, outfit, height, ears, muzzle, and eye design: canonical blue design.

Anything still ambiguous must be listed and decided explicitly rather than invented silently. Known missing details include hand palm/back close-ups, paw pads, inside of mouth, and true orthographic views.

## Stages and gates

### Stage 1: Spec lock

Complete. See `stage-01-spec.md`. Identity, proportions, palette, outfit, plantigrade feet, 180 cm height, and purple-magenta eyes were approved on 2026-12-09. Pixel canvas and frame counts remain open.

### Stage 2: 3D blockout

Build or adapt a base at real-world scale, then block out body, head, ears, tail, and hair volumes.

**Gate:** silhouette and proportions approved.

### Stage 3: Final 3D character

Clean topology, UVs, stylized materials using the locked palette, hair approach decided, tail as a separate rigged chain, body rig, and facial blendshapes/expressions.

**Gate:** model, rig, and weight painting approved.

### Stage 4: Pixel art

Current working approach is 3D first, then convert renders or poses to pixel assets and clean them by hand. Hair must simplify to three or four large shapes at sprite scale.

Canvas size, directional coverage, frame counts, and timing are not locked yet. The first Idle frame/animation must be approved before producing the rest.

**Gate:** Idle approved at the chosen canvas and proportions.

### Stage 5: Packaging

Produce spritesheets and frame metadata, organize source files, and document tool versions and reproduction commands.

## Tooling

- Blender Python (`bpy`) in headless mode for model inspection and renders.
- Pixel tools under `../../tools/pixel/`.
- Blender inspection/render helpers under `../../tools/blender/`.
- A pixel editor such as Aseprite, LibreSprite, or Pixelorama for hand cleanup.

## Known hard parts

- Hair and tail deformation and secondary motion.
- Hip, thigh, and bust deformation at the rig.
- Keeping 3D and pixel versions recognizably the same character.
- Face and ear readability at sprite size.

## Definition of done

- Approved 3D character with rig, tail chain, hair, and facial expressions.
- Approved pixel sprite set on one canvas, one grid, and one locked palette.
- Both versions read as the same character at a glance.
- Sources, licences, provenance, and reproduction steps documented.
