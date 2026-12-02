class_name Bananoid extends Stage

enum BlockTypes {EXPLODE, SPEED, DISC, NONE = -1}
@export var red:BlockTypes = BlockTypes.NONE
@export var yellow:BlockTypes = BlockTypes.EXPLODE
@export var green:BlockTypes = BlockTypes.NONE
@export var cyan:BlockTypes = BlockTypes.DISC
@export var blue:BlockTypes = BlockTypes.SPEED
@export var pink:BlockTypes = BlockTypes.DISC
@export var brown:BlockTypes = BlockTypes.NONE

@export var white:BlockTypes = BlockTypes.NONE
@export var gray1:BlockTypes = BlockTypes.NONE
@export var gray2:BlockTypes = BlockTypes.NONE
@export var gray3:BlockTypes = BlockTypes.NONE
@export var orange:BlockTypes = BlockTypes.EXPLODE

var disc_speed = 300

# Called when the node enters the scene tree for the first time.
func _ready():
	$Player.change_movespeed(360)
	$Player.activate_upper_bar()
	super()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	super(delta)
	if %TileMapBananoid.get_used_cells(0).is_empty():
		finish_level()


func _on_hit_zone_body_entered(body):
	if body is HockeyDisc:
		if !level_has_more_than_one_disk():
			var player = get_tree().get_first_node_in_group("Player") as PlayerMain
			player._take_damage(2)
		else:
			body.queue_free()

func level_has_more_than_one_disk():
	var disks = 0
	for child in get_children():
		if child is HockeyDisc:
			disks = disks + 1
			if (disks > 1):
				return true
		for grandson in child.get_children():
			if grandson is HockeyDisc:
				disks = disks + 1
				if (disks > 1):
					return true
	return false
