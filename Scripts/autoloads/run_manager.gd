extends Node

## state of the run happening right now

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")
const LEVEL_SCENE := "res://Scenes/LurphyLevel.tscn"
const RELIC_DROP_EVERY := 3
const BOSS_ARENA_SIZE := Vector2i(64, 64) # in tiles? pixels? figure it out later
const MURPHY_CHANCE_INCREASE_PER_LEVEL := 0.05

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
	max_dashes = 3 + SaveManager.get_upgrade_level("extra_dash")
	
	#currentLevel = make_boss_level() # this was for testing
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
	var roll = randf()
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
	if murphy_active: #if active, undo previous murphy event and reset, cannot have back to back murphy events
		murphy_active = false
		max_dashes += event_undoes[0] #add back dash charges
		event_undoes[0] = 0 #set to 0 to indicate no dash charges have been deducted
		weapon_damage += event_undoes[1] #add back weapon damage
		event_undoes[1] = 0 #set to 0 to indicate no weapon damage has been deducted
		if event_undoes[3] != 0: #check if reveal_radius has been deducted
			real_reveal_radius = event_undoes[3] #if so reset it to previous range
			event_undoes[3] = 0 #set to 0 to indicate no reveal_radius changes
		if event_undoes[4] is Relic: #if a relic has been disabled
			RelicManager.equip_relic(event_undoes[4].displayName) #re-equip
			event_undoes[4] = 0 #set to 0 to indicate no relic is disabled
		return #end
	var rand_for_mur = randf() #roll murphy's law chance
	if rand_for_mur < cur_murphy_chance: #if hit
		var rand_mur = randi_range(0, murphy_events-1) #roll for event
		match rand_mur: #match each event
			0: #deduct 1 dash charge
				max_dashes -= 1 #changeable
				event_undoes[rand_mur] = 1
			1: #deduct 5 damage
				weapon_damage -= 5
				event_undoes[rand_mur] = 5
			2: #lose 25% health
				saved_health = player.current_health
				saved_health *= 0.75
			3: #lose minimap except immediate pixel the player is in
				event_undoes[rand_mur] = map.reveal_radius
				real_reveal_radius = 0
			4: #disable a relic for one level
				if equippedRelics.is_empty():
					pass #pass if no relics
				else: 
					var broken = randi_range(0, equippedRelics.size() -1) #roll which relic is disabled from all relics
					event_undoes[rand_mur] = equippedRelics[broken] #edit array to see which relic is disabled
					RelicManager.remove_relic(equippedRelics[broken]) #remove that relic temporarily
		cur_murphy_chance = base_murphy_chance #reset murphy chance after hitting event
		murphy_active = true #set active to true to indicate a reset next level
	else:
		event_undoes.fill(0) #fill with 0 to indicate nothing happened (redundant but honestly doesn't hurt)
		murphy_active = false #set active to false to indicate no undoes
		cur_murphy_chance += MURPHY_CHANCE_INCREASE_PER_LEVEL #increase probability of an event by 5%

func _ready()->void:
	cur_murphy_chance = base_murphy_chance #set to base chance
	event_undoes.resize(murphy_events) #set array size
	event_undoes.fill(0) #set all undoes to 0 to indicate nothing changed. 
	TieredRelics.append(Tier1Relics)
	TieredRelics.append(Tier2Relics)
	TieredRelics.append(Tier3Relics)
	TieredRelics.append(Tier4Relics)

func depth_progress() -> float:
	if config == null or config.max_depth <= 1: return 0
	return clampf(float(levels_cleared) / float(config.max_depth - 1), 0.0, 1.0) # range from 0 to 1 

func get_max_depth() -> int:
	if config == null: return 0
	return config.max_depth

func enemy_health_mult() -> float:
	if config == null: return 1.0
	return 1.0 + config.enemy_health_increase_per_level * levels_cleared

func enemy_damage_mult() -> float:
	if config == null: return 1.0
	return 1.0 + config.enemy_damage_increase_per_level * levels_cleared

##testing
#var timer:= 0.0
#func _process(delta:float)->void:
	#timer += delta
	#if timer >= 5.0:
		#generate_relic()
		#timer = 0
