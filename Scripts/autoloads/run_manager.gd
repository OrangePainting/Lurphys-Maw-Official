extends Node

## state of the run happening right now

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")
const LEVEL_SCENE := preload("res://Scenes/LurphyLevel.tscn")
const RELIC_DROP_EVERY := 3
const BOSS_ARENA_SIZE := Vector2i(64, 64) # in tiles? pixels? figure it out later

signal scrap_changed(total: int)

var currentLevel : Level
var root : Root
var equippedRelics: Array[Relic]
var Tier1Relics: Array[Relic]
var Tier2Relics: Array[Relic]
var Tier3Relics: Array[Relic]
var Tier4Relics: Array[Relic]
var TieredRelics: Array[Array]
var player: Player = null
var tier1chance := 0.5 #drop chance for tier 1 relics
var tier2chance := 0.8 
var tier3chance := 0.95

var run_relics: Array[String] = [] # relics found this run, lost on death/quitting
var relic_popup_pending := false # when a relic drops, show relic acquired

var UIManager: Node = null
var how_far := 0
var run_seed := -1
var rooms_cleared := 0
var saved_health := -1.0 # -1.0 means start at max health

var scrap := 0

var config: RunConfig
var in_run := false
var levels_cleared := 0

var last_result: Dictionary = {} # at end of run, data for last result to be used for later


func begin_run(run_config: RunConfig) -> void:
	config = run_config
	in_run = true
	run_seed = randi()
	how_far = 0
	levels_cleared = 0
	saved_health = -1.0
	relic_popup_pending = false
	scrap = 0
	scrap_changed.emit(scrap)
	
	run_relics.clear()
	equippedRelics.clear()
	for relic in SaveManager.loadout_relics:
		if relic != "": equippedRelics.append(relic)
		
	currentLevel = config.start_level if config.start_level else generate_level()

func generate_level() -> Level:
	var proc_gen := PROCGEN.instantiate() as CaveGenerator
	proc_gen.level_seed = (run_seed + how_far) if run_seed != -1 else -1
	proc_gen.num_enemies = 10 + how_far * 2
	var result := proc_gen.make_image(proc_gen.generate())
	proc_gen.free() # have to free before returning
	how_far += 1
	#print(how_far)
	return Level.image_to_level(result)

## placeholder boss level
func make_boss_level() -> Level:
	var img := Image.create(BOSS_ARENA_SIZE.x, BOSS_ARENA_SIZE.y, false, Image.FORMAT_RGB8)
	img.fill(CaveGenerator.WATER_COLOR)
	
	for x in BOSS_ARENA_SIZE.x:
		img.set_pixel(x, 0, CaveGenerator.WALL_COLOR)
		img.set_pixel(x, BOSS_ARENA_SIZE.y - 1, CaveGenerator.WALL_COLOR)
	
	for y in BOSS_ARENA_SIZE.y:
		img.set_pixel(0, y, CaveGenerator.WALL_COLOR)
		img.set_pixel(BOSS_ARENA_SIZE.x - 1, 0, CaveGenerator.WALL_COLOR)
	
	return null

func generate_relic():
	print("Relic dropped")
	var rand1 = randf()
	print("rand1: ", rand1)
	var rand2: int
	UIManager.relic_text()
	if rand1 > tier3chance:
		rand2 = randi_range(0, TieredRelics[3].size()-1)
		RelicManager.equip_relic(TieredRelics[3][rand2].displayName)
		UIManager.setItem(((equippedRelics.size()-1) % 4), TieredRelics[3][rand2].image, TieredRelics[3][rand2].description)
	elif rand1 > tier2chance && rand1 < tier3chance:
		rand2 = randi_range(0, TieredRelics[2].size()-1)
		RelicManager.equip_relic(TieredRelics[2][rand2].displayName)
		UIManager.setItem(((equippedRelics.size()-1) % 4), TieredRelics[2][rand2].image, TieredRelics[2][rand2].description)
	elif rand1 > tier1chance && rand1 < tier2chance:
		rand2 = randi_range(0, TieredRelics[1].size()-1)
		RelicManager.equip_relic(TieredRelics[1][rand2].displayName)
		UIManager.setItem(((equippedRelics.size()-1) % 4), TieredRelics[1][rand2].image, TieredRelics[1][rand2].description)
	else :
		rand2 = randi_range(0, TieredRelics[0].size()-1)
		RelicManager.equip_relic(TieredRelics[0][rand2].displayName)
		UIManager.setItem(((equippedRelics.size()-1) % 4), TieredRelics[0][rand2].image, TieredRelics[0][rand2].description)
	RelicManager.print_relics()
	print("rand2: ", rand2)

func load_next_level():
	#if currentLevel.nextLevel == null:
		#return # TODO: add winscreen scene / homebase scene here
	currentLevel = currentLevel.nextLevel if currentLevel.nextLevel else generate_level()
	saved_health = player.current_health
	#print("saved: ", saved_health)
	rooms_cleared+=1
	if rooms_cleared==3:#basic relic drop and equip. Currently auto-equip. Could change for future but just use it smh we're like 1 week out
		rooms_cleared = 0
		generate_relic()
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

func _ready()->void:
	TieredRelics.append(Tier1Relics)
	TieredRelics.append(Tier2Relics)
	TieredRelics.append(Tier3Relics)
	TieredRelics.append(Tier4Relics)

##testing
#var timer:= 0.0
#func _process(delta:float)->void:
	#timer += delta
	#if timer >= 5.0:
		#generate_relic()
		#timer = 0
