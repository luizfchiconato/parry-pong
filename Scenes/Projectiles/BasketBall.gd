class_name BasketBall extends Area2D


var velocity = Vector2.ZERO
var target_pos = Vector2.ZERO

var converted = false
var previousConverted = false
var explodable = true
var can_deflect = true
var parryable = true
var timeEllapsed = 0
var endlog = false

var explodingBowlingBallsQuantity = 10

var BasketBall = load("res://Scenes/Projectiles/BasketBall.tscn")
var Player = load("res://Scenes/Player/Player.tscn")
var Explosion = load("res://Scenes/Projectiles/Explosion.tscn")
var SmallBasketBall = load("res://Scenes/Projectiles/SmallBasketBall.tscn")
@onready var arch_body = $Body

@onready var anim_sprite = $ShadowSprite
@onready var anim_sprite_2 = $Body/BallSprite
@onready var explosion_radius = $ExplosionRadius

@onready var anim_bomb = $ExplosionRadius/AnimatedSprite2D
@onready var radius_bomb = $ExplosionRadius/MeshInstance2D
@onready var radius_bomb_internal = $ExplosionRadius/InternalMesh
@export var bomb_animator : AnimationPlayer

var fake_gravity = 5
@export var ground_velocity : Vector2
@export var vertical_velocity : float

@export var parent_enemy : EnemyMain
@export_enum("Bowling:0", "Balloon:1") var type: int = 0

@export var speed = 200
var arcHeight = RandomNumberGenerator.new().randf_range(70, 70)
var duration = 1

var t = 0.0

var isGrounded = false

var initial_position
var end_position

const DAMAGE_BOWLING = 2

var offset_from_player = false
var left = 0
var up = 0

var PaintSlime = load("res://Scenes/Projectiles/PaintSlimeCircle.tscn")
var instantiated_paint

#@export var animator : AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready():
	explosion_radius.visible = false
	anim_sprite.play("default")
	if (type == 0):
		anim_sprite_2.play("default")
	else:
		anim_sprite_2.play("balloon")
		anim_sprite_2.scale = Vector2(0.85, 0.85)
		radius_bomb.visible = false
		#radius_bomb_internal.visible = false
	#bomb_animator.play("default")
	
	var player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
	
	
	if (velocity == Vector2.ZERO):
		var target_pos
		if (!offset_from_player):
			target_pos = player.global_position
		else:
			if (left == 1 and up == 1):
				target_pos = Vector2(player.global_position.x - 70, player.global_position.y - 70)
			elif (left == 1 and up == 0):
				target_pos = Vector2(player.global_position.x - 70, player.global_position.y + 70)
			elif (left == 0 and up == 1):
				target_pos = Vector2(player.global_position.x + 70, player.global_position.y - 70)
			else:
				target_pos = Vector2(player.global_position.x + 70, player.global_position.y + 70)
		self.rotation = target_pos.angle()
		
		var x_entropy = RandomNumberGenerator.new().randf_range(-50, 50)
		var y_entropy = RandomNumberGenerator.new().randf_range(-50, 50)
		
		initial_position = self.global_position
		end_position = Vector2(target_pos.x + x_entropy, target_pos.y + y_entropy)
		velocity = self.global_position.direction_to(end_position)
		#print(velocity)
		speed = initial_position.distance_to(Vector2(initial_position.x + velocity.x, initial_position.y + velocity.y)) * 150 / duration
		

func _physics_process(delta):
	if !converted:
		arch_movement(delta)
	if converted:
		if !previousConverted:
			convert_ball(delta)
		reflect_movement(delta)

func convert_ball(delta):
	radius_bomb.visible = false
	radius_bomb_internal.visible = false
	anim_sprite.visible = false

	previousConverted = true
	$Body/CPUParticles2D.set_color("#4ed4c2")
	if (type != 1):
		anim_sprite_2.play("converted")
	else:
		anim_sprite_2.play("balloon_converted")
	#$Sprite2D.texture = load("res://Art/Sprites/ball_converted.png")
	if (is_instance_valid(parent_enemy)):
		var target_pos = parent_enemy.global_position
		self.rotation = target_pos.angle()
		
		var x_entropy = RandomNumberGenerator.new().randf_range(-30, 30)
		var y_entropy = RandomNumberGenerator.new().randf_range(-30, 30)
		
		var end_position = Vector2(target_pos.x + x_entropy, target_pos.y + y_entropy)
		velocity = self.global_position.direction_to(end_position)
	else:
		queue_free()

func reflect_movement(delta):
	self.global_position += velocity * 200 * delta

func arch_movement(delta):
	timeEllapsed = timeEllapsed + delta
	#explosion_radius.global_position = end_position
	# vertical_velocity += fake_gravity * delta
	self.global_position += velocity * speed * delta

	t += delta / duration
	#arch_body.global_position = _quadratic_bezier(initial_position, Vector2(initial_position.x, initial_position.y - arcHeight), end_position, t)
	arch_body.global_position = _quadratic_bezier(
		initial_position, 
		Vector2(initial_position.x, (initial_position.y + initial_position.y + velocity.y * speed * duration) / 2  - arcHeight),
		Vector2(initial_position.x + velocity.x * speed * duration,initial_position.y + velocity.y * speed * duration),
		t)
	
	check_y_level()

