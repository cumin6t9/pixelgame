class_name Interactable
extends Area2D
## An interactable thing in the world: job site, shop, exit, deposit,
## NPC, bed, chest. The `kind` decides what GameState/main does with it.
## Visual is a labelled placeholder rect; gameplay reads `kind`/`id`.

signal activated(interactable: Interactable)

var interact_id: String = ""
var kind: String = ""  # job, shop, exit, deposit, npc, bed, chest, clinic
var data: Dictionary = {}

func setup(p_id: String, p_kind: String, p_data: Dictionary, visual: String, size: Vector2) -> void:
	interact_id = p_id
	kind = p_kind
	data = p_data
	name = "%s_%s" % [p_kind, p_id]
	var rect: ColorRect = PlaceholderFactory.make(visual, size)
	rect.position = -size / 2.0
	add_child(rect)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = maxf(size.x, size.y) * 0.6
	shape.shape = circle
	add_child(shape)

func interact() -> void:
	activated.emit(self)
