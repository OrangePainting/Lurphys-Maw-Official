extends Node

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")

var currentLevel : Level
var root : Root

var how_far := 0
var run_seed := -1

signal scrap_changed(total: int)

var scrap := 0

var config: RunConfig

func begin_run(run_config: RunConfig) -> void:
	config = run_config
	how_far = 0
	scrap = 0
	scrap_changed.emit(scrap)
	run_seed = randi()
	if config.start_level: currentLevel = config.start_level
	else: currentLevel = generate_level()

func generate_level() -> Level:
	var proc_gen := PROCGEN.instantiate() as CaveGenerator
	proc_gen.level_seed = (run_seed + how_far) if run_seed != -1 else -1
	proc_gen.num_enemies = 10 + how_far * 2
	var result := proc_gen.make_image(proc_gen.generate())
	proc_gen.free() # have to free before returning
	how_far += 1
	return Level.image_to_level(result)

func load_next_level():
	#if currentLevel.nextLevel == null:
		#return # TODO: add winscreen scene / homebase scene here
	currentLevel = currentLevel.nextLevel if currentLevel.nextLevel else generate_level()
	root.load_scene.call_deferred(load("res://Scenes/LurphyLevel.tscn"))

func add_scrap(amount: int) -> void:
	scrap += amount
	scrap_changed.emit(scrap)
	#print("Scrap total: ", scrap) # temporary, delete once the HUD shows it

func spend_scrap(amount: int) -> bool:
	if amount > scrap:
		return false
	scrap -= amount
	scrap_changed.emit(scrap)
	return true

func reset_run(start: Level) -> void:
	currentLevel = start
	scrap = 0
