extends CharacterBody3D

@export_category("Movement")
@export var walk_speed: float = 5.0
@export var ground_acceleration: float = 25.0
@export var air_acceleration: float = 5.0
@export var jump_velocity: float = 4.0
@export var max_jump_count: int = 3

@export_category("Dash")
@export var dash_speed: float = 20.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.7

var jump_count: int = 0
var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO

@export_category("Combat")
@export var health: float = 11
@export var label: Label #trocar pelo sprite do nivel da musica

#signal

signal player_hit

func _physics_process(delta: float) -> void:
	health -= delta
	update_airborne_state(delta)
	handle_jump()
	update_dash_cooldown(delta)
	try_start_dash()
	if process_dash(delta): return
	apply_movement(delta)

	label.text = str(health)

func update_airborne_state(delta: float) -> void:
	if is_on_floor():
		jump_count = max_jump_count
		return
	velocity += get_gravity() * delta


func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and jump_count > 0:
		velocity.y = jump_velocity
		jump_count -= 1

func update_dash_cooldown(delta: float) -> void:
	if dash_cooldown_timer > 0.0: dash_cooldown_timer -= (delta / 2)

func try_start_dash() -> void:
	if Input.is_action_just_pressed("dash") and not is_dashing: start_dash()

func process_dash(delta: float) -> bool:
	if not is_dashing: return false
	dash_timer -= delta
	velocity.x = dash_direction.x * dash_speed
	velocity.z = dash_direction.z * dash_speed
	if dash_timer <= 0.0: is_dashing = false
	move_and_slide()
	return true

func apply_movement(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var acceleration := ground_acceleration if is_on_floor() else air_acceleration
	var target_velocity := direction * walk_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	move_and_slide()

func start_dash() -> void:
	if dash_cooldown_timer > 0.0: return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	dash_direction = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if dash_direction == Vector3.ZERO: dash_direction = -transform.basis.z.normalized()
	velocity.x = 0.0
	velocity.z = 0.0
	is_dashing = true
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown

func take_damage(amount: float):
	emit_signal("player_hit")
	health -= amount
	if health <= 0:
		print("Player has died.")
		# game over signal

func _on_weapon_holder_killed_enemy() -> void:
	health = clamp(health + 1, 0, 11)
