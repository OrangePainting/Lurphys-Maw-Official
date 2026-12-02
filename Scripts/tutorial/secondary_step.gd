class_name SecondaryStep extends CountStep

## step 4 of tutorial: use your secondary attack once

func get_event_signal() -> Signal:
	return tutorial.player.secondary_attacked
