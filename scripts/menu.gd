# Ad Maiorem Dei Gloriam!
class_name Menu
extends CanvasLayer


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		TransitionManager.transition_to("res://scenes/world.tscn", 1.0)
