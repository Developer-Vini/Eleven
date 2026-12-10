extends Node3D

@export var SPEED = 30

var direction = Vector3.ZERO

@export var anim: AnimationPlayer

@onready var sprite = $Sprite3D
@onready var collision_shape = $Area3D/CollisionShape3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direction * SPEED * delta
	anim.play("spin")


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()
