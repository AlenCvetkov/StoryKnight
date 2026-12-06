extends CharacterBody2D

@export var fireball_scene: PackedScene

@onready var attack_sight: Area2D = $AttackSight
@onready var fireball_spawn: Marker2D = $FireballSpawn
@onready var attack_timer: Timer = $AttackTimer

var player_target: Node2D = null

func _ready() -> void:
	$Health.died.connect(_on_health_died)
	attack_timer.wait_time = 2.0
	attack_timer.timeout.connect(_shoot_fireball)

func _on_attack_sight_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_target = body
		_shoot_fireball()
		attack_timer.start()

func _on_attack_sight_body_exited(body: Node2D) -> void:
	if body == player_target:
		player_target = null
		attack_timer.stop()

func _shoot_fireball() -> void:
	if not is_instance_valid(player_target):
		attack_timer.stop()
		return

	var fireball = fireball_scene.instantiate()
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = fireball_spawn.global_position

	var direction = (player_target.global_position - fireball_spawn.global_position).normalized()
	fireball.set_direction(direction)

func _on_lava_crystal_depleted() -> void:
	print("Лава каменот е истрошен; сигналот стигна до боссот.")

func _on_health_died() -> void:
	player_target = null
	attack_timer.stop()
	set_physics_process(false)
	attack_sight.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	$AttackSight/CollisionShape2D.set_deferred("disabled", true)
	queue_free()
