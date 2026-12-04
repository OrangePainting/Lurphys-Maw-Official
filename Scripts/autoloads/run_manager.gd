extends Node

const PROCGEN := preload("res://Levels/ProcGen/ProcGen.tscn")

var currentLevel : Level
var root : Root
var equippedRelics: Array[Relic]
var Tier1Relics: Array[Relic]
var Tier2Relics: Array[Relic]
var Tier3Relics: Array[Relic]
var Tier4Relics: Array[Relic]
var TieredRelics: Array[Array]
var player:Player = null
var tier1chance := 0.5 #drop chance for tier 1 relics
var tier2chance := 0.8 
var tier3chance := 0.95
var murphy_events := 4 #change for more implemented events
var event_undoes = []     

var UIManager: Node = null
var how_far := 0
var run_seed := -1
var rooms_cleared := 0
var saved_health := 100
const base_murphy_chance := 1.0
var cur_murphy_chance
const murphy_chance_per_room := 0.05 #can be changed, just immutable
var murphy_active := false
var generic_weapon: Node = null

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
	if !murphy_active:
		cur_murphy_chance += murphy_chance_per_room
		murphys_event()
	else:
		murphy_active = false
		if event_undoes[0] != 0:
			player.dash_max_charges += event_undoes[0]
			event_undoes[0] = 0
		if event_undoes[1] != 0:
			generic_weapon.damage += event_undoes[1]
			event_undoes[1] = 0
		if event_undoes[3] != 0:
			RelicManager.equip_relic(event_undoes[3])
			event_undoes[3] = 0
	root.load_scene.call_deferred(load("res://Scenes/LurphyLevel.tscn"))
	#print("current: ", player.current_health)

func add_scrap(amount: int) -> void:
	scrap += amount
	scrap_changed.emit(scrap)

func spend_scrap(amount: int) -> bool:
	if amount > scrap:
		return false
	scrap -= amount
	scrap_changed.emit(scrap)
	return true

func reset_run(start: Level) -> void:
	currentLevel = start
	scrap = 0

func murphys_event() -> void:
	var rand = randf()
	if rand < cur_murphy_chance:
		print("Murphy's Law Activated!")
		var rand_mur = randf()
		if rand_mur < 1/murphy_events:
			print("Less Dashes")
			player.dash_max_charges -= 1 #changeable
			event_undoes[0] = 1
		elif rand_mur > 1/murphy_events && rand_mur < 2/murphy_events:
			print("Less Damage")
			generic_weapon.damager -= 5
			event_undoes[1] = 5
		elif rand_mur > 2/murphy_events && rand_mur < 3/murphy_events:
			print("Take Damage")
			player.current_health -= player.current_health/4 #strict vals can change
		else:
			print("Break relic")
			if equippedRelics.is_empty():
				print("Lucky!")
			else:
				var broken = randi_range(0, equippedRelics.size() -1)
				event_undoes[3] = equippedRelics[broken].displayName #TODO: HOLY S I NEED TO STOP USING NUMBERS BUT NO TIME
				RelicManager.remove_relic(equippedRelics[broken].displayName)
				
		cur_murphy_chance = base_murphy_chance
		murphy_active = true
	else:
		event_undoes[3] = 0
		murphy_active = false

func _ready()->void:
	cur_murphy_chance = base_murphy_chance
	event_undoes.resize(murphy_events)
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
