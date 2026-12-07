extends Node

## state of the run happening right now

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")
const LEVEL_SCENE := "res://Scenes/LurphyLevel.tscn"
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
var murphy_events := 5 #change for more implemented events
var event_undoes = []     
var cur_murphy_chance
var base_murphy_chance := 0.25
var murphy_active := false
var generic_weapon: Weapon = null
var map: Minimap = null
var real_reveal_radius := 14.0
var max_dashes := 3
var weapon_damage := 10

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
		if relic != "": RelicManager.equip_relic(relic)
		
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
	var img := Image.create(BOSS_ARENA_SIZE.x, BOSS_ARENA_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(CaveGenerator.WATER_COLOR)
	
	for x in BOSS_ARENA_SIZE.x:
		img.set_pixel(x, 0, CaveGenerator.WALL_COLOR)
		img.set_pixel(x, BOSS_ARENA_SIZE.y - 1, CaveGenerator.WALL_COLOR)
	
	for y in BOSS_ARENA_SIZE.y:
		img.set_pixel(0, y, CaveGenerator.WALL_COLOR)
		img.set_pixel(BOSS_ARENA_SIZE.x - 1, y, CaveGenerator.WALL_COLOR)
	
	img.set_pixel(8, floori(BOSS_ARENA_SIZE.y / 2.0), CaveGenerator.START_COLOR)
	img.set_pixel(BOSS_ARENA_SIZE.x - 12, floori(BOSS_ARENA_SIZE.y / 2.0), CaveGenerator.BOSS_COLOR)
	
	var level := Level.image_to_level(img)
	level.is_boss = true
	
	return level

func generate_relic():
	print("Relic dropped")
	
	var roll = randf()
	print("roll: ", roll)
	var tier := 3 if roll > tier3chance else 2 if roll > tier2chance else 1 if roll > tier1chance else 0
	
	while tier > 0 and TieredRelics[tier].is_empty(): tier -= 1
	if TieredRelics[tier].is_empty(): return
	var relic: Relic = TieredRelics[tier].pick_random()
	RelicManager.equip_relic(relic.displayName)
	run_relics.append(relic.displayName)
	relic_popup_pending = true

func load_next_level():
	#if currentLevel.nextLevel == null:
		#return # TODO: add winscreen scene / homebase scene here
	if GameLoop.is_busy(): return
	
	if not in_run or currentLevel.is_boss: return
	
	levels_cleared += 1
	saved_health = player.current_health
	
	if levels_cleared % RELIC_DROP_EVERY == 0: generate_relic()
	murphys_event()
	GameLoop.goto("run", advance_level)
	#print("current: ", player.current_health)

func advance_level() -> void:
	if levels_cleared >= config.max_depth:
		currentLevel = make_boss_level()
	elif currentLevel.nextLevel:
		currentLevel = currentLevel.nextLevel
	else:
		currentLevel = generate_level()

func boss_defeated() -> void:
	if not in_run: return
	await get_tree().create_timer(1.5).timeout
	end_run("win")

func end_run(reason: String) -> void:
	if not in_run: return
	in_run = false
	
	var rate := config.save_scrap_rate(reason)
	var new_coins := floori(scrap * config.scrap_conversion_rate * rate)
	SaveManager.add_coins(new_coins)
	
	var relics_got := 0
	if reason == "win":
		for relic_name in run_relics: SaveManager.add_relic(relic_name)
		relics_got = run_relics.size()
	
	last_result = {
		"reason": reason,
		"levels_cleared": levels_cleared,
		"max_depth": config.max_depth,
		"scrap": scrap,
		"rate": rate,
		"coins": new_coins,
		"relics_found": run_relics.size(),
		"relics_got": relics_got,
	}
	
	scrap = 0
	scrap_changed.emit(scrap)
	equippedRelics.clear()
	run_relics.clear()
	saved_health = -1.0
	SaveManager.save_game()
	GameLoop.goto("run_end")

func add_scrap(amount: int) -> void:
	scrap += amount
	scrap_changed.emit(scrap)

func spend_scrap(amount: int) -> bool:
	if amount > scrap: return false
	scrap -= amount
	scrap_changed.emit(scrap)
	return true

func reset_run(start: Level) -> void:
	currentLevel = start
	scrap = 0

func murphys_event() -> void:
	if murphy_active:
		print("undoing murphy")
		murphy_active = false
		max_dashes += event_undoes[0]
		event_undoes[0] = 0
		weapon_damage += event_undoes[1]
		event_undoes[1] = 0
		if event_undoes[3] != 0:
			real_reveal_radius = event_undoes[3]
			event_undoes[3] = 0
		if event_undoes[4] is Relic:
			RelicManager.equip_relic(event_undoes[4].displayName)
			event_undoes[4] = 0
		return
	var rand_for_mur = randf()
	if rand_for_mur < cur_murphy_chance:
		print("Murphy's Law Activated!")
		var rand_mur = randi_range(0, murphy_events-1)
		print(rand_mur)
		match rand_mur:
			0:
				print("Less Dashes")
				max_dashes -= 1 #changeable
				event_undoes[rand_mur] = 1
			1:
				print("less Damage")
				weapon_damage -= 5
				event_undoes[rand_mur] = 5
			2: 
				print("Take Damage")
				saved_health = player.current_health
				saved_health *= 0.75
			3:
				print("Lose Minimap")
				event_undoes[rand_mur] = map.reveal_radius
				real_reveal_radius = 0
			4:
				print("Disable Relic")
				if equippedRelics.is_empty():
					print("Lucky!")
				else:
					var broken = randi_range(0, equippedRelics.size() -1)
					event_undoes[rand_mur] = equippedRelics[broken] #TODO: HOLY S I NEED TO STOP USING NUMBERS BUT NO TIME
					RelicManager.remove_relic(equippedRelics[broken])
					print(event_undoes[4])				
		cur_murphy_chance = base_murphy_chance
		murphy_active = true
	else:
		event_undoes.fill(0)
		murphy_active = false

func _ready()->void:
	cur_murphy_chance = base_murphy_chance
	event_undoes.resize(murphy_events)
	event_undoes.fill(0)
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
