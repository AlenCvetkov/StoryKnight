extends CharacterBody2D

const SWING_SOUND := preload("res://sounds/sword_swing.wav")

@export var speed: float = 180.0
@export var acceleration: float = 1500.0
@export var deceleration: float = 1900.0
@export var jump_velocity: float = -400.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
@export_range(0.1, 1.0, 0.05) var jump_cut_multiplier: float = 0.55
var is_attacking: bool = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox

var hitbox_offset: Vector2
var spaw_position: Vector2 
var _coyote_time_left: float = 0.0
var _jump_buffer_left: float = 0.0

func _ready() -> void:
	hitbox_offset = hitbox.position
	spaw_position = global_position
	$Health.died.connect(_on_player_died)
	if GameState.armor_upgrade_purchased:
		activate_armor_effect()

func set_checkpoint(checkpoint_position: Vector2) -> void:
	spaw_position = checkpoint_position

func _physics_process(delta):
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()
	
	if not is_attacking:
		process_movement(delta)
		process_animation()
	else:
		if not is_on_floor():
			velocity.y += gravity * delta
		var attack_dir = -1 if animated_sprite.flip_h else 1
		velocity.x = attack_dir * (speed * 0.2)
		
	_update_hitbox_offset()
	move_and_slide()

func process_movement(delta):
	if is_on_floor():
		_coyote_time_left = coyote_time
	else:
		velocity.y += gravity * delta
		_coyote_time_left = maxf(_coyote_time_left - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)

	if _jump_buffer_left > 0.0 and _coyote_time_left > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_left = 0.0
		_coyote_time_left = 0.0
	elif Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	var direction = Input.get_axis("left", "right")
	var target_speed: float = direction * speed
	var speed_change: float = acceleration if direction != 0.0 else deceleration
	velocity.x = move_toward(velocity.x, target_speed, speed_change * delta)

func process_animation():
	var direction = Input.get_axis("left", "right")
	if velocity.y < 0.0 and (not is_on_floor() or Input.is_action_just_pressed("jump")):
		if animated_sprite.animation != &"jump_start":
			animated_sprite.play("jump_start")
		return
	if not is_on_floor():
		var air_animation: StringName = &"jump_fall"
		if animated_sprite.animation != air_animation:
			animated_sprite.play(air_animation)
		return
	
	if absf(velocity.x) > 8.0:
		animated_sprite.play("run")
		animated_sprite.flip_h = velocity.x < 0.0
	else:
		var idle_animation: StringName = &"idle"
		if GameState.armor_upgrade_purchased and animated_sprite.sprite_frames.has_animation(&"effect_idle"):
			idle_animation = &"effect_idle"
		if animated_sprite.animation != idle_animation:
			animated_sprite.play(idle_animation)

func activate_armor_effect() -> void:
	# Keep the armor visible during run, jump, and attack animations.
	animated_sprite.modulate = Color(0.78, 0.9, 1.0, 1.0)
	if is_on_floor() and not is_attacking and Input.get_axis("left", "right") == 0.0:
		if animated_sprite.sprite_frames.has_animation(&"effect_idle"):
			animated_sprite.play(&"effect_idle")

func _update_hitbox_offset() -> void:
	var x := hitbox_offset.x
	var y := hitbox_offset.y
	
	if animated_sprite.flip_h:
		hitbox.position = Vector2(x-20, y)
	else:
		hitbox.position = Vector2(x, y)

func attack() -> void:
	is_attacking = true
	var attack_animations: Array[StringName]
	if GameState.damage_upgrade_purchased:
		attack_animations = [&"effect_attack1", &"effect_attack2"]
	else:
		attack_animations = [&"attack", &"attack2"]
	var chosen_attack: StringName = attack_animations.pick_random()

	if not animated_sprite.sprite_frames.has_animation(chosen_attack):
		push_error("Не постои анимацијата: " + String(chosen_attack))
		is_attacking = false
		return

	animated_sprite.play(chosen_attack)
	$SwingSound.play()
	

	await get_tree().create_timer(0.1).timeout
	

	var overlapping_bodies = hitbox.get_overlapping_bodies()
	for body in overlapping_bodies:
		if body.is_in_group("enemy_monster"):
			var enemy_health = body.get_node_or_null("Health")
			if enemy_health != null:
				if body.has_method("apply_knockback"):
					body.call("apply_knockback", global_position)
				enemy_health.take_damage(25 + GameState.damage_bonus)
			
		if body.is_in_group("boss_crystal"):
			if body.has_method("take_hit"):
				body.take_hit()


	await animated_sprite.animation_finished
	is_attacking = false
	
func _on_player_died() -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO
	
	animated_sprite.play("dead")
	await animated_sprite.animation_finished
	
	global_position = spaw_position
	_coyote_time_left = 0.0
	_jump_buffer_left = 0.0
	var player_health = $Health
	player_health.current_health = player_health.max_health
	player_health.health_changed.emit(player_health.current_health)
	
	animated_sprite.play("idle")
	set_physics_process(true)
	
	
