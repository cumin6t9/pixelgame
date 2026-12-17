class_name CameraTransition
extends CanvasLayer
## Fade-to-black perspective transition (doc §3): fade out, switch the
## camera/scene, fade back in. NOT a continuous rotation.

var _overlay: ColorRect = null
var _tween: Tween = null

func _ready() -> void:
	layer = 100
	_overlay = ColorRect.new()
	_overlay.name = "fade_overlay"
	_overlay.color = Color(0, 0, 0, 0)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)

func fade_out(duration: float = 0.4) -> void:
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(_overlay, "color:a", 1.0, duration)

func fade_in(duration: float = 0.4) -> void:
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(_overlay, "color:a", 0.0, duration)

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null

## Full transition: fade out, run `switch_fn`, fade back in.
func transition(switch_fn: Callable, fade_duration: float = 0.4) -> void:
	fade_out(fade_duration)
	await get_tree().create_timer(fade_duration).timeout
	switch_fn.call()
	fade_in(fade_duration)
