extends Control

const HOVER_SOUND := preload("res://sounds/ui_hover.wav")
const SELECT_SOUND := preload("res://sounds/ui_select.wav")

@onready var pause_button: BaseButton = get_parent().get_node("PauseButton")
@onready var resume_button: BaseButton = $CenterContainer/PanelContainer/VBoxContainer/ResumeButton
@onready var restart_button: BaseButton = $CenterContainer/PanelContainer/VBoxContainer/RestartButton
@onready var quit_button: BaseButton = $CenterContainer/PanelContainer/VBoxContainer/PauseQuitButton

var _hover_sound: AudioStreamPlayer
var _select_sound: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hover_sound = _make_sound_player(HOVER_SOUND, -15.0)
	_select_sound = _make_sound_player(SELECT_SOUND, -8.0)
	for button in [pause_button, resume_button, restart_button, quit_button]:
		_connect_button_feedback(button)
	pause_button.pressed.connect(_on_pause_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	call_deferred("_center_button_pivots")

func _make_sound_player(stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = stream
	audio_player.volume_db = volume_db
	audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio_player)
	return audio_player

func _connect_button_feedback(button: BaseButton) -> void:
	button.mouse_entered.connect(_on_button_hovered.bind(button))
	button.mouse_exited.connect(_on_button_unhovered.bind(button))

func _center_button_pivots() -> void:
	for button in [pause_button, resume_button, restart_button, quit_button]:
		button.pivot_offset = button.size * 0.5

func _on_button_hovered(button: BaseButton) -> void:
	_hover_sound.play()
	_animate_button(button, Vector2(1.07, 1.07))

func _on_button_unhovered(button: BaseButton) -> void:
	_animate_button(button, Vector2.ONE)

func _animate_button(button: Control, target_scale: Vector2) -> void:
	button.pivot_offset = button.size * 0.5
	var tween := button.create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target_scale, 0.12)

func _on_pause_pressed() -> void:
	_select_sound.play()
	show()
	pause_button.hide()
	get_tree().paused = true

func _on_resume_pressed() -> void:
	_select_sound.play()
	get_tree().paused = false
	hide()
	pause_button.show()

func _on_restart_pressed() -> void:
	_select_sound.play()
	await get_tree().create_timer(0.12, true).timeout
	GameState.reset_run()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	_select_sound.play()
	await get_tree().create_timer(0.12, true).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://GdTscn/main_menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if event is InputEventKey and event.echo:
		return

	var current_scene := get_tree().current_scene
	var shop_menu: Node = current_scene.find_child("ShopMenu", true, false) if current_scene != null else null
	if shop_menu is Control and shop_menu.visible:
		if shop_menu.has_method("close_shop"):
			shop_menu.call("close_shop")
	elif visible:
		_on_resume_pressed()
	elif pause_button.visible:
		_on_pause_pressed()
	else:
		return
	get_viewport().set_input_as_handled()
