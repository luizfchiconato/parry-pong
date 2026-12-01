class_name HockeyDisc extends CharacterBody2D

@export var speed = 250
# var velocity = Vector2.ZERO
var target_pos = Vector2.ZERO

var converted = false
var previousConverted = false
var explodable = true
var angle = 0
var medium = false
var parryable = true
var stationary = true

var explodingBulletsQuantity = RandomNumberGenerator.new().randf_range(10, 14)

@export_enum("Normal:0", "None:1", "Intermediary:2", "Extreme:3") var entropy: int

var Player = load("res://Scenes/Player/Player.tscn")

const DAMAGE_LARGE_BULLET = 2
const DAMAGE_SMALL_BULLET = 1

var HockeyDiscScene = load("res://Scenes/Projectiles/HockeyDisc.tscn")

var blocks : Dictionary = {
	0: {},
	1: {},
	2: {},
	3: {},
	4: {},
	5: {},
	6: {}
}

var level

# Called when the node enters the scene tree for the first time.
func _ready():
	var player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
	$AnimatedSprite2D.play("default")
	
	await get_tree().process_frame
	level = Global.game_controller.current_2d_scene as Bananoid
	if level:
		blocks[0][0] = level.red
		blocks[1][0] = level.yellow
		blocks[2][0] = level.green
		blocks[3][0] = level.cyan
		blocks[4][0] = level.blue
		blocks[5][0] = level.pink
		blocks[6][0] = level.brown
		blocks[0][1] = level.white
		blocks[1][1] = level.gray1
		blocks[2][1] = level.gray2
		blocks[3][1] = level.gray3
		blocks[4][1] = level.orange
	print(blocks)
	#if (!parryable):
		##$CPUParticles2D.set_color("#000000")
		#explodingBulletsQuantity = RandomNumberGenerator.new().randf_range(3, 8)
	
	if (velocity == Vector2.ZERO and !stationary):
		var target_pos = player.global_position
		#self.rotation = target_pos.angle()
		
		var x_entropy = 0
		var y_entropy = 0
		
		if (entropy == 0):
			x_entropy = RandomNumberGenerator.new().randf_range(-15, 15)
			y_entropy = RandomNumberGenerator.new().randf_range(-15, 15)
			
		if (entropy == 2):
			x_entropy = RandomNumberGenerator.new().randf_range(-50, 50)
			y_entropy = RandomNumberGenerator.new().randf_range(-50, 50)
			
		if (entropy == 3):
			x_entropy = RandomNumberGenerator.new().randf_range(-75, 75)
			y_entropy = RandomNumberGenerator.new().randf_range(-75, 75)
		
		var end_position = Vector2(target_pos.x + x_entropy, target_pos.y + y_entropy)
		velocity = self.global_position.direction_to(end_position)
		velocity = velocity.rotated(angle)

func _physics_process(delta):
	# self.global_position += velocity * speed * delta
	if (level):
		speed = level.disc_speed
	
	var collision : KinematicCollision2D = move_and_collide(velocity * speed * delta)
	if collision:
		var collider = collision.get_collider()
		if (collider is PlayerMain and !converted):
			print(velocity.length())
			collider._take_damage(DAMAGE_LARGE_BULLET)
			velocity = velocity.bounce(collision.get_normal())
			velocity = velocity * 0.9
			
		
		elif collider is TileMap and collider.name == "TileMapBananoid":
			var cell = _find_hit_cell(collider, collision.get_position(), collision.get_remainder())
			process_cell(cell, collider, collision)
				
		elif (collider is EnemyMain):
			var hit_chance
			var speed = velocity.length()
			hit_chance = 83 * speed - 116
			if (speed > 3):
				hit_chance = 100
			elif (speed < 1.4):
				hit_chance = 0
			
			var rng = RandomNumberGenerator.new()
			var hit_enemy = rng.randf_range(1,100) < hit_chance
			
			if(hit_enemy and converted):
				AudioManager.play_sound(AudioManager.ENEMY_HIT_DEFAULT, 0, 0)
				collider._take_damage(DAMAGE_LARGE_BULLET, velocity)
				velocity = velocity.bounce(collision.get_normal())
				velocity = velocity
				print("hit")
				print(speed)
			else:
				AudioManager.play_sound(AudioManager.PLAYER_ATTACK_HIT, 4, 5, 0.5)
				converted = false
				var player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
				velocity = self.global_position.direction_to(player.global_position)
				if (converted):
					velocity = velocity * speed * 1.2
				else:
					velocity = velocity * speed
			
			
		else:
			velocity = velocity.bounce(collision.get_normal())
			velocity = velocity
		
		
	
	if converted and !previousConverted:
		previousConverted = true
		$CPUParticles2D.set_color("#4ed4c2")
		#$CPUParticles2D.amount = $CPUParticles2D.amount * 4
		$AnimatedSprite2D.play("converted")
		
	if !converted and previousConverted:
		previousConverted = false
		$CPUParticles2D.set_color("#f82a2a")
		#$CPUParticles2D.amount = $CPUParticles2D.amount * 4
		$AnimatedSprite2D.play("default")

