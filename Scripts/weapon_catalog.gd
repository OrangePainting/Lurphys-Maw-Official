class_name WeaponCatalog

## master list of weapons, used for show and loadout menu
## id, name, description, path to scene, start weapon or nah, cost to buy at shop

# knife is the starter, and it's the player's default weapon
const ALL: Array[Dictionary] = [
	{
		"id": "knife", "name": "Knife", "description": "Knife",
		"scene": "res://Scenes/Weapons/knife.tscn", "starter": true, "cost": 0,
	},
	{
		"id": "harpoon", "name": "Harpoon", "description": "Harpoon",
		"scene": "res://Scenes/Weapons/harpoon.tscn", "starter": true, "cost": 0,
	},
	{
		"id": "shield", "name": "Shield", "description": "Shield",
		"scene": "res://Scenes/Weapons/shield.tscn", "starter": false, "cost": 60,
	},
	{
		"id": "anchor", "name": "Anchor", "description": "anchor",
		"scene": "res://Scenes/Weapons/anchor.tscn", "starter": false, "cost": 100,
	},
	{
		"id": "trident", "name": "Trident", "description": "Trident",
		"scene": "res://Scenes/Weapons/trident.tscn", "starter": false, "cost": 150,
	},
	{
		"id": "torpedo_launcher", "name": "Torpedo Launcher", "description": "Torpedo launcher",
		"scene": "res://Scenes/Weapons/torpedo_launcher.tscn", "starter": false, "cost": 200,
	},
]

# ids of all the start weapons
static func get_starter_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in ALL: if entry["starter"]: ids.append(String(entry["id"]))
	return ids

static func get_weapon(id: String) -> Dictionary:
	for entry in ALL: if String(entry["id"]) == id: return entry
	return {}

static func get_weapon_scene(id: String) -> PackedScene:
	var entry = get_weapon(id)
	if entry.is_empty(): return null
	return load(entry["scene"]) as PackedScene
