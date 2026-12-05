extends Control

const HEALTH_20_COST: int = 2
const HEALTH_50_COST: int = 4
const DAMAGE_UPGRADE_COST: int = 5
const ARMOR_UPGRADE_COST: int = 5

@onready var coins_label: Label = $CenterContainer/PanelContainer/VBoxContainer/CoinsLabel
@onready var message_label: Label = $CenterContainer/PanelContainer/VBoxContainer/MessageLabel
@onready var health_20_button: Button = $CenterContainer/PanelContainer/VBoxContainer/Health20Button
@onready var health_50_button: Button = $CenterContainer/PanelContainer/VBoxContainer/Health50Button
@onready var damage_button: Button = $CenterContainer/PanelContainer/VBoxContainer/DamageButton
@onready var armor_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ArmorButton
@onready var close_button: Button = $CenterContainer/PanelContainer/VBoxContainer/CloseButton

var player_health: Node = null
var pause_button: BaseButton = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	health_20_button.pressed.connect(_on_health_20_pressed)
	health_50_button.pressed.connect(_on_health_50_pressed)
	damage_button.pressed.connect(_on_damage_pressed)
	armor_button.pressed.connect(_on_armor_pressed)
	close_button.pressed.connect(close_shop)
	GameState.coins_changed.connect(_on_coins_changed)
	hide()
	call_deferred("_cache_scene_nodes")
	_refresh_ui()

func _cache_scene_nodes() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player_health = player.get_node_or_null("Health")
	var current_scene := get_tree().current_scene
	if current_scene != null:
		pause_button = current_scene.get_node_or_null("CanvasLayer/PauseButton")

func open_shop() -> void:
	_cache_scene_nodes()
	message_label.text = "Choose an upgrade."
	_refresh_ui()
	show()
	if pause_button != null:
		pause_button.hide()
	get_tree().paused = true

func close_shop() -> void:
	get_tree().paused = false
	hide()
	if pause_button != null:
		pause_button.show()

func _on_health_20_pressed() -> void:
	_buy_health(20, HEALTH_20_COST)

func _on_health_50_pressed() -> void:
	_buy_health(50, HEALTH_50_COST)

func _buy_health(amount: int, cost: int) -> void:
	if player_health == null:
		message_label.text = "Player health could not be found."
		return
	if int(player_health.get("current_health")) >= int(player_health.get("max_health")):
		message_label.text = "Your health is already full."
		return
	if not GameState.spend_coins(cost):
		message_label.text = "Not enough coins."
		return
	var restored: int = player_health.call("heal", amount)
	message_label.text = "Restored %d health." % restored

func _on_damage_pressed() -> void:
	if GameState.damage_upgrade_purchased:
		message_label.text = "Damage upgrade already purchased."
		return
	if not GameState.spend_coins(DAMAGE_UPGRADE_COST):
		message_label.text = "Not enough coins."
		return
	GameState.damage_bonus += 10
	GameState.damage_upgrade_purchased = true
	message_label.text = "Damage +10. Powered attacks unlocked."
	_refresh_ui()

func _on_armor_pressed() -> void:
	if GameState.armor_upgrade_purchased:
		message_label.text = "Armor upgrade already purchased."
		return
	if not GameState.spend_coins(ARMOR_UPGRADE_COST):
		message_label.text = "Not enough coins."
		return
	GameState.armor_bonus += 2
	if player_health != null:
		player_health.set("armor", GameState.armor_bonus)
	GameState.armor_upgrade_purchased = true
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("activate_armor_effect"):
		player.call("activate_armor_effect")
	message_label.text = "Armor now blocks 2 damage per hit."
	_refresh_ui()

func _on_coins_changed(_amount: int) -> void:
	_refresh_ui()

func _refresh_ui() -> void:
	coins_label.text = "Coins: %d" % GameState.coins
	damage_button.disabled = GameState.damage_upgrade_purchased
	armor_button.disabled = GameState.armor_upgrade_purchased
	if GameState.damage_upgrade_purchased:
		damage_button.text = "Damage +10 — purchased"
	if GameState.armor_upgrade_purchased:
		armor_button.text = "Armor — purchased"
