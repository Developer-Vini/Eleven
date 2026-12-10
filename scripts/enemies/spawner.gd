extends Node3D

@export var enemies: Array[PackedScene] = []
@export var spawns: Array[Node3D] = []

@export var max_enemies: int = 15

@onready var player = $"../../Player" # n é melhor colocar isso como packed scene? R: n pq ele usa os valores que estão na cena atual, como o health

@onready var spawn_cooldown_timer = $SpawnCooldown

@export var base_interval := 0.7      
@export var max_extra := 3.0

@export var player_path: NodePath

var all_enemies: Array[CharacterBody3D] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_cooldown_timer.start(1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func calc_timer() -> float:
	var ratio = clampf(player.health / 11.0, 0.0, 1.0)  # 0 = low health, 1 = full health
	return base_interval + ratio * max_extra

func _on_spawn_cooldown_timeout() -> void:
	spawn_enemy()
	spawn_cooldown_timer.start(calc_timer())

func spawn_enemy() -> void:
	if all_enemies.size() >= max_enemies:
		return
	var random_enemy = randi_range(0, enemies.size() - 1)
	var enemy_to_spawn = enemies[random_enemy]
	if enemy_to_spawn == enemies[3] and all_enemies.size() < 1: #the support enemy
		return
	var enemy_instance = enemy_to_spawn.instantiate()
	var random_spawn = randi_range(0, spawns.size() - 1)
	var pos_to_spawn = spawns[random_spawn].position
	

	enemy_instance.player_path = player_path
	
	get_parent().add_child(enemy_instance)
	enemy_instance.global_transform.origin = pos_to_spawn
	all_enemies.append(enemy_instance)

	enemy_instance.tree_exiting.connect(func(): all_enemies.erase(enemy_instance),CONNECT_ONE_SHOT)
	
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