func process_cell(cell, collider, collision):
	if cell != null:
		var atlas = collider.get_cell_atlas_coords(0, cell)
		print(atlas)
		
		if (atlas.x == -1 or atlas.y == -1):
			return

		var blockType = blocks[atlas.x][atlas.y]
		
		if blockType == Bananoid.BlockTypes.EXPLODE:
			collider.erase_cell(0, cell) # prefiro não ter recursão infinita!
			process_cell(Vector2(cell.x, cell.y + 1), collider, collision)
			process_cell(Vector2(cell.x, cell.y - 1), collider, collision)
			process_cell(Vector2(cell.x + 1, cell.y), collider, collision)
			process_cell(Vector2(cell.x + 1, cell.y + 1), collider, collision)
			process_cell(Vector2(cell.x + 1, cell.y - 1), collider, collision)
			process_cell(Vector2(cell.x - 1, cell.y), collider, collision)
			process_cell(Vector2(cell.x - 1, cell.y + 1), collider, collision)
			process_cell(Vector2(cell.x - 1, cell.y - 1), collider, collision)
			process_cell(Vector2(cell.x, cell.y + 2), collider, collision)
			process_cell(Vector2(cell.x, cell.y - 2), collider, collision)
			process_cell(Vector2(cell.x + 2, cell.y), collider, collision)
			process_cell(Vector2(cell.x - 2, cell.y), collider, collision)
		
		if blockType == Bananoid.BlockTypes.DISC:
			spawn_discs(collision)
		
		if blockType == Bananoid.BlockTypes.SPEED:
			var player = get_tree().get_first_node_in_group("Player") as PlayerMain
			player.change_movespeed(player.movespeed + 40)
			level = Global.game_controller.current_2d_scene as Bananoid
			level.disc_speed = level.disc_speed + 20
		
		collider.erase_cell(0, cell)
	velocity = velocity.bounce(collision.get_normal())
	AudioManager.play_sound(AudioManager.SELECT_UI, 0, 0)

func spawn_discs(collision):
	var disc = createDisc(collision.get_position())
	disc.entropy = entropy
	disc.stationary = false
	Global.game_controller.add_2d_scene_child(disc)
	
	var disc2 = createDisc(Vector2(collision.get_position().x + 10, collision.get_position().y + 10))
	disc2.entropy = entropy
	disc2.stationary = false
	Global.game_controller.add_2d_scene_child(disc2)

func createDisc(position) -> HockeyDisc:
	var hockeyDisc := HockeyDiscScene.instantiate() as HockeyDisc
	hockeyDisc.global_position = position
	hockeyDisc.set_as_top_level(true)
	hockeyDisc.scale.x = 1.0
	hockeyDisc.scale.y = 1.0
	return hockeyDisc

func _find_hit_cell(tilemap: TileMap, world_pos: Vector2, travel: Vector2):
	var local_pos = tilemap.to_local(world_pos)
	var dir = tilemap.to_local(world_pos + travel) - local_pos
	var probe = local_pos + dir.normalized() * 1.0
	var cell = tilemap.local_to_map(probe)
	if tilemap.get_cell_source_id(0, cell) != -1:
		return cell
	# a sonda caiu numa célula vazia: escolhe o tile mais perto do ponto de contato
	var half = Vector2(tilemap.tile_set.tile_size) / 2.0
	var best = null
	var best_dist = INF
	for x in range(-1, 2):
		for y in range(-1, 2):
			var c = tilemap.local_to_map(local_pos) + Vector2i(x, y)
			if tilemap.get_cell_source_id(0, c) == -1:
				continue
			var tc = tilemap.map_to_local(c)
			var d = Vector2(max(abs(local_pos.x - tc.x) - half.x, 0.0),
				max(abs(local_pos.y - tc.y) - half.y, 0.0)).length()
			if d < best_dist:
				best_dist = d
				best = c
	return best

#func _on_body_entered(body):
#	if body.is_in_group("Player") and !converted:
#		var player = get_tree().get_first_node_in_group("Player") as PlayerMain
#		if player.is_dashing():
#			return
#		deal_damage_to_player(body, !parryable)
#		queue_free()		
#	if body.is_in_group("Enemy") and converted:
#		deal_damage_to_enemy(body)
#		queue_free()

#Connect and deal damage to the player
func deal_damage_to_player(player : PlayerMain, forceDamage : bool = false):
	#if (!player.attacking or forceDamage):
	var damage = DAMAGE_SMALL_BULLET if !explodable else DAMAGE_LARGE_BULLET
	player._take_damage(damage)

func deal_damage_to_enemy(enemy : EnemyMain):
	AudioManager.play_sound(AudioManager.ENEMY_HIT_DEFAULT, 0, 0)
	var damage = DAMAGE_SMALL_BULLET if !explodable else DAMAGE_LARGE_BULLET
	enemy._take_damage(damage, velocity)

func createBullets():
	for i in range(explodingBulletsQuantity):
		var angle = i * (360 / explodingBulletsQuantity)
		createBullet(angle)

func createBullet(angle: float):
	angle = deg_to_rad(angle)
	var bullet: HockeyDisc = duplicate()
	bullet.global_position = global_position
	bullet.velocity = -self.velocity
	bullet.velocity = bullet.velocity.rotated(angle)
	bullet.set_as_top_level(true)
	bullet.explodable = false
	bullet.scale.x = 0.2
	bullet.scale.y = 0.2
	bullet.parryable = parryable
	Global.game_controller.add_2d_scene_child(bullet)

#func _on_body_shape_entered(body_rid, body, body_shape_index, local_shape_index):
#	if !(body is TileMap):
#		return

#	if (explodable and !converted):
#		velocity.bounce(body)
#	queue_free()
	
func destroy():
	queue_free()
