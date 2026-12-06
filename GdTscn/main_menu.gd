extends Control

const HOVER_SOUND := preload("res://sounds/ui_hover.wav")
const SELECT_SOUND := preload("res://sounds/ui_select.wav")

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button: BaseButton = $CenterContainer/VBoxContainer/QuitButton

var _hover_sound: AudioStreamPlayer
var _select_sound: AudioStreamPlayer
var _transitioning := false

func _ready() -> void:
	_hover_sound = _make_sound_player(HOVER_SOUND, -15.0)
	_select_sound = _make_sound_player(SELECT_SOUND, -8.0)
	_apply_button_style(start_button, Color("70e88d"), Color("92ffab"), Color("48c96b"), Color("183d2a"))
	_apply_button_style(quit_button, Color("26344b"), Color("3b4d68"), Color("1c2638"), Color("f1f4f8"))
	_connect_button_feedback(start_button)
	_connect_button_feedback(quit_button)
	start_button.pressed.connect(_on_start_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	call_deferred("_focus_start_button")

func _focus_start_button() -> void:
	start_button.grab_focus()

func _apply_button_style(button: Button, normal_color: Color, hover_color: Color, pressed_color: Color, border_color: Color) -> void:
	button.add_theme_stylebox_override("normal", _make_button_box(normal_color, border_color, 8, 7))
	button.add_theme_stylebox_override("hover", _make_button_box(hover_color, Color("fff0b5"), 10, 9))
	button.add_theme_stylebox_override("pressed", _make_button_box(pressed_color, border_color, 5, 3))
	button.add_theme_stylebox_override("focus", _make_button_box(hover_color, Color("fff0b5"), 10, 9))
	button.add_theme_stylebox_override("disabled", _make_button_box(Color("59636b"), Color("737d84"), 4, 2))

func _make_button_box(background: Color, border: Color, border_width: int, shadow_size: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(10)
	box.content_margin_left = 22.0
	box.content_margin_right = 22.0
	box.content_margin_top = 12.0
	box.content_margin_bottom = 12.0
	box.shadow_color = Color(0.02, 0.03, 0.05, 0.72)
	box.shadow_size = shadow_size
	box.shadow_offset = Vector2(0, 4)
	return box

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
	call_deferred("_center_button_pivot", button)

func _center_button_pivot(button: Control) -> void:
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

func _on_start_button_pressed() -> void:
	if _transitioning:
		return
	_transitioning = true
	start_button.disabled = true
	quit_button.disabled = true
	GameState.reset_run()
	_select_sound.play()
	await get_tree().create_timer(0.12, true).timeout
	var error := get_tree().change_scene_to_file("res://GdTscn/game.tscn")
	if error != OK:
		_transitioning = false
		start_button.disabled = false
		quit_button.disabled = false
		push_error("Не можам да ја отворам главната сцена: %s" % error)


func _on_quit_button_pressed() -> void:
	if _transitioning:
		return
	_transitioning = true
	start_button.disabled = true
	quit_button.disabled = true
	_select_sound.play()
	await get_tree().create_timer(0.12, true).timeout
	get_tree().quit()
