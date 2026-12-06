extends CharacterBody2D

const COIN_PICKUP_SCENE: PackedScene = preload("res://GdTscn/coin.tscn")

@export var speed: float = 100.0
@export var acceleration: float = 850.0
@export var deceleration: float = 1200.0
@export var drops_coin: bool = false
@export var gravity: float = 980.0

var target_player: Node2D = null

func _ready() -> void:
	$Health.died.connect(_on_health_died)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var target_speed_x := 0.0
	var speed_change := deceleration
	if target_player != null and is_instance_valid(target_player):
		var direction = global_position.direction_to(target_player.global_position).x
		target_speed_x = direction * speed
		speed_change = acceleration
		if direction != 0:
			$AnimatedSprite2D.flip_h = direction < 0
	velocity.x = move_toward(velocity.x, target_speed_x, speed_change * delta)

	move_and_slide()

func _on_sight_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target_player = body

func _on_sight_body_exited(body: Node2D) -> void:
	if body == target_player:
		target_player = null

func _on_health_died() -> void:
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	await $AnimatedSprite2D.animation_finished
	_drop_reward_coin()
	queue_free()

func _drop_reward_coin() -> void:
	if not drops_coin:
		return
	var reward_coin := COIN_PICKUP_SCENE.instantiate() as Node2D
	reward_coin.name = name + "_RewardCoin"
	_keep_one_coin_pickup(reward_coin)
	get_parent().add_child(reward_coin)
	reward_coin.global_position = global_position

func _keep_one_coin_pickup(reward_coin: Node2D) -> void:
	for child in reward_coin.get_children():
		if child is Area2D and child.name != "coin1":
			reward_coin.remove_child(child)
			child.free()
