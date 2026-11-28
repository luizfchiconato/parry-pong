extends Node

var stream: AudioStreamSynchronized

var current_active_stream_id = 0

func _process(delta):
	Global.game_controller.music.volume_db = linear_to_db((SettingsManager.music_volume / 100) * (SettingsManager.master_volume / 100))

func play_music_1():
	if (!Global.game_controller.music.playing):
		var stream = Global.game_controller.music.stream
		stream.set_sync_stream_volume(0, linear_to_db(1.0))
		stream.set_sync_stream_volume(1, linear_to_db(0.0))
		Global.game_controller.music.play()

func stop_music_1():
	if (Global.game_controller.music.playing):
		Global.game_controller.music.stop()

func restore_second_layer_volume():
	var stream = Global.game_controller.music.stream
	if stream.get_sync_stream_volume(1) > 0:
		stream.set_sync_stream_volume(1, linear_to_db(1.0))
	
func decrease_second_layer_volume():
	var stream = Global.game_controller.music.stream
	if stream.get_sync_stream_volume(1) > 0:
		stream.set_sync_stream_volume(1, linear_to_db(0.2))

func set_active_stream(new_active_stream_id):
	if (new_active_stream_id != current_active_stream_id):
		await get_tree().create_timer(1.5).timeout
		var stream = Global.game_controller.music.stream
		
		var tween := create_tween()
		tween.tween_method(
			func(t: float) -> void:
				var equal_power = true
				var gain_out := cos(t * PI * 0.5) if equal_power else (1.0 - t)
				var gain_in := sin(t * PI * 0.5) if equal_power else t
				
				stream.set_sync_stream_volume(1 if new_active_stream_id == 0 else 0, linear_to_db(gain_out))
				stream.set_sync_stream_volume(new_active_stream_id, linear_to_db(gain_in)),
			0.0,
			1.0,
			1.5
		)
	
	current_active_stream_id = new_active_stream_id
