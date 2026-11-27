class_name Miniboss extends Stage

func _ready():
	$MidiPlayer.note.connect(teste_midi)
	$MidiPlayer.play()
	$MidiPlayer.link_audio_stream_player([$AudioStreamPlayer])
	super()

func _process(delta):
	$AudioStreamPlayer.volume_db = linear_to_db((SettingsManager.music_volume / 100) * (SettingsManager.master_volume / 100))
	super(delta)

func process_music():
	pass

func teste_midi(event, track):
	if (event['subtype'] == MIDI_MESSAGE_NOTE_ON): # note on
		%Monitor.attack()
	elif (event['subtype'] == MIDI_MESSAGE_NOTE_OFF): # note off
		print("off")

	print("[Track: " + str(track) + "] Note played: " + str(event['note']))
