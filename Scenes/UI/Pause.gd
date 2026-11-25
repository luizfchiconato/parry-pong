extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	get_tree().paused = true
 

func _process(delta):
	if(Input.is_action_just_pressed("Esc")):
		AudioManager.play_sound(AudioManager.CLICK_UI, 4, -25)
		# proteção contra condição de corrida do pause()
		unpause.call_deferred()
		
	if(Input.is_action_just_pressed("Q")):
		AudioManager.play_sound(AudioManager.CLICK_UI, 4, -25)
		unpause()
		_load_main_menu()
		
	if(Input.is_action_just_pressed("Restart")):
		AudioManager.play_sound(AudioManager.CLICK_UI, 4, -25)
		_restart()

func unpause():
	get_tree().paused = false
	Global.game_controller.unpause()

func _load_main_menu():
	Global.game_controller.load_main_menu()
	
func _restart():
	unpause()
	Global.game_controller.reload_current_2d_scene()
