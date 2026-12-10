class_name NodeState
extends Node

var state_machine: NodeFiniteStateMachine

func on_process(delta: float):
	pass

static func face_sprite(sprite: AnimatedSprite2D, dir: Vector2) -> void:
	if sprite == null or dir == Vector2.ZERO: return
	sprite.flip_h = false
	sprite.rotation = dir.angle()
	if absf(dir.x) > 0.05: sprite.flip_v = dir.x < 0.0

static func damage_mult_of(enemy: Node) -> float:
	enemy = enemy as EnemyBase
	return enemy.damage_multiplier if enemy else 1.0

func on_physics_process(delta: float):
	pass

func enter():
	pass

func exit():
	pass
