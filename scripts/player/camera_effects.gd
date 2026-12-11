class_name CameraEffects
extends Camera3D

@export_category("Look")
@export var mouse_sensitivity: float = 0.005

@export_category("Camera Effects")
@export var normal_fov: float = 90.0
@export var dash_fov: float = 105.0
@export var fov_transition_speed: float = 10.0
@export var dash_fov_transition_speed: float = 35.0
@export var dash_camera_roll: float = 0.06
@export var dash_camera_kick: float = 0.08
@export var dash_camera_transition_speed: float = 22.0
@export var slide_fov = 120.0
@export var camera_slide_pos = 0.5
@export var camera_turn_lag_strength: float = 2.0
@export var camera_turn_lag_max: float = 0.06
@export var camera_turn_lag_recovery: float = 16.0
@export var speed_bob_amplitude: float = 0.035
@export var speed_bob_frequency: float = 13.0
@export var landing_dip_amount: float = 0.3
@export var landing_dip_recovery: float = 9.0
@export var landing_dip_reference_speed: float = 10.0
@export var landing_dip_max_multiplier: float = 1.0
@export var dash_recoil_amount: float = 0.055
@export var dash_recoil_recovery: float = 14.0
@export var camera_tilt_amount: float = 0.5
@export var trauma_reduction_rate: float = 1.0
var trauma = 0
var time = 0.0
@export var noise : FastNoiseLite
@export var noise_speed: float = 50.0
@export var max_x: float = 10
@export var max_y: float = 10
@export var max_z: float = 5

@export var weapon_holder : Node3D
@export var weapon_sway_amount : float = 5
@export var weapon_rotation_amount : float = 1

@onready var player: CharacterBody3D = get_parent().get_parent().get_parent() as CharacterBody3D
@onready var head: Node3D = get_parent() as Node3D
@onready var initial_rotation = self.rotation_degrees as Vector3

var camera_base_position: Vector3
var head_base_position: Vector3
var last_body_yaw: float
var dash_lateral: float = 0.0
var bob_time: float = 0.0
var landing_dip: float = 0.0
var dash_recoil_offset: Vector3 = Vector3.ZERO

var def_weapon_pos : Vector3
var mouse_input : Vector2

var mouse_delta := Vector2.ZERO

var pitch: float = 0.0

func _ready() -> void:
	if Global.sensi != 0:
		mouse_sensitivity = Global.sensi
	if Global.paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_base_position = position
	head_base_position = head.position
	last_body_yaw = player.rotation.y
	def_weapon_pos = weapon_holder.position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_delta += event.relative  # += not =, in case multiple events fire in one frame

func _physics_process(delta: float) -> void:
	player.rotate_y(-mouse_delta.x * mouse_sensitivity)
	
	pitch -= mouse_delta.y * mouse_sensitivity
	pitch = clampf(pitch, deg_to_rad(-90.0), deg_to_rad(90.0))
	head.rotation = Vector3(pitch, 0.0, 0.0)
	
	mouse_delta = Vector2.ZERO
	player.move_and_slide()

func _process(delta: float) -> void:
	if Global.paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	trauma = max(trauma - delta * trauma_reduction_rate, 0.0)
	time += delta
	self.rotation_degrees.x = initial_rotation.x  + max_x * get_shake_intensity() * get_noise_from_seed(0)
	self.rotation_degrees.y = initial_rotation.y  + max_y * get_shake_intensity() * get_noise_from_seed(1)
	self.rotation_degrees.z = initial_rotation.z  + max_z * get_shake_intensity() * get_noise_from_seed(2)
	update_fov(delta)
	update_roll(delta)
	update_turn_lag(delta)
	update_speed_bob(delta)
	update_position(delta)
	cam_tilt(input_dir.x, delta)
	weapon_tilt(input_dir.x, delta)
	weapon_sway(delta)

func on_dash_started(lateral: float, forward: float) -> void:
	dash_lateral = lateral
	dash_recoil_offset = Vector3(-lateral, 0.0, forward) * dash_recoil_amount

