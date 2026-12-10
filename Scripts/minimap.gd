class_name Minimap extends Control

## Minimap in the bottom right during a run.
## Shows the whole level shrunk to fit, with fog of war over unexplored parts.
## Always shows the player and the exit zone. Enemies only show in explored parts.
## Only reads from the level, it doesn't change anything in it.

const FOG_SHADER := preload("res://Scripts/Shaders/minimap_fog.gdshader")
@export var level: LurphyLevel
@export var map: TextureRect # the level picture, fog shader goes on this
@export var markers: Control # player, exit and enemy dots get drawn on this

@export_group("Fog of War")
@export var reveal_radius:= 14 ## tiles around the player that count as explored

@export_group("Look")
@export var padding := 6.0 ## space between the frame and the map
@export var water_color := Color(0.1, 0.24, 0.36, 0.92)
@export var wall_color := Color(0.55, 0.78, 0.86, 1.0)
@export var fog_color := Color(0.01, 0.02, 0.05, 1)
@export var player_color := Color.WHITE
@export var exit_color := Color(1.0, 0.82, 0.25, 1.0)
@export var enemy_color := Color(1.0, 0.3, 0.3, 1.0)
@export var player_dot_size := 3.0
@export var enemy_dot_size := 2.5
@export var exit_locked_color := Color(0.5, 0.5, 0.5, 0.8)

@export_group("Transparnecy")
@export var fade_strength := 0.5 ## range is 0 to 1
@export var fade_speed := 10.0
@export var fade_range := 50.0 ##px

var layer: TileMapLayer
var tile_size := Vector2(16, 16)
var grid_size := Vector2i.ZERO # level size in tiles
var map_scale := 1.0 # minimap pixels per tile
var fog_image: Image
var fog_texture: ImageTexture
var last_player_cell := Vector2i(-1, -1)
var is_built := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reveal_radius = RunManager.real_reveal_radius #use RunManager radius since map is reloaded per level
	RunManager.map = self
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if level == null:
		push_warning("Minimap: level isn't set")
		return
	# children are ready before their parents, so wait for the level to finish building
	if not level.is_node_ready(): await level.ready
	build()

## makes the map picture and the fog from the level's tiles
func build() -> void:
	layer = level.levelMan.layer
	tile_size = Vector2(layer.tile_set.tile_size)
	grid_size = get_grid_size()
	if grid_size.x <= 0 or grid_size.y <= 0: return

	map.texture = ImageTexture.create_from_image(make_map_image())

	fog_image = Image.create_empty(grid_size.x, grid_size.y, false, Image.FORMAT_L8) # starts all black (unexplored)
	fog_texture = ImageTexture.create_from_image(fog_image)

	var material := ShaderMaterial.new()
	material.shader = FOG_SHADER
	material.set_shader_parameter("fog_mask", fog_texture)
	material.set_shader_parameter("fog_color", fog_color)
	map.material = material

	markers.draw.connect(draw_markers)
	resized.connect(fit_to_box)
	fit_to_box()
	is_built = true

## the level's size in tiles, from the level image (same thing LevelManager reads)
func get_grid_size() -> Vector2i:
	var level_res: Level = level.levelRes
	if level_res and level_res.imgMapping and level_res.imgMapping.img:
		return level_res.imgMapping.img.get_size()
	return layer.get_used_rect().end

## one pixel per tile: water everywhere, wall color where there's a tile
func make_map_image() -> Image:
	var image := Image.create_empty(grid_size.x, grid_size.y, false, Image.FORMAT_RGBA8)
	image.fill(water_color)
	for cell in layer.get_used_cells():
		if is_in_grid(cell): image.set_pixelv(cell, wall_color)
	return image

## shrinks the whole level to fit inside the box and centers it
func fit_to_box() -> void:
	var box := size - Vector2(padding, padding) * 2.0
	map_scale = minf(box.x / grid_size.x, box.y / grid_size.y)
	var map_size := Vector2(grid_size) * map_scale
	var map_pos := Vector2(padding, padding) + (box - map_size) / 2.0
	map.position = map_pos
	map.size = map_size
	markers.position = map_pos
	markers.size = map_size

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_built: return
	update_fade(delta)
	var player := level.player as Node2D
	if is_instance_valid(player):
		var player_cell := Vector2i(world_to_grid(player.global_position).floor())
		if player_cell != last_player_cell: # only update the fog when the player moves to a new tile
			reveal_around(player_cell)
			last_player_cell = player_cell
	markers.queue_redraw()


