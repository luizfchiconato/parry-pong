extends CharacterBase
class_name PlayerMain

@onready var fsm = $FSM as FiniteStateMachine
@onready var moving = $FSM/Moving as State
@onready var animatedSprite = $AnimatedSprite2D as AnimatedSprite2D
@onready var racketPivot = $AnimatedSprite2D/RacketPivot as Node2D
@onready var trail = $AnimatedSprite2D/RacketPivot/Racket/Marker2D/Trail2D as Line2D
#@onready var racketParticles = $AnimatedSprite2D/RacketPivot/Racket/Particles as CPUParticles2D
@onready var hitbox = $AnimatedSprite2D/Hitboxes/Racket_Hitbox as Node2D
@onready var hitboxShape = $AnimatedSprite2D/Hitboxes/Racket_Hitbox/hitboxShape as CollisionShape2D
@onready var ultHitboxShape = $AnimatedSprite2D/Hitboxes/Racket_HitboxUlt/hitboxShape as CollisionShape2D
@onready var racketAnimator = $AnimatedSprite2D/RacketPivot/Racket/Animation as AnimatedSprite2D

@export var max_health : int = 8
@export var zoom : float = 1.4
@export var remove_racket : bool = false
@export var remove_movement : bool = false
@export var remove_vertical_movement : bool = false
@export var disable_camera : bool = false
@export var small_racket : bool = false

@export var movespeed := int(180)
@export var dash_max := int(280)
@export var upper_health_bar : bool = false

const DEATH_SCREEN = preload("res://Scenes/UI/LevelFail.tscn")

var attacking = false
var attackFrame = 0
var attackFrames = 10

var hitInAttack = false
var canAttack = true
var reverted_attack = false

var original_modulate
var paint_tween

var DAMAGE_PAINT = 2

func _ready():
	$FSM/Moving.movespeed = movespeed
	$FSM/Moving.dash_max = dash_max
	
	if upper_health_bar:
		activate_upper_bar()
	
	if small_racket:
		%Hitboxes.scale.x = %Hitboxes.scale.x * 0.7
		%Hitboxes.scale.y = %Hitboxes.scale.y * 0.7
		%RacketPivot.scale.x = %RacketPivot.scale.x * 0.7
		%RacketPivot.scale.y = %RacketPivot.scale.y * 0.7
		attackFrames = 6
	
	$FSM/Idle.remove_movement = remove_movement
	if disable_camera:
		$Camera2D.enabled = false
	$Camera2D.zoom.x = zoom
	$Camera2D.zoom.y = zoom
	$CanvasLayer/Control/HealthBar.setHealthBar()
	
	if (remove_racket):
		racketPivot.visible = false

func activate_upper_bar():
	#%HealthBar.global_position.y = %HealthBar.global_position.y - 500
	%HealthBar.global_position.x = %HealthBar.global_position.x - 50
	%HealthBar.modulate.a = 0.3
	%HealthBar.scale.x = 1.5
	%HealthBar.scale.y = 1.5

func release():
	%Hitboxes.scale.x = %Hitboxes.scale.x * 1.3
	%Hitboxes.scale.y = %Hitboxes.scale.y * 1.3
	%RacketPivot.scale.x = %RacketPivot.scale.x * 1.3
	%RacketPivot.scale.y = %RacketPivot.scale.y * 1.3
	attackFrames = 10
	remove_movement = false
	$FSM/Idle.remove_movement = false

func change_movespeed(movespeed):
	self.movespeed = movespeed
	self.dash_max = movespeed + 100
	$FSM/Moving.movespeed = movespeed
	$FSM/Moving.dash_max = movespeed + 100