func on_slide_started(lateral: float, forward: float) -> void:
	dash_lateral = lateral
	dash_recoil_offset = Vector3(-lateral, 0.0, forward) * dash_recoil_amount


func on_landed(impact_multiplier: float) -> void:
	landing_dip = maxf(landing_dip, landing_dip_amount * impact_multiplier)

func update_fov(delta: float) -> void:
	var target_fov := normal_fov
	var transition_speed := fov_transition_speed
	var target_pos := camera_base_position.y
	if player.is_dashing:
		on_dash_started(1, 1)
		target_fov = dash_fov
		transition_speed = dash_fov_transition_speed
	elif player.is_sliding:
			target_pos = camera_slide_pos
			rotation.z = lerp_angle(rotation.z, deg_to_rad(Input.get_vector("move_left", "move_right", "move_forward", "move_backward").x * 5.0), 5.0 * delta)
			target_fov = clamp(105.0 * (player.velocity.length() / 3.0), normal_fov, slide_fov)
	else:
		target_fov = normal_fov
		target_pos = camera_base_position.y
	fov = lerpf(fov, target_fov, 1.0 - exp(-transition_speed * delta))
	position.y = lerpf(position.y, target_pos, 4 * delta)
	#global_position.y = lerpf(global_position.y, 0, 6.0 * delta)

func update_roll(delta: float) -> void:
	var target_roll := -dash_lateral * dash_camera_roll if player.is_dashing else 0.0
	head.rotation.z = lerpf(head.rotation.z, target_roll, 1.0 - exp(-dash_camera_transition_speed * delta))

func update_turn_lag(delta: float) -> void:
	var yaw_change := wrapf(player.rotation.y - last_body_yaw, -PI, PI)
	last_body_yaw = player.rotation.y
	var target_turn_lag := clampf(-yaw_change * camera_turn_lag_strength, -camera_turn_lag_max, camera_turn_lag_max)
	rotation.y = lerpf(rotation.y, target_turn_lag, 1.0 - exp(-camera_turn_lag_recovery * delta))

func update_speed_bob(delta: float) -> void:
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var speed_ratio := clampf(horizontal_speed / maxf(player.walk_speed, 0.01), 0.0, 1.0)
	bob_time += delta * speed_bob_frequency * speed_ratio
	landing_dip = move_toward(landing_dip, 0.0, landing_dip_recovery * delta)
	head.position.y = head_base_position.y + sin(bob_time) * speed_bob_amplitude * speed_ratio - landing_dip

func update_position(delta: float) -> void:
	dash_recoil_offset = dash_recoil_offset.move_toward(Vector3.ZERO, dash_recoil_recovery * delta)
	var target_position := camera_base_position
	if player.is_dashing: target_position.z -= dash_camera_kick
	position = position.lerp(target_position, 1.0 - exp(-dash_camera_transition_speed * delta))

func cam_tilt(input_x, delta):
	self.rotation.z = lerp(self.rotation.z, -input_x * camera_tilt_amount, 10 * delta)

func weapon_tilt(input_x, delta):
	weapon_holder.rotation.z = lerp(weapon_holder.rotation.z, -input_x * weapon_rotation_amount, 10 * delta)

func weapon_sway(delta):
	mouse_input = lerp(mouse_input, Vector2.ZERO, 10 * delta)
	weapon_holder.rotation.x = lerp(weapon_holder.rotation.x, mouse_input.y * weapon_sway_amount, 10 * delta)
	weapon_holder.rotation.y = lerp(weapon_holder.rotation.y, mouse_input.x * weapon_sway_amount, 10 * delta)

func add_trauma(amount: float):
	trauma = clamp(trauma + amount, 0.0, 1.0)

func get_shake_intensity() -> float:
	return trauma * trauma

func get_noise_from_seed(_seed: int) -> float:
	noise.seed = _seed
	return noise.get_noise_1d(time * noise_speed)
