extends CharacterBody2D

@export var fireball_scene: PackedScene
@export var attack_frame: int = 3 # 4-та сликичка (индекс 0..7)
@export var fall_speed: float = 90.0
@export var rise_speed: float = 90.0

@onready var attack_sight: Area2D = $AttackSight
@onready var fireball_spawn: Marker2D = $FireballSpawn
@onready var attack_timer: Timer = $AttackTimer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground_timer: Timer = $GroundTimer

var player_target: Node2D = null
var lava_crystal: Node = null
var _fired_this_attack: bool = false
var is_falling: bool = false
var is_stunned: bool = false
var hover_y: float
var is_returning: bool = false


func _ready() -> void:
	hover_y = global_position.y
	lava_crystal = get_tree().get_first_node_in_group("boss_crystal")

	if lava_crystal == null:
		push_warning("Не е најден јазол во групата boss_crystal.")

	$Health.died.connect(_on_health_died)
	attack_timer.wait_time = 2.0
	ground_timer.wait_time = 2.0
	ground_timer.one_shot = true
	ground_timer.timeout.connect(_on_ground_timer_timeout)
	attack_timer.timeout.connect(_perform_attack)
	animated_sprite_2d.frame_changed.connect(_on_frame_changed)
	animated_sprite_2d.animation_finished.connect(_on_animated_sprite_2d_animation_finished)


func _on_ground_timer_timeout() -> void:
	if is_stunned and not is_falling and not is_returning:
		is_returning = true
		animated_sprite_2d.play("idle")


func _on_frame_changed() -> void:
	if animated_sprite_2d.animation == "attack" and animated_sprite_2d.frame == attack_frame and not _fired_this_attack:
		_fired_this_attack = true
		_shoot_fireball()


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "attack":
		_fired_this_attack = false
		if not is_falling and not is_stunned and not is_returning:
			animated_sprite_2d.play("idle")


func _on_attack_sight_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# Го паметиме играчот и ако влезе додека боссот е зашеметен.
	player_target = body

	if is_falling or is_stunned or is_returning:
		return

	_perform_attack()
	attack_timer.start()


func _perform_attack() -> void:
	if is_falling or is_stunned or is_returning:
		attack_timer.stop()
		return

	if not is_instance_valid(player_target):
		attack_timer.stop()
		return

	_fired_this_attack = false
	animated_sprite_2d.play("attack")


func _on_attack_sight_body_exited(body: Node2D) -> void:
	if body == player_target:
		player_target = null
		attack_timer.stop()


func _shoot_fireball() -> void:
	if is_falling or is_stunned or is_returning:
		return

	if not is_instance_valid(player_target):
		attack_timer.stop()
		return

	var fireball = fireball_scene.instantiate()
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = fireball_spawn.global_position

	var direction = (player_target.global_position - fireball_spawn.global_position).normalized()
	fireball.set_direction(direction)


func _on_lava_crystal_depleted() -> void:
	if is_stunned:
		return

	is_stunned = true
	is_falling = true
	is_returning = false
	attack_timer.stop()
	ground_timer.stop()
	animated_sprite_2d.play("fall")
	print("Лава каменот е истрошен; сигналот стигна до боссот.")


func _physics_process(delta: float) -> void:
	if is_falling:
		velocity.x = 0.0
		velocity.y += fall_speed * delta

		if animated_sprite_2d.animation != "fall":
			animated_sprite_2d.play("fall")

		move_and_slide()

		if is_on_floor():
			is_falling = false
			velocity = Vector2.ZERO
			animated_sprite_2d.play("ground")
			ground_timer.start()

	elif is_returning:
		velocity.x = 0.0
		velocity.y = -rise_speed
		move_and_slide()

		if global_position.y <= hover_y:
			global_position.y = hover_y
			velocity = Vector2.ZERO
			is_returning = false
			is_stunned = false
			animated_sprite_2d.play("idle")

			if is_instance_valid(lava_crystal) and lava_crystal.has_method("reset_for_next_cycle"):
				lava_crystal.call("reset_for_next_cycle")
			else:
				push_warning("Кристалот не е достапен за ресетирање.")

			if is_instance_valid(player_target):
				_perform_attack()
				attack_timer.start()


func _on_health_died() -> void:
	player_target = null
	attack_timer.stop()
	ground_timer.stop()
	set_physics_process(false)
	attack_sight.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	$AttackSight/CollisionShape2D.set_deferred("disabled", true)
	queue_free()
