extends Node3D
@onready var aim = $"../Camera3D/Aim"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()

func shoot()-> void:
	if aim.is_colliding():
		if aim.get_collider().has_method("take_damage"):
			aim.get_collider().take_damage(10)
