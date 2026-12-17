class_name Player
extends CharacterBody2D
## Top-down player. 4-way + diagonal movement, jump everywhere
## (jump clears obstacles while airborne), melee attack / block,
## interaction radius. Speed comes from GameState (weight, status,
## SCP-686). Visuals are placeholders only (PlaceholderFactory).

signal interacted(target: Node)

var facing := Vector2.DOWN
var is_blocking: bool = false
var is_airborne: bool = false
var _jump_t: float = 0.0
var _jump_duration: float = 0.45
var _visual: Node2D = null
var _interact_area: Area2D = null
var _attack_cooldown: float = 0.0

const OBSTACLE_LAYER := 2  # obstacles live on physics layer 2

func _ready() -> void:
	_visual = PlaceholderFactory.make_protagonist()
	add_child(_visual)
	# Collision shape comes from player.tscn (CircleShape2D r=12).
	_interact_area = Area2D.new()
	_interact_area.name = "InteractArea"
	var area_shape := CollisionShape2D.new()
	var area_circle := CircleShape2D.new()
	area_circle.radius = 48.0
	area_shape.shape = area_circle
	_interact_area.add_child(area_shape)
	add_child(_interact_area)
	var cam := Camera2D.new()
	cam.name = "PlayerCamera"
	cam.position_smoothing_enabled = true
	add_child(cam)

func _physics_process(delta: float) -> void:
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	var gs: Node = get_node_or_null("/root/GameState")
	var input_dir: Vector2 = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down")
	is_blocking = Input.is_action_pressed("block")
	if input_dir.length() > 0.0:
		facing = input_dir.normalized()
	var speed: float = 120.0
	if gs != null:
		speed = gs.effective_move_speed()
	if is_blocking:
		speed *= 0.4
	velocity = input_dir.normalized() * speed if input_dir.length() > 0.0 else Vector2.ZERO
	# Jump: hop with a visual offset; while airborne, ignore obstacles.
	if Input.is_action_just_pressed("jump") and not is_airborne:
		if gs == null or gs.can_jump():
			is_airborne = true
			_jump_t = 0.0
			collision_mask &= ~OBSTACLE_LAYER
	if is_airborne:
		_jump_t += delta
		var k: float = _jump_t / _jump_duration
		if k >= 1.0:
			is_airborne = false
			_visual.position.y = 0.0
			collision_mask |= OBSTACLE_LAYER
		else:
			# Parabolic hop; height scales with jump multiplier.
			var jm: float = 1.0
			if gs != null:
				jm = gs.stats.eff_jump_mult()
			_visual.position.y = -sin(k * PI) * 28.0 * jm
	move_and_slide()
	if Input.is_action_just_pressed("attack"):
		_try_attack()
	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _try_attack() -> void:
	if _attack_cooldown > 0.0:
		return
	_attack_cooldown = 0.4
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var weapon_damage := 6.0
	for weapon_id in gs.inventory.weapons:
		var def: Dictionary = ItemDatabase.get_item(String(weapon_id))
		weapon_damage = maxf(weapon_damage, float(def.get("damage", 6.0)))
	var dealt: float = gs.combat.player_attack(global_position, facing, weapon_damage)
	if dealt > 0.0:
		gs.log_message("You hit for %d damage." % int(dealt))

func _try_interact() -> void:
	var best: Node = null
	var best_d := 1e9
	for area in _interact_area.get_overlapping_areas():
		var d: float = global_position.distance_to(area.global_position)
		if d < best_d:
			best_d = d
			best = area
	if best != null:
		interacted.emit(best)
		if best.has_method("interact"):
			best.interact()
