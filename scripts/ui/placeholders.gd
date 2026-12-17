class_name PlaceholderFactory
extends RefCounted
## Semantic placeholder visuals. Every visual has a meaningful identity
## ("grass_field", "tree", "house", "water", "protagonist", …) and is a
## plain ColorRect / Polygon2D. Real pixel art replaces this factory
## later — gameplay code never depends on how things look, only on the
## identity string and the node's position/size.
## Protagonist colours use the LOCKED character palette (stage-01-spec):
## fur #6B86F7, light #93A7FD, white #F9F3FD, bikini pink #D75EA8.

const COLORS := {
	"grass_field": Color("4a7c3a"),
	"sand_field": Color("c2a878"),
	"snow_field": Color("dfe8f2"),
	"stone_floor": Color("6e6e6e"),
	"road": Color("8a7a5c"),
	"water": Color("3a6fd8"),
	"tree": Color("2d5a27"),
	"rock": Color("7d7d7d"),
	"house": Color("a8763e"),
	"shop": Color("b5651d"),
	"bakery": Color("d9a066"),
	"smithy": Color("5c5c5c"),
	"farm": Color("7a9a4a"),
	"potion_shop": Color("7641af"),
	"hotel": Color("4a6fa5"),
	"clinic": Color("e8e8e8"),
	"protagonist": Color("6b86f7"),
	"protagonist_light": Color("93a7fd"),
	"protagonist_white": Color("f9f3fd"),
	"bikini_pink": Color("d75ea8"),
	"npc": Color("e0a458"),
	"thug": Color("8a2f2f"),
	"deposit_wood": Color("6b4a2f"),
	"deposit_stone": Color("9a9a9a"),
	"deposit_coal": Color("2b2b2b"),
	"deposit_iron_ore": Color("b07850"),
	"tunnel": Color("3a3a3a"),
	"chest": Color("8a5a2b"),
}

const TILE := 32
## Standard block sizes in whole tiles (design ruling 2026-12-09).
## Every world placeholder occupies whole tiles: sizes are TILE
## multiples and top-left corners sit on tile boundaries (or, for
## centred interactables, on tile centres). The protagonist visual is
## 1 wide x 2 tall; every building is 2x2 (= 4 blocks).
const BLOCK_TILES := {
	"protagonist": Vector2i(1, 2),
	"npc": Vector2i(1, 2),
	"thug": Vector2i(1, 2),
	"house": Vector2i(2, 2),
	"bakery": Vector2i(2, 2),
	"smithy": Vector2i(2, 2),
	"farm": Vector2i(2, 2),
	"potion_shop": Vector2i(2, 2),
	"shop": Vector2i(2, 2),
	"hotel": Vector2i(2, 2),
	"clinic": Vector2i(2, 2),
	"tree": Vector2i(1, 2),
	"rock": Vector2i(1, 1),
	"deposit_wood": Vector2i(1, 1),
	"deposit_stone": Vector2i(1, 1),
	"deposit_coal": Vector2i(1, 1),
	"deposit_iron_ore": Vector2i(1, 1),
	"chest": Vector2i(1, 1),
	"road": Vector2i(2, 2),
	"tunnel": Vector2i(2, 2),
}

## Build a labelled placeholder rect for `identity`.
## Label shows the identity and its tile size, e.g. "house 2x2".
static func make(identity: String, size: Vector2) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = identity
	rect.color = COLORS.get(identity, Color("ff00ff"))
	rect.size = size
	var label := Label.new()
	label.text = "%s %dx%d" % [identity, int(size.x / TILE), int(size.y / TILE)]
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	rect.add_child(label)
	return rect

## Build a placeholder rect sized in whole tiles: make_tiles("house", 2, 2)
## is a 64x64 block labelled "house 2x2".
static func make_tiles(identity: String, w_tiles: int, h_tiles: int) -> ColorRect:
	return make(identity, Vector2(w_tiles * TILE, h_tiles * TILE))

## Tile size in px for an identity, from BLOCK_TILES (fallback 1x1).
static func block_size(identity: String) -> Vector2:
	var t: Vector2i = BLOCK_TILES.get(identity, Vector2i(1, 1))
	return Vector2(t.x * TILE, t.y * TILE)

## True when a rect's size is a whole number of tiles.
static func is_tile_sized(size: Vector2) -> bool:
	return int(size.x) % TILE == 0 and int(size.y) % TILE == 0

## Protagonist placeholder: blue fox body (rect) + white tail-tip and
## pink bikini markers, built from the locked palette. NOT final art.
## The whole visual fits in a 1x2-tile box (32x64, x -16..16, y -64..0
## from the feet origin) — the body rect itself is 32x64. It is a
## separate Node2D layer above the terrain (z_index 10): visual size
## is independent of the r=12 collision circle, so a future 2.5-tile
## sprite needs no gameplay change.
static func make_protagonist() -> Node2D:
	var root := Node2D.new()
	root.name = "protagonist"
	root.z_index = 10
	var body := ColorRect.new()
	body.name = "fox_body"
	body.color = COLORS["protagonist"]
	body.size = Vector2(32, 64)
	body.position = Vector2(-16, -64)
	root.add_child(body)
	var label := Label.new()
	label.text = "protagonist 1x2"
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	body.add_child(label)
	var tail := ColorRect.new()
	tail.name = "fox_tail"
	tail.color = COLORS["protagonist_light"]
	tail.size = Vector2(8, 20)
	tail.position = Vector2(-16, -28)
	root.add_child(tail)
	var tail_tip := ColorRect.new()
	tail_tip.name = "fox_tail_tip"
	tail_tip.color = COLORS["protagonist_white"]
	tail_tip.size = Vector2(8, 8)
	tail_tip.position = Vector2(-16, -12)
	root.add_child(tail_tip)
	var bikini := ColorRect.new()
	bikini.name = "bikini_top"
	bikini.color = COLORS["bikini_pink"]
	bikini.size = Vector2(32, 6)
	bikini.position = Vector2(-16, -40)
	root.add_child(bikini)
	var ears := ColorRect.new()
	ears.name = "fox_ears"
	ears.color = COLORS["protagonist"]
	ears.size = Vector2(24, 8)
	ears.position = Vector2(-12, -64)
	root.add_child(ears)
	return root
