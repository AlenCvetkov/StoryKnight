extends Node

signal coins_changed(amount: int)
signal message_requested(message: String)

var has_golden_key: bool = false
var door_unlocked: bool = false
var door_transition_cooldown: bool = false
var coins: int = 0
var damage_bonus: int = 0
var armor_bonus: int = 0
var damage_upgrade_purchased: bool = false
var armor_upgrade_purchased: bool = false
var _music_transition: Tween


func add_coin() -> void:
	coins += 1
	coins_changed.emit(coins)

func show_message(message: String) -> void:
	message_requested.emit(message)

func switch_level_music(combat_zone: bool) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var exploration_music := scene.get_node_or_null("BackgroundMusic") as AudioStreamPlayer
	var combat_music := scene.get_node_or_null("CombatMusic") as AudioStreamPlayer
	if exploration_music == null or combat_music == null:
		push_warning("Не се најдени двата музички плеери во главната сцена.")
		return

	if _music_transition != null and _music_transition.is_running():
		_music_transition.kill()

	var target_music: AudioStreamPlayer = combat_music if combat_zone else exploration_music
	var old_music: AudioStreamPlayer = exploration_music if combat_zone else combat_music
	if combat_zone and combat_music.stream is AudioStreamWAV:
		var combat_stream := combat_music.stream as AudioStreamWAV
		combat_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		combat_stream.loop_begin = 0
		combat_stream.loop_end = int(combat_stream.data.size() / 2)
	if not target_music.playing:
		target_music.volume_db = -32.0
		target_music.play()

	var target_volume_db: float = -12.0 if combat_zone else -14.677
	_music_transition = get_tree().create_tween()
	_music_transition.set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_music_transition.tween_property(target_music, "volume_db", target_volume_db, 0.9)
	if old_music.playing:
		_music_transition.tween_property(old_music, "volume_db", -36.0, 0.9)
	await _music_transition.finished
	if old_music.playing:
		old_music.stop()
	old_music.volume_db = -12.0 if old_music == combat_music else -14.677

func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true

func reset_run() -> void:
	has_golden_key = false
	door_unlocked = false
	door_transition_cooldown = false
	coins = 0
	damage_bonus = 0
	armor_bonus = 0
	damage_upgrade_purchased = false
	armor_upgrade_purchased = false
	coins_changed.emit(coins)
