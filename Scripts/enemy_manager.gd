extends Node
class_name EnemyManager

func spawn_enemy(enemy : PackedScene, pos : Vector2, scale_stats := true) -> EnemyBase:
	var newEnemy : EnemyBase = enemy.instantiate()
	if scale_stats:
		newEnemy.max_health *= RunManager.enemy_health_mult()
		newEnemy.damage_multiplier = RunManager.enemy_damage_mult()
	newEnemy.global_position = pos
	add_child(newEnemy)
	print("[%d] [%d]" % [newEnemy.max_health, newEnemy.damage_multiplier])
	return newEnemy
