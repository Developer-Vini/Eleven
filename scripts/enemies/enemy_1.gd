extends CharacterBody3D

var player = null

@export var speed = 2.0

@export var health = 10

@export var player_path: NodePath

@export var leaping_speed: float = 20
@export var leaping_duration: float = 0.5  
@export var leaping_cooldown: float = 1
var leaping_cooldown_timer: float = 0
var leaping_timer: float = 0
var is_leaping = false
var leap_dir: Vector3 = Vector3.ZERO

@onready var sight_collider = $Area3D/SightCollider

@onready var damage_collider = $Area3D2/AttackCollider

@onready var nav_agent = $NavigationAgent3D

@onready var anim = $AnimationPlayer

@export var blood_effect: GPUParticles3D

@export var death_effect: PackedScene

var is_attacking = false

var player_in_sight = false

var player_in_attack_range = false


func _ready() -> void:
	player = get_node(player_path)

func _physics_process(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_leaping:
		velocity.x = leap_dir.x * leaping_speed
		velocity.z = leap_dir.z * leaping_speed
		
		leaping_timer -= delta
		if leaping_timer <= 0.0:
			is_leaping = false
			is_attacking = false
			velocity.x = 0
			velocity.z = 0
			if player_in_attack_range:
				player.take_damage(1)
			leaping_cooldown_timer = leaping_cooldown
			
	else:
		leaping_cooldown_timer -= delta
		
		if player_in_sight and not is_attacking and leaping_cooldown_timer <= 0:
			attack(player, delta)
			
		elif not is_attacking and not player_in_sight:
			nav_agent.set_target_position(player.global_position + (player.velocity * 0.5))
			var next_position = nav_agent.get_next_path_position()
			var dir = (next_position - global_transform.origin).normalized()
			
			velocity.x = dir.x * speed
			velocity.z = dir.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)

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

func attack(target, delta):
	is_attacking = true
	anim.play("attack")
	await anim.animation_finished
	
	if not is_inside_tree():
		return
		
	leap_dir = global_position.direction_to(target.global_position)
	leap_dir.y = 0
	leap_dir = leap_dir.normalized()
	
	leaping_timer = leaping_duration
	is_leaping = true


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		player_in_sight = true

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		player_in_sight = false

func _on_area_3d_2_body_entered(body: Node3D) -> void:
	if body == player:
		player_in_attack_range = true


func _on_area_3d_2_body_exited(body: Node3D) -> void:
	if body == player:
		player_in_attack_range = false
