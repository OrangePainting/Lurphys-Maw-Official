extends Node

## to use, you would just type gameloop.begin_run() for example, 
## and it would automatically set up and load everything needed to begin a run

## need to add: freezing the game and cleaning up any things that may cause problems, like clicking while dashing
## fading to black as a transition

const SCENES := {
	"main_menu": "res://Scenes/main_menu.tscn",
	"home_base": "res://Scenes/home_base.tscn",
	"run": "res://Scenes/LurphyLevel.tscn",
	"run_end": "res://Scenes/run_summary.tscn"
}

const MUSIC := {
	"main_menu": "main_menu",
	"home_base": "jimbattleintro",
	"tutorial": "jimbattleintro",
	"run": "battle",
	"boss": "bossmusicintro",
	"run_end": "jimbattleintro" # change these later to other songs, I am using jimbattleintro as a placeholder cuz it works and it's good
}

const DEFAULT_RUN_STATS = preload("res://Data/runs/normal_run.tres") # add
const FADE_TIME := 0.25 # should be long enough to cover the time for procedural generation
# change to be longer if not
const TRANSITION_LAYER = preload("res://Scenes/fade_transition.tscn")


var busy := false
var tutorial_clicked := false
var current_music := ""
var layer: CanvasLayer

func _ready() -> void:
	layer = TRANSITION_LAYER.instantiate()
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
	var stats = run_stats if run_stats != null else DEFAULT_RUN_STATS
	goto("run", RunManager.begin_run.bind(stats))

func start_tutorial() -> void:
	tutorial_clicked = true
	go_home()

func check_tutorial_click() -> bool:
	var clicked := tutorial_clicked
	tutorial_clicked = false
	return clicked

func is_busy() -> bool: return busy

# play a specific music that we ask it to
func play_music(id: String) -> void:
	var music: String = MUSIC.get(id, "")
	if music == "" or music == current_music: return
	current_music = music
	MusicManager.switch_to(music)

# go to a scene that we want, ex: after done in home base, we call go to the run (LurphyLevel)
func goto(id: String, func_to_run_async: Callable = Callable()) -> void:
	if busy:
		push_warning("ignored the goto in gameloop since we are already transitioning")
		return
	if not SCENES.has(id): # do we need a warning here?
		return
	busy = true
	
	get_tree().paused = true
	Engine.time_scale = 1.0
	# kind of the lock architecture, where we don't let any mouse presses happen while transitioning
	# layer.get_child(0) is the fade transition, def can be improved in terms of code
	layer.get_child(0).mouse_filter = Control.MOUSE_FILTER_STOP
	await fade_to(1.0)
	
	if func_to_run_async.is_valid(): func_to_run_async.call()
	
	play_music(get_music_id(id))
	RunManager.root.load_scene(load(SCENES[id]))
	await get_tree().process_frame
	
	await fade_to(0.0)
	get_tree().paused = false
	layer.get_child(0).mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false

func get_music_id(id: String) -> String: # this is specifically only for boss music lmao
	if id == "run" and RunManager.currentLevel.is_boss:
		return "boss"
	return id

func fade_to(opacity: float) -> void:
	var tween := create_tween()
	tween.set_ignore_time_scale(true)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(layer.get_child(0), "color:a", opacity, FADE_TIME)
	await tween.finished
