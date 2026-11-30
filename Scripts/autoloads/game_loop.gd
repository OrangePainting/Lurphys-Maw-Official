extends Node

## to use, you would just type gameloop.begin_run() for example, 
## and it would automatically set up and load everything needed to begin a run

## need to add: freezing the game and cleaning up any things that may cause problems, like clicking while dashing
## fading to black as a transition

const SCENES := {
	"main_menu": "res://Scenes/main_menu.tscn",
	"home_base": "res://Scenes/home_base.tscn",
	"run": "res://Scenes/LurphyLevel.tscn",
	"run_end": "res://Scenes/run_end.tscn", # haven't made this scene yet
}

const MUSIC := {
	"main_menu": "",
	"home_base": "jimbattleintro",
	"tutorial": "jimbattleintro",
	"run": "jimbattleintro",
	"run_end": "jimbattleintro" # change these later to other songs, I am using jimbattleintro as a placeholder cuz it works and it's good
}

# const DEFAULT_RUN_STATS = preload("") # add
const FADE_TIME := 0.25 # should be long enough to cover the time for procedural generation
# change to be longer if not
const TRANSITION_LAYER = preload("res://Scenes/fade_transition.tscn")


var busy := false
var tutorial_clicked := false
var current_music := ""

func _ready() -> void:
	var layer := TRANSITION_LAYER.instantiate()
	add_child(layer)


# goto functions nicely go to the next scene
func start_game() -> void:
	go_home()

func go_home() -> void:
	goto("home_base")

func go_main_menu() -> void:
	goto("main_menu")

func start_run(run_stats = null) -> void:
	if busy: return
	start_run.bind()
	var run_stats = run_stats if run_stats != null else DEFAULT_RUN_STATS
	goto("run", RunManager.begin_run.bind(run_stats))
