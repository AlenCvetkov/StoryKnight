extends Area2D

const PICKUP_SOUND := preload("res://sounds/key_pickup.wav")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	GameState.has_golden_key = true
	GameState.show_message("Го зеде златниот клуч!")
	var pickup_audio := AudioStreamPlayer2D.new()
	pickup_audio.stream = PICKUP_SOUND
	pickup_audio.volume_db = -5.0
	get_tree().current_scene.add_child(pickup_audio)
	pickup_audio.global_position = global_position
	pickup_audio.finished.connect(pickup_audio.queue_free)
	pickup_audio.play()
	queue_free()
