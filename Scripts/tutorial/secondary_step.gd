class_name SecondaryStep extends CountStep

## step 4 of tutorial: use your secondary attack once

@export var backup_weapon: PackedScene

var tutorial_equip_flag := false

func get_event_signal() -> Signal:
	return tutorial.player.secondary_attacked

func start_work() -> void:
	if tutorial.player.secondary_weapon == null and backup_weapon != null:
		tutorial.player.equip_secondary(backup_weapon)
		tutorial_equip_flag = true
	super()

func stop_work() -> void:
	super()
	if tutorial_equip_flag:
		tutorial.player.equip_secondary(null)
		tutorial_equip_flag = false
