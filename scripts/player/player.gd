extends CharacterBody3D

@export_category("Movement")
@export var walk_speed: float = 1.0
@export var ground_acceleration: float = 1.0
@export var air_acceleration: float = 1.0
@export var jump_velocity: float = 4.0
@export var max_jump_count: int = 3
var jump_count: int = 0

@export_category("Dash")
@export var dash_speed: float = 20.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.7
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var is_dashing: bool = false
var dash_timer: float = 0.0
var o:= 3
var p:= 0
@export_category("Slide")
@export var slide_speed: float = 20.0
@export var slide_deceleration: float = 10
@export var slope_speed_multiplier: float = 1.4
#@export var slide_duration: float = 0.2
var current_slide_speed: float = 0.0
var slide_direction : Vector3 = Vector3.ZERO
var is_sliding: bool = false

@export_category("Combat")
@export var health: float = 11.0
@export var audio_sfx: AudioStreamPlayer2D
@export var label: Label #trocar pelo sprite do nivel da musica

var time_alive = 0
var enemies_killed = 0

var score

#signal

@export var gameover_screen: Control
@export var pause_screen: Control
@export var score_label: Label
signal player_hit

func _physics_process(delta: float) -> void:
	$SpringArm3D/CameraHolder/Camera3D/HandHolder/AnimatedSprite3D.frame = floor(health)
	$SpringArm3D/CameraHolder/Camera3D/HandHolder/AnimatedSprite3D2.frame = floor(Global.player_level-2)
	if enemies_killed-p > o:
		o += 3
		Global.player_level += 1
		p+=enemies_killed
	if Global.paused:
		return
	if str(get_parent().get_parent().name)[0] == "w":
		time_alive += delta
		health -= (delta /3.0)
	if Input.is_action_just_pressed("ui_cancel"):
		pause_screen.visible = !pause_screen.visible
		Global.paused = !Global.paused
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_tree().paused = !get_tree().paused
	if (health <= 0 or position.y < -20) and Global.tut_done:
		score = time_alive * enemies_killed
		gameover_screen.visible = true
		score_label.text = "score: " + str(int(score))
		Global.paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().paused = true
	update_airborne_state(delta)
	handle_jump()
	update_dash_cooldown(delta)
	try_start_dash()
	try_start_slide()
	if process_dash(delta): return
	if process_slide(delta): return
	apply_movement(delta)

	

	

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

func try_start_slide() -> void:
	if Input.is_action_just_pressed("slide") and not is_sliding and is_on_floor(): start_slide() 

func process_dash(delta: float) -> bool:
	if not is_dashing: return false
	dash_timer -= delta
	velocity.x =+ dash_direction.x * dash_speed
	velocity.z =+ dash_direction.z * dash_speed
	if dash_timer <= 0.0: is_dashing = false
	move_and_slide()
	return true

func process_slide(delta: float) -> bool:
	if not is_sliding: return false
	if velocity.length() <= 3 :is_sliding = false; return false
	if not Input.is_action_pressed("slide"):
		is_sliding = false
		return false
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward").normalized()
	if input_dir != Vector2.ZERO:
		var steer := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
		slide_direction = slide_direction.lerp(steer, 4.0 * delta).normalized()
	current_slide_speed = clamp(current_slide_speed - slide_deceleration * delta, 3, current_slide_speed)
	velocity.x =+ slide_direction.x * current_slide_speed
	velocity.z =+ slide_direction.z * current_slide_speed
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

func start_slide() -> void:
	if velocity.length() < 3.0: return
	current_slide_speed = maxf(velocity.length(), slide_speed)
	slide_direction = velocity.normalized()
	is_sliding = true

func take_damage(amount: float):
	emit_signal("player_hit")
	audio_sfx.play()
	health -= amount

func _on_weapon_holder_killed_enemy() -> void:
	enemies_killed += 1
	health += 1.0
	health = clampf(health, 0, 11)


func _on_audio_stream_player_2d_finished() -> void:
	$AudioStreamPlayer2D.play()
	pass # Replace with function body.
