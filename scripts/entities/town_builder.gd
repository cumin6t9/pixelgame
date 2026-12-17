class_name TownBuilder
extends RefCounted
## Handcrafted starting town: Millbrook (name is an assumption).
## Small town with basic shops, jobs, and accommodation (locked):
## bakery, blacksmith, farm, potion shop, general store, hotel,
## clinic, town square, road exits to forest / field / hot / cold /
## mine (via the tunnel entrance).

const TOWN_W := 1920
const TOWN_H := 1280

static func build(parent: Node) -> Dictionary:
	var root := Node2D.new()
	root.name = "town_millbrook"
	parent.add_child(root)
	var ground: ColorRect = PlaceholderFactory.make("grass_field", Vector2(TOWN_W, TOWN_H))
	root.add_child(ground)
	# Road cross through the middle.
	var road_h: ColorRect = PlaceholderFactory.make("road", Vector2(TOWN_W, 64))
	road_h.position = Vector2(0, TOWN_H / 2 - 32)
	root.add_child(road_h)
	var road_v: ColorRect = PlaceholderFactory.make("road", Vector2(64, TOWN_H))
	road_v.position = Vector2(TOWN_W / 2 - 32, 0)
	root.add_child(road_v)
	var interactables: Array = []
	_add_building(root, interactables, "bakery", "bakery", "job",
		{"job_id": "bakery"}, Vector2(224, 192), Vector2(64, 64))
	_add_building(root, interactables, "smithy", "smithy", "job",
		{"job_id": "blacksmith"}, Vector2(544, 192), Vector2(64, 64))
	_add_building(root, interactables, "farm", "farm", "job",
		{"job_id": "farming"}, Vector2(864, 192), Vector2(64, 64))
	_add_building(root, interactables, "potion_shop", "potion_shop", "shop",
		{"shop": "potions"}, Vector2(1184, 192), Vector2(64, 64))
	_add_building(root, interactables, "general_store", "shop", "shop",
		{"shop": "general"}, Vector2(1504, 192), Vector2(64, 64))
	_add_building(root, interactables, "hotel", "hotel", "bed",
		{"bed": "hotel"}, Vector2(224, 896), Vector2(64, 64))
	_add_building(root, interactables, "clinic", "clinic", "clinic",
		{"clinic": true}, Vector2(544, 896), Vector2(64, 64))
	_add_building(root, interactables, "house", "house", "bed",
		{"bed": "rented_room"}, Vector2(864, 896), Vector2(64, 64))
	# Town square NPCs (1x2 blocks, standing on tile centres).
	_add_npc(root, interactables, "baker_mara", Vector2(336, 352))
	_add_npc(root, interactables, "smith_bram", Vector2(656, 352))
	_add_npc(root, interactables, "shopkeeper_ren", Vector2(1616, 352))
	_add_npc(root, interactables, "guard_kett", Vector2(976, 704))
	# Region exits (fade transitions), 2x2 pads on tile boundaries.
	_add_exit(root, interactables, "forest", Vector2(64, 640))
	_add_exit(root, interactables, "field", Vector2(1792, 640))
	_add_exit(root, interactables, "hot_region", Vector2(960, 64))
	_add_exit(root, interactables, "cold_region", Vector2(960, 1216))
	_add_exit(root, interactables, "mine", Vector2(1504, 1088), true)
	# A few decorative obstacles (jumpable rocks), whole tiles.
	_add_obstacle(root, "rock", Vector2(416, 704), Vector2(32, 32))
	_add_obstacle(root, "rock", Vector2(1280, 800), Vector2(32, 32))
	_add_obstacle(root, "tree", Vector2(1792, 512), Vector2(32, 64))
	return {"root": root, "interactables": interactables}

static func _add_building(root: Node, list: Array, visual: String,
		building_id: String, kind: String, data: Dictionary,
		pos: Vector2, size: Vector2) -> void:
	var inter := Interactable.new()
	inter.setup(building_id, kind, data, visual, size)
	inter.position = pos + size / 2.0
	root.add_child(inter)
	list.append(inter)
	var body := StaticBody2D.new()
	body.name = "%s_body" % building_id
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	body.position = pos + size / 2.0
	root.add_child(body)

static func _add_npc(root: Node, list: Array, npc_id: String, pos: Vector2) -> void:
	var inter := Interactable.new()
	inter.setup(npc_id, "npc", {"npc_id": npc_id}, "npc", Vector2(32, 64))
	inter.position = pos
	root.add_child(inter)
	list.append(inter)

static func _add_exit(root: Node, list: Array, region_id: String, pos: Vector2, is_tunnel: bool = false) -> void:
	var inter := Interactable.new()
	inter.setup(region_id, "exit", {"region": region_id, "tunnel": is_tunnel},
		"tunnel" if is_tunnel else "road", Vector2(64, 64))
	inter.position = pos
	root.add_child(inter)
	list.append(inter)

static func _add_obstacle(root: Node, visual: String, pos: Vector2, size: Vector2) -> void:
	var rect: ColorRect = PlaceholderFactory.make(visual, size)
	rect.position = pos
	root.add_child(rect)
	var body := StaticBody2D.new()
	body.name = "%s_obstacle" % visual
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	shape.shape = r
	body.add_child(shape)
	body.position = pos + size / 2.0
	root.add_child(body)
