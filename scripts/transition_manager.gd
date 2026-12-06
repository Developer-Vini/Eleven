# Ad Maiorem Dei Gloriam!
## Autoload TransitionManager
extends CanvasLayer

var _transitioning: bool = false

func transition_to(scene: String, transition_duration: float = 1.0) -> void:
	if _transitioning: return
	
	
	$ColorRect.visible = true
	$ColorRect.material.set_shader_parameter("block_width", 0.0)
	_transitioning = true
	
	var tween: Tween = create_tween()
	await tween.tween_property($ColorRect.material, "shader_parameter/block_width", 1.0, transition_duration / 2.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN).finished
	
	$ColorRect.pivot_offset_ratio = Vector2.ONE / 2.0
	$ColorRect.rotation_degrees += 180.0
	
	get_tree().change_scene_to_file(scene)
	await get_tree().scene_changed
	await get_tree().create_timer(0.2).timeout
	
	if !tween.is_valid() || !tween.is_running():
		tween.kill()
		tween = create_tween()
	await tween.tween_property($ColorRect.material, "shader_parameter/block_width", 0.0, transition_duration / 2.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN).finished
	
	$ColorRect.rotation_degrees += 180
	$ColorRect.visible = false
	_transitioning = false
