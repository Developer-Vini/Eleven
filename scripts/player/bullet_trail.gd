class_name BulletTrail
extends Node3D

@export var trail_mesh: MeshInstance3D
@export var bullet_trail_speed: float
@export var bullet_trail_life_time: float

var max_distance: float = 0.0
var trail_mesh_height: float = 0.0

func _ready() -> void:
	trail_mesh_height = 0.7

	if max_distance == 0.0:
		_start_lifetime_timer()
	
func _process(delta: float) -> void:
	_move_trail(delta)

	if max_distance > 0.0 and _has_reached_max_distance():
		queue_free()

func _start_lifetime_timer():
	await get_tree().create_timer(bullet_trail_life_time).timeout
	queue_free()

func _move_trail(delta: float):
	trail_mesh.position += Vector3.FORWARD * bullet_trail_speed * delta

func _has_reached_max_distance() -> bool:
	var current_distance := global_position.distance_to(trail_mesh.global_position);
	var target_distance := max_distance - (trail_mesh_height * 2)

	return current_distance >= target_distance
