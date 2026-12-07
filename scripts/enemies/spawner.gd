extends Node3D

@export var enemies: Array[PackedScene] = []

@onready var player = $"../../Player"

@onready var spawn_cooldown_timer = $SpawnCooldown

@export var base_interval := 0.7      
@export var max_extra := 3.0

@export var player_path: NodePath

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_cooldown_timer.start(1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func calc_timer() -> float:
	var ratio = 1.0 - (player.health / 11)  # 0 = vida cheia, 1 = vida mínima
	return base_interval + ratio * max_extra

func _on_spawn_cooldown_timeout() -> void:
	spawn_enemy()
	spawn_cooldown_timer.start(calc_timer())

func spawn_enemy() -> void:
	var random_enemy = randf_range(0, enemies.size())
	var enemy_to_spawn = enemies[random_enemy]
	var enemy_instance = enemy_to_spawn.instantiate()
	var spawn_angle = randf_range(0, TAU)
	var dir = Vector3(cos(spawn_angle), 0, sin(spawn_angle))

	var spawn_distance = 30.0
	var spawn_position = player.global_transform.origin + dir * spawn_distance
	enemy_instance.player_path = player_path
	get_parent().add_child(enemy_instance)
	
	enemy_instance.global_transform.origin = spawn_position
	
