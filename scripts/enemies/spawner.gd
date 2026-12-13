extends Node3D

@export_category("Spawn values")
@export var start_credits = 30
@export var credits_per_second = 3
@export var spawns: Array[Node3D] = []
@export var max_enemies: int = Global.player_level*2
var next_enemy: PackedScene = null
var credits = 0

@export_category("References")
@export var enemies_pool: Dictionary[ PackedScene, int] = {} #Enemy scene and enemy cost
@onready var player = $"../../Player" # n é melhor colocar isso como packed scene? R: n pq ele usa os valores que estão na cena atual, como o health
@export var player_path: NodePath

var all_enemies: Array[CharacterBody3D] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#credits = start_credits
	pick_next_enemy()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	credits += credits_per_second * delta

	if "supports/" in next_enemy.resource_path and get_tree().get_nodes_in_group("enemies").size() <= 1:
			pick_next_enemy()
			return
			
	if next_enemy != null:
		var cost = enemies_pool[next_enemy]
		
		if credits >= cost and get_tree().get_nodes_in_group("enemies").size() < max_enemies:
			spawn_enemy(next_enemy)
			credits -= cost
			pick_next_enemy()

func pick_next_enemy():
	next_enemy = enemies_pool.keys().pick_random()

func spawn_enemy(enemy_to_spawn) -> void:
	var enemy_instance = enemy_to_spawn.instantiate()
	var random_spawn = randi_range(0, spawns.size() - 1)
	var pos_to_spawn = spawns[random_spawn].position
	

	enemy_instance.player_path = player_path
	
	get_parent().add_child(enemy_instance)
	enemy_instance.global_transform.origin = pos_to_spawn
	all_enemies.append(enemy_instance)

	enemy_instance.tree_exiting.connect(func(): all_enemies.erase(enemy_instance),CONNECT_ONE_SHOT)
