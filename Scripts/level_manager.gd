extends Node
class_name LevelManager
@onready var layer: TileMapLayer = $"../TileMapLayer" 
var spawnPos : Vector2
@onready var lurphyLevel : LurphyLevel = get_parent()
var levelDimensions : Vector2
@export var enemyMan : EnemyManager


const BOSS_SCENE_PATH := "res://Scenes/Enemies/boss_placeholder.tscn"
const MELEE_ENEMY_SCENE_PATH := "res://Scenes/Enemies/generic_melee_enemy.tscn"
const RANGED_ENEMY_SCENE_PATH := "res://Scenes/Enemies/generic_ranged_enemy.tscn"
const LATCHER_ENEMY_SCENE_PATH := "res://Scenes/Enemies/latcher_enemy.tscn"

func update_level_to_levelres(levelRes : Level):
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
					if randf() < 0.5: enemyMan.spawn_enemy(load(MELEE_ENEMY_SCENE_PATH), layer.map_to_local(Vector2(x,y)))
					elif randf() < 0.8: enemyMan.spawn_enemy(load(RANGED_ENEMY_SCENE_PATH), layer.map_to_local(Vector2(x,y)))
					else:
						for i in range(3):
							enemyMan.spawn_enemy(load(LATCHER_ENEMY_SCENE_PATH), layer.map_to_local(Vector2(x + randi_range(-5, 5),y + randi_range(-5, 5))))
				Color(1.0, 0, 1.0, 1.0):
					var boss := enemyMan.spawn_enemy(load(BOSS_SCENE_PATH), layer.map_to_local(Vector2(x, y)))
					boss.died.connect(RunManager.boss_defeated)
	layer.clear()
	layer.set_cells_terrain_connect(wallCells, 0, 0) # 1st 0: the terain set to use, 2nd 0: the terrain to use
	for c in wallCells:
		if layer.get_cell_source_id(c) == -1: layer.set_cell(c, 4, Vector2i(2, 2)) # build walls cuz for some reason they don't show up
	if not exitZoneArray.is_empty(): # i added this line for the boss levels specficially
		lurphyLevel.exitZoneCS.polygon = Geometry2D.convex_hull(exitZoneArray)
	#print("%d milliseconds" % ((Time.get_ticks_usec() - t) / 1000.0))
