class_name TunnelBuilder
extends RefCounted
## Side-view tunnel (doc §3: tunnels use a flat side-view; movement is
## left/right, up/down only where stairs are present). The tunnel is a
## transition space: enter from town, exit to the mine region. A stairs
## interactable represents the up/down connection (see docs/dev/KNOWN_ISSUES.md).

const TUNNEL_W := 1600
const TUNNEL_H := 320

static func build(parent: Node) -> Dictionary:
	var root := Node2D.new()
	root.name = "tunnel"
	parent.add_child(root)
	var floor: ColorRect = PlaceholderFactory.make("stone_floor", Vector2(TUNNEL_W, TUNNEL_H))
	root.add_child(floor)
	var ceiling: ColorRect = PlaceholderFactory.make("tunnel", Vector2(TUNNEL_W, 32))
	root.add_child(ceiling)
	var interactables: Array = []
	var stairs := Interactable.new()
	stairs.setup("stairs_down", "stairs", {"region": "mine"}, "road", Vector2(64, 64))
	stairs.position = Vector2(TUNNEL_W - 128, TUNNEL_H - 64)
	root.add_child(stairs)
	interactables.append(stairs)
	var back := Interactable.new()
	back.setup("town", "exit", {"region": "town"}, "road", Vector2(64, 64))
	back.position = Vector2(96, TUNNEL_H - 64)
	root.add_child(back)
	interactables.append(back)
	var coal := Interactable.new()
	coal.setup("tunnel_coal", "deposit",
		{"region": "mine", "deposit_id": "mine_deposit_0",
		"resource": "coal", "units": 200}, "deposit_coal", Vector2(32, 32))
	coal.position = Vector2(TUNNEL_W / 2 + 16, TUNNEL_H - 48)
	root.add_child(coal)
	interactables.append(coal)
	return {"root": root, "interactables": interactables}
