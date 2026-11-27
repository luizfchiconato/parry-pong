extends State
class_name PlayerWalking

@onready var dashParticles = $DashParticles as CPUParticles2D
@export var sprite : AnimatedSprite2D
#@onready var sprite = $Player/AnimatedSprite2D as AnimatedSprite2D

@export var movespeed := int(180)
@export var dash_max := int(280)
var dashspeed := int(100)
var can_dash := bool(true)
var dash_direction := Vector2(0,0)
var is_dashing = false

var player : CharacterBody2D
@export var animator : AnimationPlayer
var modulate

var original_z_index

func Enter():
	player = get_tree().get_nodes_in_group("Player")[0] 
	animator.play("Walk")

func Update(delta : float):
	var input_dir = Input.get_vector("MoveLeft", "MoveRight", "MoveUp", "MoveDown").normalized()

	Move(input_dir)
	#LessenDash(delta)

	if(Input.is_action_just_pressed("Dash") && can_dash):
		start_dash(input_dir)
		AudioManager.play_sound(AudioManager.DASH, -2, -15, 0.8)

	#if Input.is_action_just_pressed("Punch") or Input.is_action_just_pressed("Kick"):
	#	Transition("Attacking")

func Move(input_dir):
	#Suddenly turning mid dash
	#if(dash_direction != Vector2.ZERO and dash_direction != input_dir):
		#dashspeed = 0
		#endDash()
	#player.velocity = input_dir + dash_direction * dashspeed 
	player.velocity = input_dir * movespeed + dash_direction * dashspeed
	if $"../../".remove_vertical_movement:
		player.velocity.y = 0.0
	player.move_and_slide()
	dashParticles.global_position = player.global_position
	dashParticles.global_position.y = dashParticles.global_position.y + 20

	if(input_dir.length() <= 0):
		Transition("Idle")

func start_dash(input_dir):
	dash_direction = input_dir.normalized()
	dashspeed = dash_max
	animator.play("Dash")
	can_dash = false
	is_dashing = true
	dashParticles.emitting = true
	$DashTimer.start()
	animator.play("DashEnter")
	original_z_index = player.z_index
	player.z_index = 0
	#sprite.set_self_modulate(Color.DARK_BLUE)

#We cannot allow a transition before the dash is complete and the animation has stopped playing
func Transition(newstate):
	if(is_dashing == false):
		state_transition.emit(self, newstate)


func _on_dash_timer_timeout():
	$DashTimer.stop()
	endDash()



func endDash():
	player.z_index = original_z_index
	dashParticles.emitting = false
	is_dashing = false
	$DashTimeout.start()
	modulate = sprite.modulate
	#sprite.set_modulate(Color(0, 0, 0, 0.2))
	
	dash_direction = Vector2.ZERO
	
	#animator.play("DashFinish")
	animator.play("Walk")
	
	if(animator.current_animation == "DashFinish"):
		await animator.animation_finished
		animator.play("Walk")

func deactivateCapColor():
	set_shader_color("original_color_1", Color("4ed4c2"))
	set_shader_color("replace_color_1", Color("6c6c6c"))
	
func activateCapColor():
	set_shader_color("original_color_1", Color("6c6c6c"))
	set_shader_color("replace_color_1", Color("4ed4c2"))

# Helper function to clean up uniform updates
func set_shader_color(uniform_name: String, color: Color) -> void:
	if $"../../AnimatedSprite2D".material is ShaderMaterial:
		$"../../AnimatedSprite2D".material.set_shader_parameter(uniform_name, color)

func _on_dash_timeout_timeout():
	$DashTimeout.stop()
	activateCapColor()
	sprite.set_modulate(modulate)
	can_dash = true
