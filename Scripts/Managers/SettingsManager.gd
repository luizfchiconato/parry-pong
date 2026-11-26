extends Node

const SAVE_PATH := "user://settings.cfg"

var master_volume : float = 100.0:
	set(v):
		master_volume = v
		save_settings()
var music_volume : float = 100.0:
	set(v):
		music_volume = v
		save_settings()
var effects_volume : float = 100.0:
	set(v):
		effects_volume = v
		save_settings()

func _ready():
	load_settings()

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "effects", effects_volume)
	var err := config.save(SAVE_PATH)
	print("WHAAAAAAAAAAA", err)
	if err != OK:
		push_warning("Falha ao salvar configurações: %s" % err)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	master_volume = config.get_value("audio", "master", 100.0)
	music_volume = config.get_value("audio", "music", 100.0)
	effects_volume = config.get_value("audio", "effects", 100.0)
