class_name ScrapStep extends TutorialStep

## step 6 of tutorial: collect some scrap

@export var amount := 3

var last_scrap_amount := 0
var current_scrap_amount := 0

func start_work() -> void:
	last_scrap_amount = RunManager.scrap
	current_scrap_amount = 0
	RunManager.scrap_changed.connect(on_scrap_collected)
	ScrapSpawner.spawn(tutorial.get_parent(), tutorial.dummy.global_position, amount)
	progress_happened.emit("0/%d" % amount)

func on_scrap_collected(total: int) -> void:
	if is_done: return
	# only doing this because of how scrap_changed is implemented rn
	current_scrap_amount += total - last_scrap_amount
	last_scrap_amount = total
	progress_happened.emit("%d/%d" % [mini(current_scrap_amount, amount), amount])
	if current_scrap_amount >= amount: finish()

func stop_work() -> void:
	if RunManager.scrap_changed.is_connected(on_scrap_collected):
		RunManager.scrap_changed.disconnect(on_scrap_collected)
	RunManager.spend_scrap(mini(current_scrap_amount, RunManager.scrap)) # remove the scrap you collected
	for child in tutorial.get_parent().get_children(): #💀
		if child is Scrap: child.queue_free()
