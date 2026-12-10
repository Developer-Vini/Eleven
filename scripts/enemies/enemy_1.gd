extends CharacterBody3D

var player = null

@export var speed = 2.0

@export var health = 10

@export var player_path: NodePath

@onready var attack_collider = $Area3D/AttackCollider

@onready var nav_agent = $NavigationAgent3D

@onready var anim = $AnimationPlayer

@export var blood_effect: GPUParticles3D

@export var death_effect: PackedScene

var is_attacking = false

var player_in_range = false

func _ready() -> void:
	player = get_node(player_path)

func _physics_process(delta: float):
	velocity += get_gravity() * delta
	if player_in_range and not is_attacking:
		attack(player)
	if not is_attacking and not player_in_range:
		velocity = Vector3.ZERO
		nav_agent.set_target_position(player.global_position + (player.velocity * 0.5))
		var next_position = nav_agent.get_next_path_position()
		velocity = (next_position - global_transform.origin).normalized() * speed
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
	
	is_attacking = true
	anim.play("attack")
	await anim.animation_finished
	if player_in_range:
		target.take_damage(1)
	is_attacking = false


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		player_in_range = true

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		player_in_range = false
