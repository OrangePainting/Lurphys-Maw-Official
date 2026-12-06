extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $"../AnimatedSprite2D"

func _process(_delta: float):
	if animated_sprite:
		rotation = animated_sprite.rotation
