class_name Monitor extends CharacterBody2D

@export var health = 96
signal damage

@export var move_speed := float(18)

var bullet_interval = 1

var is_phase_1 = true
var original_modulate = self.modulate

var initial_shockwaves = 0

const SHOCKWAVE_TIMER = 5
const INITIAL_SHOCKWAVE_TIMER = 1.5
const GIANT_BULLET_TIMER = 10
const FINAL_GIANT_BULLET_TIMER = 2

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

func _take_damage(amount, deathVelocity : Vector2):
	health -= amount
	emit_signal("damage", health)

func attack():
	_on_bullet_timer_timeout()

func _on_bullet_timer_timeout():
	var EnemyAttack = $AnimatedSprite2D/EnemyAttack
	EnemyAttack.start_sprite()
	#var paint_tween = create_tween()
	#await paint_tween.tween_property(self, "modulate", Color.RED, 0.2).finished
	EnemyAttack.create_bullet()
	EnemyAttack.stop_sprite()
	#var return_tween = create_tween()
	#return_tween.tween_property(self, "modulate", original_modulate, 0.1)
	#restartBulletTimer()

#func restartBulletTimer():
	##var my_random_number
	##my_random_number = rng.randf_range(bullet_interval - bullet_interval * 0.2, bullet_interval + bullet_interval * 0.2)
##	# $BulletTimer.wait_time = my_random_number
	## TODO: GAMBIARRA PRA TIRAR VARIANCIA QUE ANIMAÇAO DE ATIRAR TRAS
	#$BulletTimer.wait_time = bullet_interval - 0.2
	#$BulletTimer.autostart = true
	#$BulletTimer.start()
	#return true