func _physics_process(delta: float) -> void:
	turn()

	if (attackFrame > attack_frames()):
		deactivateAttack()
		attackFrame = 0 
		hitboxShape.disabled = true
		#ultHitboxShape.disabled = true
	elif (attacking):
		attackFrame += 1
	elif (Input.is_action_just_pressed("MouseLeft") or Input.is_action_just_pressed("MouseRight")) and (canAttack or hitInAttack) and !remove_racket:
		reverted_attack = Input.is_action_just_pressed("MouseRight")
		attack()
	
	if attacking == true:
		racketPivot.rotation += 20 * delta
		#trail.visible = true
		#if racketParticles.amount != 1200:
		#	racketParticles.amount = 1200
		#	racketParticles.spread = 50
	else:
		hitbox.rotation = getRacketAngle() - 90
		racketPivot.rotation = getRacketAngle()
		#trail.visible = false
		#if racketParticles.amount != 30:
		#	racketParticles.amount = 30
		#	racketParticles.spread = 23

func attack_frames():
	#if reverted_attack:
	#	return attackFrames * 2.5
	return attackFrames 

func turn():
	#var direction = -1 if flipped_horizontal == true else 1
	if(getAngleDegrees() > -90 and getAngleDegrees() < 90):
		sprite.scale.x = 1
	else:
		sprite.scale.x = -1

func getAngle():
	var player_pos = self.global_position
	var mouse_pos = getMousePos()
	var angle = player_pos.angle_to_point(mouse_pos)
	return angle

func isToLeft():
	var angleLeft = getAngleDegrees() > -90 and getAngleDegrees() < 90
	return angleLeft

func getMousePos():
	var player_pos = self.global_position
	var mouse_pos = get_global_mouse_position()
	if (attackingReverted()):
		mouse_pos = Vector2(player_pos.x - (mouse_pos.x - player_pos.x), player_pos.y - (mouse_pos.y - player_pos.y))
	return mouse_pos

func attackingReverted():
	return reverted_attack

func getAngleDegrees():
	return rad_to_deg(getAngle())

func getRacketAngle():
	if (isToLeft()):
		return getAngle() + 90
	return -(getAngle() + 90)

func attack():
	#var rotation_subtract = 270 if reverted_attack else 90
	racketPivot.rotation = getRacketAngle() - 90
	hitbox.rotation = getRacketAngle() - 90
	hitboxShape.disabled = false
	
	#if reverted_attack:
	#	ultHitboxShape.disabled = false
	#else:
	#	hitboxShape.disabled = false
	
	attacking = true
	AudioManager.play_sound(AudioManager.PLAYER_ATTACK_SWING, 0, -10)
	
func _on_hitbox_body_entered(body):
	if (!attacking):
		return

	if body is HockeyDisc:
		hitInAttack = true
		reflectDisk(body)
	
	if body is Bullet or body is GiantBullet:
		if (!body.parryable):
			return
		#$Camera2D.set_trauma(0.2)
		hitInAttack = true
		reflectBullet(body)
	
	if body is BowlingBall:
		#$Camera2D.set_trauma(0.3)
		hitInAttack = true
		reflectBowlingBall(body)
	
	if body is BasketBall:
		#$Camera2D.set_trauma(0.3)
		hitInAttack = true
		reflectBasketBall(body)
	
	if body is Monitor:
		hitInAttack = true
		body._take_damage(2)

func set_trauma(amount):
	$Camera2D.set_trauma(amount)

func reflectBullet(body):
	if (!body.converted):
		var mouseVelocity = body.global_position.direction_to(getMousePos())
		if (body is GiantBullet):
			body.velocity = (50 * mouseVelocity + (-body.velocity))
		else:
			body.velocity = (3 * mouseVelocity + (-3 * body.velocity))
		body.converted = true
		
		if (body is Bullet):
			if (body.has_nota):
				var pitch = pitch_da_nota(body.nota)
				AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT, 0, -25, pitch)
			else:
				AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT, 0, -25)
		if (body is GiantBullet):
			AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT_GIANT_BALL, 4, -25)

const NOTA_BASE = 40

func pitch_da_nota(nota: int) -> float:
	var semitons = posmod(nota - NOTA_BASE + 1, 12) - 1   # -1 a +10
	return pow(2.0, semitons / 12.0)

