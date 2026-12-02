class_name Monitor extends CharacterBody2D

@export var health = 20
signal damage

var damageable = false

@export var move_speed := float(18)

var bullet_interval = 1

var is_phase_1 = true
var original_modulate = self.modulate

var initial_shockwaves = 0

var giant_balls_active = false

# Called when the node enters the scene tree for the first time.
func _ready():
	$AnimatedSprite2D.play("default")
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	return
	var player = get_tree().get_nodes_in_group("Player")[0]  as CharacterBody2D
	if (self.position.distance_to(player.position) > 110.0):
		var chase_direction = player.position - self.position as Vector2

		self.velocity = chase_direction.normalized() * move_speed
		self.move_and_slide()

func attack(nota):
	_on_bullet_timer_timeout(nota)

func attack_bowling(nota):
	var EnemyAttack = $AnimatedSprite2D/EnemyAttack
	var bowling = EnemyAttack.generateBowlingBall(1.6)

func _on_bullet_timer_timeout(nota):
	var EnemyAttack = $AnimatedSprite2D/EnemyAttack
	EnemyAttack.start_sprite()
	#var paint_tween = create_tween()
	#await paint_tween.tween_property(self, "modulate", Color.RED, 0.2).finished
	EnemyAttack.create_bullet(true, nota)
	EnemyAttack.stop_sprite()
	#var return_tween = create_tween()
	#return_tween.tween_property(self, "modulate", original_modulate, 0.1)
	#restartBulletTimer()

func allow_damage():
	damageable = true

func _take_damage(amount):
	if damageable:
		#if(invincible == true || is_dead == true):
		#	return
		
		health -= amount
		#healthbar.value = health;
		
		#damage_effects()
		
		#$HealthBar.removeHealth(amount)
		
		var player = get_tree().get_first_node_in_group("Player") as PlayerMain
		player.set_trauma(amount * 0.20)
		AudioManager.play_sound(AudioManager.ENEMY_HIT_DEFAULT, 0, 0, 0.6)
		if(health <= 0):
			die()

func die():
	queue_free()
	emit_signal("die")

#func restartBulletTimer():
	##var my_random_number
	##my_random_number = rng.randf_range(bullet_interval - bullet_interval * 0.2, bullet_interval + bullet_interval * 0.2)
##	# $BulletTimer.wait_time = my_random_number
	## TODO: GAMBIARRA PRA TIRAR VARIANCIA QUE ANIMAÇAO DE ATIRAR TRAS
	#$BulletTimer.wait_time = bullet_interval - 0.2
	#$BulletTimer.autostart = true
	#$BulletTimer.start()
	#return true
