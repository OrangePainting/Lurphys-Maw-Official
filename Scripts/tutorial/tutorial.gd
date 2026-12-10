class_name Tutorial
extends Node

signal finished(skipped: bool)

# this ui needs to be made first, otherwise we cannot fill it out with prompts
@export var prompt_ui: TutorialPrompt

var player: Player
var dummy: TrainingDummy
var portal: Interactable
var upgrade_shop: Interactable
var weapon_shop: Interactable

var steps: Array[TutorialStep] = []
var index := -1
var completed := false

func setup(plyr: Player, trainingdummy: TrainingDummy, prtl: Interactable, upgrade_shp: Interactable, weapon_shp: Interactable) -> void:
	player = plyr
	dummy = trainingdummy
	portal = prtl
	upgrade_shop = upgrade_shp
	weapon_shop = weapon_shp
	for child in get_children():
		if child is TutorialStep: steps.append(child)
	next()

func next() -> void:
	if completed: return
	if index >= 0: steps[index].stop()
	index += 1
	if index >= steps.size():
		finish(false)
		return
	var current_step := steps[index]
	current_step.completed.connect(on_step_completed, CONNECT_ONE_SHOT)
	prompt_ui.show_step(current_step)
	current_step.start(self)

func on_step_completed() -> void:
	if index < steps.size() - 1: await prompt_ui.flash_done()
	next()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("SkipTutorial"): finish(true)

func finish(skipped := false) -> void:
	if completed: return
	completed = true
	
	if index >= 0 and index < steps.size(): steps[index].stop()
	portal.enabled = true
	upgrade_shop.enabled = true
	weapon_shop.enabled = true
	SaveManager.tutorial_done = true
	SaveManager.save_game()
	finished.emit(skipped)
	queue_free()
