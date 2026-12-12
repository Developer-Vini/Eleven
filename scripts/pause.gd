extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_exit_pressed() -> void:
	pass # Replace with function body.


func _on_options_pressed() -> void:
	pass # Replace with function body.

func _on_resume_pressed() -> void:
	self.visible = false
	Global.paused = !Global.paused
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = !get_tree().paused