func check_y_level():
	if (self.global_position.y < arch_body.global_position.y):
		initial_position = self.global_position 
		t = 0
		explode()
	elif (self.global_position.y - 70 < arch_body.global_position.y and self.global_position.distance_to(end_position) < 90):
		$ExplosionRadius/InternalMesh.modulate = Color("00baba3f")
	else:
		$ExplosionRadius/InternalMesh.modulate = Color("f82a2a11")

func explode_paint():
	instantiated_paint = PaintSlime.instantiate() as PaintSlime
	instantiated_paint.start_timer()

	instantiated_paint.scale = Vector2(4, 4)
	var player = get_tree().get_first_node_in_group("Player") as PlayerMain

	Global.game_controller.add_2d_scene_child(instantiated_paint)
	instantiated_paint.global_position = anim_sprite.global_position
	AudioManager.play_sound(AudioManager.BALLOON_SPLASH, -20, -10)
	queue_free()

func explode():
	var explosion := Explosion.instantiate() as Explosion
	explosion.uid = "EXPLOSAO NORMAL"
	Global.game_controller.add_2d_scene_child(explosion)
	explosion.global_position = arch_body.global_position
	explosion.explode()
	explosion.scale.x = 1.2
	explosion.scale.y = 1.2
	AudioManager.play_sound(AudioManager.BASKET_BOUNCE, 0, -15)

func clearRadius():
	radius_bomb.visible = false
	radius_bomb_internal.visible = false
	anim_sprite.visible = false
	anim_sprite_2.visible = false

func _quadratic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float):
	var q0 = p0.lerp(p1, t)
	var q1 = p1.lerp(p2, t)
	var r = q0.lerp(q1, t)
	return Vector2(self.global_position.x, r.y)

#Connect and deal damage to the player
func deal_damage_to_player(player : PlayerMain):
	if !player.attacking:
		player._take_damage(DAMAGE_BOWLING)

func deal_damage_to_enemy(enemy : EnemyMain):
	if (type == 1):
		AudioManager.play_sound(AudioManager.BALLOON_HIT, 0, -3)
	else:
		AudioManager.play_sound(AudioManager.ENEMY_HIT, 0, -15)
	enemy._take_damage(DAMAGE_BOWLING, velocity * 2)

func createBowlingBalls():
	for i in range(explodingBowlingBallsQuantity):
		var angle = i * (360 / explodingBowlingBallsQuantity)
		createBowlingBall(angle)

func createBowlingBall(angle: float):
	angle = deg_to_rad(angle)
	
	var basketBall: BasketBall = duplicate()
	basketBall.global_position = global_position
	basketBall.velocity = -self.velocity
	basketBall.velocity = basketBall.velocity.rotated(angle)
	basketBall.set_as_top_level(true)
	basketBall.explodable = false
	basketBall.scale.x = 0.15
	basketBall.scale.y = 0.15
	Global.game_controller.add_2d_scene_child(basketBall)

#func _on_body_shape_entered(body_rid, body, body_shape_index, local_shape_index):
#	if !(body is TileMap):
#		return

#	#if (explodable and !converted):
#	#	createBowlingBalls()
#	queue_free()


func _on_explosion_radius_body_entered(body):
	if body.is_in_group("Player") and !converted:
		var player = get_tree().get_first_node_in_group("Player") as PlayerMain
		if player.is_dashing():
			return
		deal_damage_to_player(body)
	if body.is_in_group("Enemy") and converted:
		deal_damage_to_enemy(body)


func _on_body_entered(body):
	if body.is_in_group("Enemy") and converted:
		deal_damage_to_enemy(body)
		queue_free()


func _on_hitbox_area_2d_body_entered(body):
	if (body is TileMap):
		if (!converted):
			explode_wall()
		queue_free()

	if body.is_in_group("Player") and !converted:
		var player = get_tree().get_first_node_in_group("Player") as PlayerMain
		if player.is_dashing():
			return
		deal_damage_to_player(body)


func explode_wall():
	createAngleBall(0, 0)
	createAngleBall(1, 0)
	createAngleBall(0, 1)
	createAngleBall(1, 1)
	#createAngleBall(0, 0)
	#createAngleBall(1, 0)
	#createAngleBall(0, 1)
	#createAngleBall(1, 1)

func createBasketBall() -> SmallBasketBall:
	var smallBasketBall := SmallBasketBall.instantiate() as SmallBasketBall
	smallBasketBall.global_position = global_position
	smallBasketBall.vertical_velocity = 10
	smallBasketBall.set_as_top_level(true)
	return smallBasketBall

func createAngleBall(left : int, up: int):
	var basketBall = createBasketBall()
	basketBall.left = left
	basketBall.up = up
	basketBall.offset_from_player = true
	Global.game_controller.add_2d_scene_child(basketBall)
