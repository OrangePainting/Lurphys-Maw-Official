extends Node

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")

var currentLevel : Level
var root : Root
var equippedRelics: Array[Relic]
var player:Player = null

var how_far := 0
var run_seed := -1
var rooms_cleard := 0
var saved_health := 100

signal scrap_changed(total: int)

var scrap := 0

func start_run() -> void:
	how_far = 0
	run_seed = randi()
	currentLevel = generate_level()
	root.load_scene.call_deferred(load("res://Scenes/LurphyLevel.tscn"))

func generate_level() -> Level:
	var proc_gen := PROCGEN.instantiate() as CaveGenerator
	proc_gen.level_seed = (run_seed + how_far) if run_seed != -1 else -1
	proc_gen.num_enemies = 10 + how_far * 2
	var result := proc_gen.make_image(proc_gen.generate())
	proc_gen.free() # have to free before returning
	how_far += 1
	#print(how_far)
	return Level.image_to_level(result)

func load_next_level():
	#if currentLevel.nextLevel == null:
		#return # TODO: add winscreen scene / homebase scene here
	currentLevel = currentLevel.nextLevel if currentLevel.nextLevel else generate_level()
	saved_health = player.current_health
	print("saved: ", saved_health)
	root.load_scene.call_deferred(load("res://Scenes/LurphyLevel.tscn"))
	player.current_health = saved_health
	print("current: ", player.current_health)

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
