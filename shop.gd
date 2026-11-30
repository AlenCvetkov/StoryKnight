extends Node2D

@onready var interaction_area: Area2D = $InteractionArea
@onready var prompt: Label = $Prompt
@onready var shop_menu: Control = $ShopCanvas/ShopMenu

var player_nearby: bool = false

func _ready() -> void:
	interaction_area.body_entered.connect(_on_interaction_area_body_entered)
	interaction_area.body_exited.connect(_on_interaction_area_body_exited)
	prompt.hide()

func _unhandled_input(event: InputEvent) -> void:
	if not player_nearby or shop_menu.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		shop_menu.open_shop()

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		prompt.show()

func _on_interaction_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		prompt.hide()
