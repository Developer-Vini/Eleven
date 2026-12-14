extends Node3D
@onready var Text_label: Label3D = $"Main Text Label"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Player/AudioStreamPlayer2D.stop()
#	$Player/Control/Label.hide()
#	$Player/SpringArm3D/CameraHolder/Camera3D/HandHolder.hide()
	Text_label.text = "Welcome to Eleven FPS!"
	await get_tree().create_timer(3).timeout
	Text_label.text = "You can move your character with W A S D"
	await get_tree().create_timer(2.5).timeout # Will change for check movement
	Text_label.text = "You see this on your hand? Thats your HP it decreasses overtime!"
	await get_tree().create_timer(2.5).timeout # Will change for check movement
	Text_label.text = "You see this on your other hand? Shoot it! Press LMB to Shoot!"
	if Global.first_shot == false:
		await Global.first_shot_fired
	await get_tree().create_timer(0.5).timeout
	Text_label.text = "Good Job!"
	await get_tree().create_timer(1.5).timeout
	Text_label.text = "You can dash with SHIFT and slide with CTRL"
	await get_tree().create_timer(3).timeout
	Text_label.text = "You can also triple jump with SPACE BAR"
	await get_tree().create_timer(3).timeout
	Text_label.text = "Seems like you learnt the basics! Kill 3 {placeholder} to survive!"
	Global.tut_done.emit()
	await Global.killed_3
	Text_label.text = "Try to get the highest score!"
	await get_tree().create_timer(3).timeout
	TransitionManager.transition_to("res://scenes/world.tscn", 1.0);
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_tut_song_finished() -> void:
	$TutSong.play()
	pass # Replace with function body.
