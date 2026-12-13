extends Node

@export var player: CharacterBody3D

#tutorial

signal first_shot_fired
@export var first_shot = false
@onready var player_level = 1
signal tut_done
signal killed_3
var paused := false

#Settings
var sensi: float

func _process(delta: float) -> void:
	pass
