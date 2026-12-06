extends CanvasLayer

@onready var player_health: Node = get_node("../Player/Health")
@onready var health_bar: TextureProgressBar = $HealthBar
@onready var coins_label: Label = $CoinsLabel

var _status_label: Label
var _message_generation: int = 0

func _ready() -> void:
	player_health.health_changed.connect(_on_health_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.message_requested.connect(_on_game_message_requested)
	_on_coins_changed(GameState.coins)
	_create_status_label()
	call_deferred("_sync_from_health")

func _create_status_label() -> void:
	_status_label = Label.new()
	_status_label.name = "StatusMessage"
	_status_label.anchor_left = 0.5
	_status_label.anchor_right = 0.5
	_status_label.offset_left = -320.0
	_status_label.offset_top = 78.0
	_status_label.offset_right = 320.0
	_status_label.offset_bottom = 128.0
	_status_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.52, 1.0))
	_status_label.add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.09, 1.0))
	_status_label.add_theme_constant_override("outline_size", 6)
	_status_label.add_theme_font_size_override("font_size", 25)
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_label.z_index = 20
	_status_label.hide()
	add_child(_status_label)

func _on_game_message_requested(message: String) -> void:
	_message_generation += 1
	var current_generation := _message_generation
	_status_label.text = message
	_status_label.show()
	await get_tree().create_timer(2.5, true).timeout
	if current_generation == _message_generation:
		_status_label.hide()

func _sync_from_health() -> void:
	health_bar.max_value = player_health.max_health
	health_bar.value = player_health.current_health

func _on_health_changed(current_health: int) -> void:
	health_bar.value = current_health

func _on_coins_changed(amount: int) -> void:
	coins_label.text = str(amount)
