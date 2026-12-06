extends Node3D
@onready var aim = $"../Aim"

@onready var anim = $GunAnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("shoot"):
		shoot()

func shoot()-> void:
	if !anim.is_playing():
		anim.play("shoot")
		if aim.is_colliding():
			if aim.get_collider().has_method("take_damage"):
				aim.get_collider().take_damage(10)
