extends Node

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")

var currentLevel : Level
var root : Root
var equippedRelics: Array[Relic]
var player:Player = null
var tier2chance := 0.25 #drop chance for tier 2 relics

var how_far := 0
var run_seed := -1
var rooms_cleared := 0
var saved_health := 100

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
	#print(how_far)
	return Level.image_to_level(result)

func load_next_level():
	#if currentLevel.nextLevel == null:
		#return # TODO: add winscreen scene / homebase scene here
	currentLevel = currentLevel.nextLevel if currentLevel.nextLevel else generate_level()
	saved_health = player.current_health
	#print("saved: ", saved_health)
	rooms_cleared+=1
	if rooms_cleared%5==0:#basic relic drop and equip. Currently auto-equip. Could change for future but just use it smh we're like 1 week out
		rooms_cleared = 0
		print("Relic dropped")
		var rand1 = randf()
		var rand2 = randf()
		if rand1 <= tier2chance:
			if rand2 > 0.66:
				RelicManager.equip_relic("Sharpness II")
			elif rand2 > 0.33 && rand2 <= 0.66:
				RelicManager.equip_relic("Barncale II")
			else:
				RelicManager.equip_relic("Stronger Suit II")
		else:
			if rand2 > 0.66:
				RelicManager.equip_relic("Sharpness I")
			elif rand2 > 0.33 && rand2 <= 0.66:
				RelicManager.equip_relic("Barnacle I")
			else:
				RelicManager.equip_relic("Stronger Suit I")
		RelicManager.print_relics()
	root.load_scene.call_deferred(load("res://Scenes/LurphyLevel.tscn"))
	#print("current: ", player.current_health)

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
