class_name TutorialStep extends Node

signal progress_happened(text: String)
signal completed

@export_multiline var prompt := "" ## ex: {move} {dash} {attac}

var tutorial: Tutorial
var is_done = false

func _ready() -> void: set_process(false)

func start(tuto: Tutorial) -> void:
	tutorial = tuto
	is_done = false
	set_process(true)
	start_work()

func stop() -> void:
	set_process(false)
	stop_work()

func finish() -> void:
	set_process(false)
	is_done = true
	completed.emit()

# these will be extended, and we will just make scripts for each specific step
func start_work() -> void: pass 
func stop_work() -> void: pass
