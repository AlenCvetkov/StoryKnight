extends Area2D

@export var destination_path: NodePath

var _busy := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _busy or GameState.door_transition_cooldown or not body.is_in_group("player"):
		return

	if not GameState.door_unlocked:
		if not GameState.has_golden_key:
			GameState.show_message("Вратата е заклучена. Најди го златниот клуч.")
			return

		GameState.has_golden_key = false
		GameState.door_unlocked = true
		GameState.show_message("Го употреби златниот клуч!")

	var destination := get_node_or_null(destination_path) as Area2D
	if destination == null:
		push_error("Не е поставена дестинација за вратата: " + name)
		return

	var exit_point := destination.get_node_or_null("ExitPoint") as Marker2D
	if exit_point == null:
		push_error("Не е најден ExitPoint кај дестинациската врата: " + destination.name)
		return

	_busy = true
	GameState.door_transition_cooldown = true
	if body is CharacterBody2D:
		body.velocity = Vector2.ZERO
	body.global_position = exit_point.global_position
	if body.has_method("set_checkpoint"):
		body.call("set_checkpoint", exit_point.global_position)
	var entered_combat_zone: bool = destination.name == "DoorB"
	if entered_combat_zone:
		GameState.show_message("Контролна точка: борбена зона!")
	else:
		GameState.show_message("Се врати во првата зона.")
	GameState.switch_level_music(entered_combat_zone)
	await get_tree().create_timer(0.45, true).timeout
	GameState.door_transition_cooldown = false
	_busy = false
