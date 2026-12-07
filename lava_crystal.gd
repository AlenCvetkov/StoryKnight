extends StaticBody2D

signal depleted

@export_range(1, 20, 1) var hits_to_break: int = 5

@onready var crystal_sprite: Sprite2D = $Sprite2D

var hits_left: int


func _ready() -> void:
	hits_left = hits_to_break


func take_hit() -> void:
	if hits_left <= 0:
		return

	hits_left -= 1

	var brightness := 0.35 + 0.65 * float(hits_left) / float(hits_to_break)
	crystal_sprite.self_modulate = Color(brightness, brightness, brightness, 1.0)

	if hits_left == 0:
		depleted.emit()
		print("Каменот ја изгуби светлината")


func reset_for_next_cycle() -> void:
	hits_left = hits_to_break
	crystal_sprite.self_modulate = Color.WHITE
	print("Каменот е повторно активен.")
