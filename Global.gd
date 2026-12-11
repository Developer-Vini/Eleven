extends Node

@export var player: CharacterBody3D

#tutorial

signal first_shot_fired
@export var first_shot = false
@onready var player_level
signal tut_done
signal killed_3
var paused := false

#Settings
var sensi: float

func _process(delta: float) -> void:
#	player_level = player.health / 10
	pass
