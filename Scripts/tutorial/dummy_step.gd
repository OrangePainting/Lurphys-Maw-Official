class_name DummyStep extends CountStep

## step 5 of tutorial: hit the dummy at least once

func _init() -> void:
	count_needed = 3

func get_event_signal() -> Signal:
	return tutorial.dummy.hit
