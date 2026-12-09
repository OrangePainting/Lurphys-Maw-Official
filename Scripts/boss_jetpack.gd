extends Node

## spawn bubbles out of one side of the boss sprite, like a jetpack
## this is because the current boss sprite just moving around looks kinda questionable lowk

@export var interval := 0.07
@export var boss_offset := Vector2(-30,0)

@onready var sprite: AnimatedSprite2D = $"../AnimatedSprite2D"

var timer := 0.0

func _physics_process(delta: float) -> void:
	timer -= delta
	if timer > 0.0: return
	timer = interval
	emit()

func emit() -> void:
	var start_pos := sprite.to_global(boss_offset)
	var direction := sprite.global_position.direction_to(start_pos)
	
	start_pos += Vector2(randf_range(-10, 10), randf_range(-10, 10))
	direction = direction.rotated(randf_range(-0.2, 0.2))
	
	var b = FxManager.spawn_bubbles(start_pos, direction, 160 + randf_range(-40, 40))
	b.z_index = 0
	b.scale *= 2.0
