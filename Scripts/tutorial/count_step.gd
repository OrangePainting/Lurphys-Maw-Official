class_name CountStep extends TutorialStep

## base class for: "do a step N times"

@export var count_needed := 2

var current_count = 0

# the way to choose what signal should be used to count as a valid count
func get_event_signal() -> Signal: return Signal()

func start_work() -> void:
	current_count = 0
	var signl := get_event_signal()
	if signl.is_null():
		print("signal returned nothing")
		return
	signl.connect(on_event)
	progress_happened.emit("%d/%d" % [mini(current_count, count_needed), count_needed])

func stop_work() -> void:
	var signl := get_event_signal()
	if not signl.is_null() and signl.is_connected(on_event):
		signl.disconnect(on_event)

func on_event(optional_arg = null) -> void:
	if is_done: return
	current_count += 1
	progress_happened.emit("%d/%d" % [mini(current_count, count_needed), count_needed])
	if current_count >= count_needed: finish()
