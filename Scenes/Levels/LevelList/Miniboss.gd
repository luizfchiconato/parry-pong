class_name Miniboss extends Stage

var current_monitor_position = "up"

func _ready():
	%Up.position.y = $Player.position.y - 185
	%Up.position.x = $Player.position.x
	
	%Left.position.y = $Player.position.y
	%Left.position.x = $Player.position.x - 185
	
	%Right.position.y = $Player.position.y
	%Right.position.x = $Player.position.x + 185
	
	%Down.position.y = $Player.position.y + 185
	%Down.position.x = $Player.position.x

	%Monitor.position = %Up.position

	$MidiPlayer.note.connect(midi_event)
	$MidiPlayer.play()
	$MidiPlayer.link_audio_stream_player([$AudioStreamPlayer])
	$MidiPlayer.finished.connect(_on_midi_finished)
	
	$MidiPlayerBowling.note.connect(midi_bowling_event)
	$MidiPlayerBowling.play()
	$MidiPlayerBowling.link_audio_stream_player([$AudioStreamPlayer])
	#$MidiPlayerBowling.finished.connect(_on_midi_finished)
	
	super()
	MusicManager.stop_music_1()
	

func _process(delta):
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	attack_bowling_cooldown = max(attack_bowling_cooldown - delta, 0.0)
	$AudioStreamPlayer.volume_db = linear_to_db((SettingsManager.music_volume / 100) * (SettingsManager.master_volume / 100))
	super(delta)

func process_music():
	pass

const ATTACK_INTERVAL = 0.2
var attack_cooldown = 0.0

const ATTACK_BOWLING_INTERVAL = 5.0
var attack_bowling_cooldown = 0.0
var can_attack_bullet = true

func midi_bowling_event(event, track):
	print(event)
	if (event['subtype'] == MIDI_MESSAGE_NOTE_ON):
		if attack_bowling_cooldown > 0.0:
			return
		attack_bowling_cooldown = ATTACK_BOWLING_INTERVAL
		can_attack_bullet = false
		$BowlingTimer.start()
		%Monitor.attack_bowling(int(event['note']))

func midi_event(event, track):
	if (event['subtype'] == MIDI_MESSAGE_NOTE_ON): # note on
		if attack_cooldown > 0.0 or !can_attack_bullet:
			return
		attack_cooldown = ATTACK_INTERVAL
		if (int(event['note']) > 70):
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
	

func _on_bowling_timer_timeout():
	can_attack_bullet = true
