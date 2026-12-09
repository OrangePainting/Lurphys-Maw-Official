extends Control

func _ready() -> void:
	for layer in get_children():
		if layer is Parallax2D:
			var sprite := layer.get_child(0) as Sprite2D
			if sprite and sprite.texture != null: randomize_rotation_and_flip(sprite)

func randomize_rotation_and_flip(sprite: Sprite2D) -> void:
	sprite.centered = true
	sprite.position = sprite.texture.get_size() / 2.0
	sprite.rotation = randi_range(0, 3) * PI / 2.0 # 0, 90, 180, 270 degrees
	sprite.flip_h = randf() < 0.5
	sprite.flip_v = randf() < 0.5
