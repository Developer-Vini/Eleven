extends Node

@export var player: CharacterBody3D
signal first_shot_fired
@export var first_shot = false
@onready var player_level
signal tut_done
signal killed_3
var paused := false
func _process(delta: float) -> void:
#	player_level = player.health / 10
	pass
