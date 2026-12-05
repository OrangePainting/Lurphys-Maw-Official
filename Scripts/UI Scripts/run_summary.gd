extends Control

# scren that shows up after the end of a run

const TITLES := {
	"win": "Survived",
	"death": "Died",
	"abandon": "Abandoned"
}

const INPUT_DELAY := 0.5

@onready var title: Label = %Title
@onready var stats: Label = %Stats
@onready var coins: Label = %Coins
@onready var continue_button: Button = %"Continue Button"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# TODO: change runmanager code to only hold the run's information, and get the result from there
	var result: Dictionary = RunManager.last_result
	title.text = TITLES.get(result.get("reason", ""), "Run over")
	stats.text = "Levels cleared: %d / %d\n
				  Scrap collected: %d\n
				  Scrap kept: %d%%\n
				  Relics kept: %d / %d" % [
		result.get("levels_cleared", 0), result.get("max_depth", 0),
		result.get("scrap", 0), roundi(result.get("rate", 0.0) * 100.0),
		result.get("relics_kept", 0), result.get("relics_found", 0),
	]
	coins.text = "%d coins (total: %d)" % [result.get("coins", 0), SaveManager.coins]
	
	continue_button.pressed.connect(GameLoop.go_home)
	continue_button.disabled = true
	await get_tree().create_timer(INPUT_DELAY).timeout
	continue_button.disabled = false
	continue_button.grab_focus() # for controller

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
