extends Node3D

@onready var anim = $GunAnimationPlayer

@onready var camera = $".."

@onready var ray_container = $"../../RayContainer"

@export var damage: float = 5
@export var spread: int = 50
@export var gun_muzzle = Marker3D

@export var bullet_trail_prefab: PackedScene


var ammo = 2

signal killed_enemy

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	for r in ray_container.get_children():
		var rng = RandomNumberGenerator.new()
		r.target_position.x = rng.randf_range(spread, -spread)
		r.target_position.y = rng.randf_range(spread, -spread)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()
	if ammo <= 0:
		reload()

func shoot()-> void:
	if Global.first_shot == false:
		Global.first_shot = true
		Global.first_shot_fired.emit()
	if !anim.is_playing():
		anim.play("shoot")
		ammo -= 1
		var rng = RandomNumberGenerator.new()
		rng.randomize()

		for r in ray_container.get_children():
			r.target_position = Vector3(
				rng.randf_range(-spread, spread),
				rng.randf_range(-spread, spread),
				-100.0
			)
			r.force_raycast_update()

			var bullet_trail: BulletTrail = bullet_trail_prefab.instantiate()
			var target_point: Vector3

			if r.is_colliding():
				target_point = r.get_collision_point()
				if r.get_collider().has_method("take_damage"):
					if r.get_collider().health <= damage:
						emit_signal("killed_enemy")
					r.get_collider().take_damage(damage)
			else:
				target_point = r.to_global(r.target_position)

			bullet_trail.max_distance = r.global_position.distance_to(target_point)

			get_tree().current_scene.add_child(bullet_trail)
			bullet_trail.global_position = gun_muzzle.global_position
			bullet_trail.look_at(target_point)

		camera.add_trauma(0.2)

func reload():
	if anim.is_playing():
		return
	anim.play("reload")
	ammo = 2
