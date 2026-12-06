extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $"../AnimatedSprite2D"

func _process(_delta: float):
	if animated_sprite:
		scale.x = -1 if animated_sprite.flip_h else 1
