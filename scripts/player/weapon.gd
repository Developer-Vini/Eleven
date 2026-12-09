extends Node3D
@onready var aim = $"../../Aim"

@onready var anim = $GunAnimationPlayer

@onready var camera = $".."

@onready var ray_container = $"../../RayContainer"

@export var damage: int = 5
@export var spread: int = 10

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
		for r in ray_container.get_children():
			var rng = RandomNumberGenerator.new()
			r.target_position.x = rng.randf_range(spread, -spread)
			r.target_position.y = rng.randf_range(spread, -spread)
			if r.is_colliding():
				if r.get_collider().has_method("take_damage"):
					if r.get_collider().health <= 10:
						emit_signal("killed_enemy")
					r.get_collider().take_damage(damage)
		camera.add_trauma(0.2) 

func reload():
	if anim.is_playing():
		return
	anim.play("reload")
	ammo = 2