func reflectDisk(body):
	var mouseVelocity = body.global_position.direction_to(getMousePos())
	body.velocity = (1.7 * mouseVelocity + (-1 * 0.4 * body.velocity))
	body.velocity = body.velocity.limit_length(1.2)
	#body.velocity = 2 * mouseVelocity	
	#body.converted = true
	#frameFeeze(0.05, 0.5)
	AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT, 4, -25)

func reflectBowlingBall(body):
	if (!body.converted and body.can_deflect):
		body.converted = true
		#frameFeeze(0.05, 0.5)
		if (body.type == body.BOWLING_TYPE):
			AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT_BOWLING, 4, -25)
		else:
			AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT_BALLOON, 4, -25)
		
func reflectBasketBall(body):
	if (!body.converted and body.can_deflect):
		body.converted = true
		#frameFeeze(0.05, 0.5)
		AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT_BASKET, 4, -25)

	#if body.is_in_group("Enemy"):
	#	#frameFeeze(0.05, 0.9)
	#	deal_damage(body)a
	#	print("blaa")
		

func _regenerate(amount):
	health += amount
	if (health > max_health):
		health = max_health
	healthbar.value = health;
	#damage_effects()
	
	$CanvasLayer/Control/HealthBar.addHealth(amount)
	
	#AudioManager.play_sound(AudioManager.PLAYER_HURT, 0, 0)
	
	#if(health <= 0):
	#	_die()

func _take_damage(amount):
	if(is_dashing() || invincible == true || is_dead == true):
		return
		
	health -= amount
	healthbar.value = health;
	damage_effects()
	
	$CanvasLayer/Control/HealthBar.removeHealth(amount)
	
	AudioManager.play_sound(AudioManager.PLAYER_HURT, 0, 0)
	activateAttack()
	
	if(health <= 0):
		_die()

func is_dashing():
	return moving.is_dashing

func deal_damage(enemy : EnemyMain):
	hit_particles.emitting = true
	# enemy._take_damage(50)

func _die():
	super() #calls _die() on base-class CharacterBase
	
	fsm.force_change_state("Die")
	var death_scene = DEATH_SCREEN.instantiate()
	add_child(death_scene)
	
	#Global.game_controller.change_gui_scene(DEATH_SCREEN)

func frameFeeze(timeScale, duration):
	Engine.time_scale = timeScale
	await get_tree().create_timer(duration * timeScale).timeout
	Engine.time_scale = 1

func activateAttack():
	canAttack = true
	#racketParticles.visible = true
	trail.visible = true
	racketAnimator.play("Default")
	
func deactivateAttack():
	reverted_attack = false
	attacking = false
	if (!hitInAttack):
		canAttack = false
		$AttackTimeout.start()
		#racketParticles.visible = false
		racketAnimator.play("Deactivated")
		trail.visible = false
	hitInAttack = false

func _on_attack_timeout_timeout():
	activateAttack()

var active_paint_instances_number = 0

func entered_paint(paint_instance : PaintSlime):
	active_paint_instances_number = active_paint_instances_number + 1
	if (active_paint_instances_number == 1):
		startHitTimeout()

func startHitTimeout():
	original_modulate = self.modulate
	$PaintHitTimer.start()
	paint_tween = create_tween()
	paint_tween.tween_property(self, "modulate", Color.RED, $PaintHitTimer.wait_time)

func exited_paint(paint_instance):
	active_paint_instances_number = active_paint_instances_number - 1
	if (active_paint_instances_number == 0):
		stopHitTimeout()

func stopHitTimeout():
	self.modulate = original_modulate
	$PaintHitTimer.stop()
	if (paint_tween != null):
		paint_tween.stop()

func _on_hit_timeout_timeout():
	_take_damage(DAMAGE_PAINT)
	stopHitTimeout()
	startHitTimeout()

func change_zoom(zoom):
	var zoom_tween_x = create_tween()
	zoom_tween_x.tween_property($Camera2D, "zoom:x", zoom, 0.3)
	
	var zoom_tween_y = create_tween()
	zoom_tween_y.tween_property($Camera2D, "zoom:y", zoom, 0.3)
