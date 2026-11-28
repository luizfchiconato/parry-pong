class_name Miniboss extends Stage

var current_monitor_position = "up"

func _ready():
	%Up.position.y = $Player.position.y - 245
	%Up.position.x = $Player.position.x
	
	%Left.position.y = $Player.position.y
	%Left.position.x = $Player.position.x - 245
	
	%Right.position.y = $Player.position.y
	%Right.position.x = $Player.position.x + 245
	
	%Down.position.y = $Player.position.y + 245
	%Down.position.x = $Player.position.x

	%Monitor.position = %Up.position
	$MidiPlayer.note.connect(teste_midi)
	$MidiPlayer.play()
	$MidiPlayer.link_audio_stream_player([$AudioStreamPlayer])
	$MidiPlayer.finished.connect(_on_midi_finished)
	super()
	MusicManager.stop_music_1()
	

func _process(delta):
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	$AudioStreamPlayer.volume_db = linear_to_db((SettingsManager.music_volume / 100) * (SettingsManager.master_volume / 100))
	super(delta)

func process_music():
	pass

const ATTACK_INTERVAL = 0.2
var attack_cooldown = 0.0

func teste_midi(event, track):
	if (event['subtype'] == MIDI_MESSAGE_NOTE_ON): # note on
		if attack_cooldown > 0.0:
			return
		attack_cooldown = ATTACK_INTERVAL
		if (int(event['note']) > 70):
			print("BISTECA")
			change_position()
		%Monitor.attack(int(event['note']))

	print("[Track: " + str(track) + "] Note played: " + str(event['note']))

func _on_midi_finished():
	%Monitor.allow_damage()
	$Player.release()

func change_position():
	if current_monitor_position == "up":
		current_monitor_position = "right"
		%Monitor.position = %Right.position
	elif current_monitor_position == "right":
		current_monitor_position = "down"
		%Monitor.position = %Down.position
	elif current_monitor_position == "down":
		current_monitor_position = "left"
		%Monitor.position = %Left.position
	elif current_monitor_position == "left":
		current_monitor_position = "up"
		%Monitor.position = %Up.position
	
