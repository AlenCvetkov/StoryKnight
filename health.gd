
extends Node

signal health_changed(current_health)
signal died

@export var max_health: int = 100
var current_health: int
var armor: int = 0

@onready var animated_sprite_2d: AnimatedSprite2D = $"../AnimatedSprite2D"

func _ready() -> void:
	if get_parent().is_in_group("player"):
		armor = GameState.armor_bonus
	current_health = max_health

func take_damage(amount: int) -> void:
	if current_health <= 0 or amount <= 0:
		return
	var final_damage: int = maxi(amount - armor, 1)
	current_health = max(current_health - final_damage, 0)
	health_changed.emit(current_health)
	if current_health == 0:
		die()

func heal(amount: int) -> int:
	if current_health <= 0 or amount <= 0:
		return 0
	var old_health: int = current_health
	current_health = mini(current_health + amount, max_health)
	var restored: int = current_health - old_health
	if restored > 0:
		health_changed.emit(current_health)
	return restored

func die() -> void:
	died.emit()
	if animated_sprite_2d.sprite_frames.has_animation("die"):
		animated_sprite_2d.play("die")
