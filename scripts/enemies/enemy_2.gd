extends CharacterBody3D

var player = null

@export var speed = 2.0

@export var health = 10

@export var player_path: NodePath
@export var step_out_delay: float = 0.25

@export var blood_effect: GPUParticles3D

@export var death_effect: PackedScene

@export var bullet_pos: Marker3D

var sight_timer: float = 0.0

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
	randomize()

func _physics_process(delta: float):
	raycast.target_position = (player.global_position - bullet_pos.global_position)

	if _player_is_seen():
		sight_timer += delta
	else:
		sight_timer = 0.0

	if sight_timer < step_out_delay:
		
		anim.play("idle")
		nav_agent.set_target_position(player.global_transform.origin)
		var next_position = nav_agent.get_next_path_position()
		var dir = (next_position - global_transform.origin).normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		velocity.x = 0
		velocity.z = 0

	if not is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()

func take_damage(amount: float) -> void:
	blood_effect.restart()
	blood_effect.emitting = true
	health -= amount
	if health <= 0:
		var effect_instance = death_effect.instantiate()
		effect_instance.emitting = true
		effect_instance.amount = 240
		effect_instance.global_position = global_position
		self.get_parent().add_child(effect_instance)
		queue_free()

func attack(target):
	is_shooting = true
	anim.play("attack")
	await anim.animation_finished
	instance_bullet = bullet.instantiate()
	instance_bullet.position = bullet_pos.global_transform.origin
	instance_bullet.direction = (player.global_position - bullet_pos.global_position).normalized()
	get_parent().add_child(instance_bullet)
	anim.play("RESET")
	is_shooting = false


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player and velocity.length() > 0:
		player_in_area = true
		shooter_timer.start(1)

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		player_in_area = false
		shooter_timer.stop()

func _on_shooter_timer_timeout() -> void:
	attack(player)

func _player_is_seen() -> bool:
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		if collider == player and player_in_area:
			return true
		else:
			return false
	else:
		return false
