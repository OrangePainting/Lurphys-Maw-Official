class_name PrimaryStep extends CountStep

# step 3 of the tutorial: use your primary attack once

func get_event_signal() -> Signal:
	return tutorial.player.primary_attacked
