extends Node

## save all the information between runs
## scrap: currency inside run, converted to coins at run end
## coins: permanent currency, use to buy things at the home base shop

# coins: currency at home base
# scrap: currency during the run
signal coins_changed(total: int)
signal upgrade_changed(id: String, level: int)
signal weapon_unlocked(id: String)
signal loadout_changed

const SAVE_PATH := "user://save.json"
const RELIC_SLOTS := 4
const DEFUALT_PRIMARY_WEAPON := "knife"

var coins: int = 0
var tutorial_done := false

var upgrades: Dictionary = {}
var relic_inventory: Array[String] = []
var owned_weapons: Array[String] = []

var loadout_primary: String = DEFUALT_PRIMARY_WEAPON
var loadout_secondary: String = ""
var loadout_relics: Array[String] = ["", "", "", ""]

func _ready() -> void:
	owned_weapons = WeaponCatalog.get_starter_ids()
	load_game()
	LimboConsole.add_eval_input("SaveManager", self)

func add_coins(amount: int) -> void:
	if amount <= 0: return
	coins += amount
	coins_changed.emit(coins)

func try_spend(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true

func get_upgrade_level(id: String) -> int: return upgrades.get(id, 0)

func set_upgrade_level(id: String, level: int) -> void:
	upgrades[id] = level
	upgrade_changed.emit(id, level)

func add_relic(relic_name: String) -> void:
	if not relic_inventory.has(relic_name): relic_inventory.append(relic_name)

func owns_weapon(id: String) -> bool: return owned_weapons.has(id)

func unlock_weapon(id: String) -> void:
	if owned_weapons.has(id): return
	owned_weapons.append(id)
	weapon_unlocked.emit(id)

func try_buy_weapon(id: String) -> bool:
	var weapon := WeaponCatalog.get_weapon(id)
	if weapon.is_empty() or owns_weapon(id): return false
	if not try_spend(int(weapon["cost"])): return false
	unlock_weapon(id)
	save_game()
	# should we add auto equipping of the weapon??
	return true

func equip_weapon(id: String, as_primary_weapon: bool) -> void:
	if not owns_weapon(id): return
	if as_primary_weapon:
		if loadout_secondary == id: loadout_secondary = loadout_primary
		loadout_primary = id
	else:
		if loadout_primary == id:
			if loadout_secondary == "": return
			loadout_primary = loadout_secondary
		loadout_secondary = id
	save_game()
	loadout_changed.emit()

func save_game() -> void:
	var data := {
		"coins": coins,
		"tutorial_done": tutorial_done,
		"upgrades": upgrades,
		"relics": relic_inventory,
		"weapons": owned_weapons,
		"loadout_primary": loadout_primary,
		"loadout_secondary": loadout_secondary,
		"loadout_relics": loadout_relics,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("couldn't open %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not (data is Dictionary):
		push_warning("unusable save file")
		return
	
	coins = int(data.get("coins", 0))
	tutorial_done = bool(data.get("tutorial_done", false))
	
	upgrades.clear()
	var saved_upgrades: Dictionary = data.get("upgrades", {})
	for key in saved_upgrades: upgrades[String(key)] = int(saved_upgrades[key])
	
	relic_inventory.assign(data.get("relics", []))

	owned_weapons.assign(data.get("weapons", []))
	for id in WeaponCatalog.get_starter_ids(): # always add the start weapons justin case
		if not owned_weapons.has(id): owned_weapons.append(id)

	loadout_primary = String(data.get("loadout_primary", DEFUALT_PRIMARY_WEAPON))
	loadout_secondary = String(data.get("loadout_secondary", ""))

	var saved_relics: Array = data.get("loadout_relics", [])
	loadout_relics.clear()
	for i in RELIC_SLOTS:
		loadout_relics.append(String(saved_relics[i]) if i < saved_relics.size() else "")
	
	if not owns_weapon(loadout_primary): loadout_primary = DEFUALT_PRIMARY_WEAPON
	if loadout_secondary != "" and not owns_weapon(loadout_secondary): loadout_secondary = ""

func reset_save() -> void: #go back to the defaults
	if FileAccess.file_exists(SAVE_PATH): DirAccess.remove_absolute(SAVE_PATH)
	coins = 0
	tutorial_done = false
	upgrades.clear()
	relic_inventory.clear()
	owned_weapons = WeaponCatalog.get_starter_ids()
	loadout_primary = DEFUALT_PRIMARY_WEAPON
	loadout_secondary = ""
	loadout_relics.assign(["", "", "", ""])
	coins_changed.emit(coins) 
