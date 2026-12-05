class_name MoveStep extends TutorialStep

# step 1 of tutorial, need to move at least 300.0 pixels

@export var distance_needed := 300.0 #px

var distance := 0.0
var last_pos := Vector2.ZERO
var last_percent := -1

func start_work() -> void:
	distance = 0.0
	last_pos = tutorial.player.global_position
	last_percent = -1
	
	var percent := mini(int(distance / distance_needed * 100.0), 100)
	if percent == last_percent: return
	last_percent = percent
	progress_happened.emit("%d%%" % percent)

func _process(delta: float) -> void:
	if is_done: return
	var pos = tutorial.player.global_position
	distance += pos.distance_to(last_pos)
	last_pos = pos
	
	var percent := mini(int(distance / distance_needed * 100.0), 100)
	if percent == last_percent: return
	last_percent = percent
	progress_happened.emit("%d%%" % percent)
	
	if distance >= distance_needed: finish()
