class_name Bananoid extends Stage


# Called when the node enters the scene tree for the first time.
#func _ready():
	#pass # Replace with function body.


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
