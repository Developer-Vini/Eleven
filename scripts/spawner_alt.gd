extends Node3D

@export var enemies: Array[PackedScene] = []
@export var spawns: Array[Node3D] = []

@onready var player = $"../Player"

@onready var spawn_cooldown_timer = $SpawnCooldown

@export var base_interval := 0.7      
@export var max_extra := 3.0

@export var player_path: NodePath
@export var how_many_enemies = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await Global.tut_done
	spawn_cooldown_timer.start(0.5)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func calc_timer() -> float:
	var ratio = 1.0 - (player.health / 11)  # 0 = full health, 1 = low health
	return base_interval + ratio * max_extra

func _on_spawn_cooldown_timeout() -> void:
	if how_many_enemies < 3:
		spawn_enemy()
		spawn_cooldown_timer.start(calc_timer())
	else:
		Global.killed_3.emit()

func spawn_enemy() -> void:
	how_many_enemies += 1
	var random_enemy = randi_range(0, enemies.size() - 1)
	var enemy_to_spawn = enemies[random_enemy]
	var enemy_instance = enemy_to_spawn.instantiate()
	var random_spawn = randi_range(0, spawns.size() - 1)
	var pos_to_spawn = spawns[random_spawn].position
	
	enemy_instance.player_path = player_path
	
	get_parent().add_child(enemy_instance)
	enemy_instance.global_transform.origin = pos_to_spawn
	
func is_spawn_pos_free(pos: Vector3, shape: Shape3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(Basis.IDENTITY, pos)
	q.collision_mask = 1
	if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
		return false

	# fallback
	var point_q := PhysicsPointQueryParameters3D.new()
	point_q.position = pos
	point_q.collision_mask = 1
	return get_world_3d().direct_space_state.intersect_point(point_q, 1).is_empty()   
