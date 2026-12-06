extends Node2D

const DIRPATH = "res://Assets/art/background/layers/"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	build_background()


func build_background() -> void:
	var dir := DirAccess.get_files_at(DIRPATH)
	for i in range(len(dir) / 2.0):
		var file := FileAccess.open(DIRPATH + "layer_{i}.png", FileAccess.READ)
		print(file)
		var parallax_2d = Parallax2D.new()
		var sprite_2d = Sprite2D.new()
		add_child(parallax_2d)
		parallax_2d.add_child(sprite_2d)
		sprite_2d.texture = file

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
