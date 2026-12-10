extends Node
class_name LevelManager
@onready var layer: TileMapLayer = $"../TileMapLayer" 
var spawnPos : Vector2
@onready var lurphyLevel : LurphyLevel = get_parent()
var levelDimensions : Vector2
@export var enemyMan : EnemyManager

enum EnemyType {MELEE, RANGED, LATCHER}
const SPAWN_WEIGHTS_START := [0.87, 0.13, 0] ## starting level has 87% melee, 13% ranged, and so on
const SPAWN_WEIGHTS_END := [0.4, 0.35, 0.25] ## last level has more of a mix

var rng := RandomNumberGenerator.new()

const BOSS_SCENE_PATH := "res://Scenes/Enemies/boss_placeholder.tscn"
const MELEE_ENEMY_SCENE_PATH := "res://Scenes/Enemies/generic_melee_enemy.tscn"
const RANGED_ENEMY_SCENE_PATH := "res://Scenes/Enemies/generic_ranged_enemy.tscn"
const LATCHER_ENEMY_SCENE_PATH := "res://Scenes/Enemies/latcher_enemy.tscn"

func _ready() -> void: rng.randomize()

func pick_enemy_type() -> int:
	var t := RunManager.depth_progress()
	var weights: Array[float] = []
	for i in SPAWN_WEIGHTS_START.size():
		weights.append(lerpf(SPAWN_WEIGHTS_START[i], SPAWN_WEIGHTS_END[i], t))
	return rng.rand_weighted(weights) ## theoretically should work? I never used rand weighted

func spawn_random_enemy(x: int, y: int) -> void:
	var pos := Vector2(x, y)
	match pick_enemy_type():
		EnemyType.MELEE: enemyMan.spawn_enemy(load(MELEE_ENEMY_SCENE_PATH), layer.map_to_local(pos))
		EnemyType.RANGED: enemyMan.spawn_enemy(load(RANGED_ENEMY_SCENE_PATH), layer.map_to_local(pos))
		EnemyType.LATCHER:
			for i in clampi(rng.randi_range(1, floori(RunManager.depth_progress() * RunManager.get_max_depth() / 2) + 1), 0, 5):
				enemyMan.spawn_enemy(load(LATCHER_ENEMY_SCENE_PATH), layer.map_to_local(Vector2(x + randi_range(-5, 5), y + randi_range(-5, 5))))

func update_level_to_levelres(levelRes: Level):
	#var t = Time.get_ticks_usec()
	var mapping = levelRes.imgMapping
	levelDimensions = (layer.map_to_local(Vector2i(mapping.mapping[0].size() - 1, mapping.mapping.size() - 1)))
	var exitZoneArray : PackedVector2Array 
	var wallCells: Array[Vector2i] = []
	for y in mapping.mapping.size():
		for x in mapping.mapping[y].size():
			var c: Color = mapping.mapping[y][x]
			match c:
				Color(0.0, 0.0, 1.0, 1.0):
					wallCells.append(Vector2i(x, y))
				Color(1.0, 1.0, 1.0, 1.0):
					%Player.position = layer.map_to_local(Vector2i(x,y))
				Color(0.0, 0.0, 0.0, 1.0):
					exitZoneArray.append(layer.map_to_local(Vector2(x, y)))
				Color(1.0, 0.0, 0.0, 1.0):
					spawn_random_enemy(x, y)
				Color(1.0, 0, 1.0, 1.0):
					var boss := enemyMan.spawn_enemy(load(BOSS_SCENE_PATH), layer.map_to_local(Vector2(x, y)), false)
					boss.died.connect(RunManager.boss_defeated)
	enemyMan.set_quota(levelRes.is_boss)
	layer.clear()
	layer.set_cells_terrain_connect(wallCells, 0, 0) # 1st 0: the terain set to use, 2nd 0: the terrain to use
	for c in wallCells:
		if layer.get_cell_source_id(c) == -1: layer.set_cell(c, 4, Vector2i(2, 2)) # build walls cuz for some reason they don't show up
	if not exitZoneArray.is_empty(): # i added this line for the boss levels specficially
		lurphyLevel.exitZoneCS.polygon = Geometry2D.convex_hull(exitZoneArray)
	#print("%d milliseconds" % ((Time.get_ticks_usec() - t) / 1000.0))