func update_fade(delta: float) -> void:
	var player := level.player as Node2D
	if not is_instance_valid(player): return
	
	var player_screen_pos := player.get_global_transform_with_canvas().origin # get the screen pos
	var player_behind_minimap := get_global_rect().grow(fade_range).has_point(player_screen_pos)
	modulate.a = lerpf(modulate.a, fade_strength if player_behind_minimap else 1.0, 1.0 - exp(-fade_speed * delta))

## marks every tile within reveal_radius of the cell as explored
func reveal_around(cell: Vector2i) -> void:
	var changed := false
	for y in range(cell.y - reveal_radius, cell.y + reveal_radius + 1):
		for x in range(cell.x - reveal_radius, cell.x + reveal_radius + 1):
			if not is_in_grid(Vector2i(x, y)): continue
			if (x - cell.x) * (x - cell.x) + (y - cell.y) * (y - cell.y) > reveal_radius * reveal_radius: continue
			if fog_image.get_pixel(x, y).r < 1.0:
				fog_image.set_pixel(x, y, Color.WHITE)
				changed = true
	if changed: fog_texture.update(fog_image)

func is_explored(grid_pos: Vector2) -> bool:
	var cell := Vector2i(grid_pos.floor())
	return is_in_grid(cell) and fog_image.get_pixelv(cell).r > 0.5

func is_in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size.x and cell.y < grid_size.y

## world position -> tile position (with decimals, so dots move smoothly)
func world_to_grid(world_pos: Vector2) -> Vector2:
	return layer.to_local(world_pos) / tile_size

## world position -> position on the minimap
func world_to_map(world_pos: Vector2) -> Vector2:
	return world_to_grid(world_pos) * map_scale

## runs whenever markers redraws (every frame)
func draw_markers() -> void:
	draw_exit()
	draw_enemies()
	draw_player()

func is_exit_unlocked() -> bool:
	var enemy_man := level.levelMan.enemyMan
	return enemy_man == null or enemy_man.is_quota_met()

func draw_exit() -> void:
	var exit_shape := level.exitZoneCS
	if exit_shape == null or exit_shape.polygon.is_empty(): return # cuz boss levels don't have an exit

	var points := PackedVector2Array()
	for point in exit_shape.polygon:
		var map_point := world_to_map(exit_shape.to_global(point))
		if points.is_empty() or not points[points.size() - 1].is_equal_approx(map_point):
			points.append(map_point)
	if points.size() > 1 and points[0].is_equal_approx(points[points.size() - 1]): points.remove_at(points.size() - 1)

	var unlocked := is_exit_unlocked()
	var color := exit_color if unlocked else exit_locked_color
	# blink only when open, locked = steady gray
	var pulse := (0.65 + 0.35 * sin(Time.get_ticks_msec() / 200.0)) if unlocked else 1.0
	if points.size() >= 3:
		markers.draw_colored_polygon(points, Color(color, color.a * pulse))
		points.append(points[0]) # close the outline
		markers.draw_polyline(points, color, 1.0)
	else:
		var center := Vector2.ZERO
		for point in points: center += point
		markers.draw_circle(center / points.size(), 3.0, Color(color, color.a * pulse))

func draw_enemies() -> void:
	if level.levelMan.enemyMan == null: return
	for child in level.levelMan.enemyMan.get_children():
		var enemy := child as EnemyBase
		if enemy == null or enemy.is_queued_for_deletion(): continue
		var grid_pos := world_to_grid(enemy.global_position)
		if is_explored(grid_pos): markers.draw_circle(grid_pos * map_scale, enemy_dot_size, enemy_color)

func draw_player() -> void:
	var player := level.player as Player
	if not is_instance_valid(player): return
	var pos := world_to_map(player.global_position)
	markers.draw_circle(pos, player_dot_size + 1.0, Color.BLACK) # outline
	markers.draw_circle(pos, player_dot_size, player_color)
	# little line showing which way the player faces
	markers.draw_line(pos, pos + player.get_facing_dir() * (player_dot_size + 3.0), player_color, 1.0)
