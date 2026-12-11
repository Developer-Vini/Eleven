extends CharacterBody3D

@export var health = 10

@export var blood_effect: GPUParticles3D

@export var death_effect: PackedScene

var player_path: NodePath

var choosen_enemy

var default_health = 0

var all_enemies : Array = []

func _ready() -> void:
	all_enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in all_enemies:
		# prevents the enemy to target itself and others statues
		if enemy.has_method("choose_enemy"):
			all_enemies.erase(enemy)
		if enemy.health > 300:
			all_enemies.erase(enemy)
	if all_enemies.size() > 0:
		choose_enemy()

func _physics_process(delta: float):
	if not is_on_floor():
		velocity += get_gravity() * delta
	choosen_enemy.health = 999

	if not is_instance_valid(choosen_enemy):
		choose_enemy()

	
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
		#Reset choosen enemy stats
		choosen_enemy.health = default_health
		choosen_enemy.get_node("Sprite3D").modulate = Color.WHITE
		choosen_enemy.get_node("GPUParticles3D").visible = true
		self.get_parent().add_child(effect_instance)
		queue_free()

func choose_enemy():
	var random_enemy = randi_range(0, all_enemies.size() - 1)
	choosen_enemy = all_enemies[random_enemy]
	default_health = choosen_enemy.health
	choosen_enemy.get_node("Sprite3D").modulate = Color.YELLOW
	choosen_enemy.get_node("GPUParticles3D").visible = false
