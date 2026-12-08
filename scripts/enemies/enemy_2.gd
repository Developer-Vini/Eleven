extends CharacterBody3D

var player = null

@export var speed = 2.0

@export var health = 10

@export var player_path: NodePath

@onready var sight_range = $Area3D/SightRange

@onready var nav_agent = $NavigationAgent3D

@onready var anim = $AnimationPlayer

@onready var shooter_timer = $ShooterTimer

@onready var raycast = $RayCast3D

var is_shooting = false

var player_in_area = false

var player_is_on_sight

var bullet = load("res://scenes/enemies/bullet.tscn")
var instance_bullet = null

func _ready() -> void:
	player = get_node(player_path)

func _physics_process(delta: float):
	raycast.target_position = (player.global_position - global_position).normalized()
	player_is_on_sight = _player_is_seen()
	velocity += get_gravity() * delta
	if not is_shooting and not player_is_on_sight:
		velocity.x = 0
		velocity.y = 0
		nav_agent.set_target_position(player.global_transform.origin)
		var next_position = nav_agent.get_next_path_position()
		velocity = (next_position - global_transform.origin).normalized() * speed
		move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()

func attack(target):
	is_shooting = true
	anim.play("attack")
	await anim.animation_finished
	instance_bullet = bullet.instantiate()
	instance_bullet.position = global_transform.origin
	instance_bullet.direction = (player.global_position - global_position).normalized()
	get_parent().add_child(instance_bullet)
	is_shooting = false


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		player_in_area = true
		shooter_timer.start()

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		player_in_area = false
		shooter_timer.stop()

func _on_shooter_timer_timeout() -> void:
	attack(player)

func _player_is_seen() -> bool:
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		return collider == player and player_in_area
	else:
		return false
