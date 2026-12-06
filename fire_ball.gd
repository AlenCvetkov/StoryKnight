extends Area2D

@export var speed: float = 350.0
@export var damage: int = 15
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var is_splashing: bool = false

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	
func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if is_splashing:
		return

	if body.is_in_group("player"):
		var health = body.get_node_or_null("Health")

		if body.has_method("take_damage"):
			body.call("take_damage", damage)
		elif health != null and health.has_method("take_damage"):
			health.call("take_damage", damage)
	elif not body.is_in_group("terrain"):
		return

	is_splashing = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)

	animated_sprite_2d.play("splash")
	await animated_sprite_2d.animation_finished
	queue_free()

		
