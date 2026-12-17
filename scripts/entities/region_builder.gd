class_name RegionBuilder
extends RefCounted
## Builds a procedural region scene from a WorldGen layout (seeded,
## persisted — the layout passed in is the saved one, never regenerated
## here). Trees/rocks are obstacles; deposits are harvest interactables;
## a "town" exit returns to Millbrook.

static func build(parent: Node, layout: Dictionary, world: WorldGen) -> Dictionary:
	var root := Node2D.new()
	root.name = "region_%s" % String(layout.get("id", "unknown"))
	parent.add_child(root)
	var size_px: float = WorldGen.REGION_SIZE_TILES * WorldGen.TILE
	var ground: ColorRect = PlaceholderFactory.make(String(layout.get("ground", "grass_field")), Vector2(size_px, size_px))
	root.add_child(ground)
	var interactables: Array = []
	for tree in layout.get("trees", []):
		_add_obstacle(root, "tree", Vector2(tree[0], tree[1]) * WorldGen.TILE, Vector2(32, 64))
	for rock in layout.get("rocks", []):
		_add_obstacle(root, "rock", Vector2(rock[0], rock[1]) * WorldGen.TILE, Vector2(32, 32))
	for dep in layout.get("deposits", []):
		var tile: Array = dep["tile"]
		var visual: String = "deposit_%s" % String(dep["resource"])
		var inter := Interactable.new()
		inter.setup(String(dep["id"]), "deposit",
			{"region": String(layout["id"]), "deposit_id": String(dep["id"]),
			"resource": String(dep["resource"]), "units": int(dep["units"])},
			visual, Vector2(32, 32))
		inter.position = Vector2(tile[0], tile[1]) * WorldGen.TILE + Vector2(16, 16)
		root.add_child(inter)
		interactables.append(inter)
	# Exit back to town (south edge): 2x2 pad, top-left (736, 1472),
	# centre (768, 1504) — also GameState.REGION_TOWN_EXIT.
	var exit := Interactable.new()
	exit.setup("town", "exit", {"region": "town"}, "road", Vector2(64, 64))
	exit.position = Vector2(size_px / 2, size_px - 32)
	root.add_child(exit)
	interactables.append(exit)
	# A thug spawns in forest/field (adventuring content).
	if String(layout.get("id", "")) in ["forest", "field"]:
		var thug := Interactable.new()
		thug.setup("thug_1", "enemy", {"enemy_id": "thug_1"}, "thug", Vector2(32, 64))
		thug.position = Vector2(size_px / 2 + 208, size_px / 2)
		root.add_child(thug)
		interactables.append(thug)
	return {"root": root, "interactables": interactables}

static func _add_obstacle(root: Node, visual: String, pos: Vector2, size: Vector2) -> void:
	var rect: ColorRect = PlaceholderFactory.make(visual, size)
	rect.position = pos
	root.add_child(rect)
	var body := StaticBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	shape.shape = r
	body.add_child(shape)
	body.position = pos + size / 2.0
	root.add_child(body)
