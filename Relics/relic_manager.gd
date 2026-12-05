extends Node

## Manages the player's relics. Loads every relic in the game, equips relics for the current run, and
## passes gameplay events through every equipped relic.
##
## Each event has an apply function, such as [method apply_damage_taken], that is called by the player
## or level when the event happens. It calls the matching function on every equipped [Relic] in the order
## they were equipped, passing each relic's result into the next.

## The relics equipped for the current run, stored in [member RunData.equippedRelics].
var relics : Array[Relic] :
	get():
		return RunManager.equippedRelics

## The folder that every relic resource is loaded from.
const RELICS_PATH = "res://Relics/"
## Every relic in [constant RELICS_PATH], keyed by its [member Relic.displayName].
var relicsDict : Dictionary[String, Relic]

## Loads every relic resource in [constant RELICS_PATH] into [member relicsDict].
func load_relics():
	relicsDict.clear()
	for file in ResourceLoader.list_directory(RELICS_PATH):
		if not file.ends_with(".tres"):
			continue
		var relic = load(RELICS_PATH + file)
		if relic is Relic:
			relicsDict[relic.displayName] = relic
			RunManager.TieredRelics[relic.tier-1].append(relic)
			#equip_relic(relic.displayName)

## Equips the relic with the display name [param relic] for the current run.
func equip_relic(relic : String):
	if not relicsDict.has(relic):
		push_warning("unknown relic")
		return
	relics.append(relicsDict[relic])

func print_relics() -> void:
	for relic in relics:
		print(relic.displayName)

## Calls [method Relic.on_level_start] on every equipped relic.
func apply_level_start():
	for relic in relics:
		relic.on_level_start()

## Passes [param damage] through [method Relic.on_damage_taken] on every equipped relic and returns
## the damage the player should take.
func apply_damage_taken(damage : float) -> float:
	var min: float = damage
	var cur: float = damage
	for relic in relics:
		cur = relic.on_damage_taken(damage)
		if cur < min:
			min = cur
	return maxf(min, 0.0)

## Passes [param damage] through [method Relic.on_enemy_hit] on every equipped relic and returns the
## damage the enemy should take.
func apply_enemy_hit(damage : float) -> float:
	var max:float = damage
	var cur:float = damage
	for relic in relics:
		cur = relic.on_enemy_hit(damage)
		if cur > max:
			max = cur
		#print(relic.displayName, " ", max)
	return max

func apply_health_increase() ->float:
	var total: float = 0
	for relic in relics:
		total += relic.health_increase()
	return total

## Adds the RelicManager to the [LimboConsole] and loads every relic.
func _ready() -> void:
	LimboConsole.add_eval_input("RelicManager", self)
	load_relics()
