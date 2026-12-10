extends Node
class_name EnemyManager

signal kills_changed(killed: int, required: int)
signal required_kills_met

@export_range(0.0, 1.0) var required_ratio = 0.5

var total_spawned := 0
var killed := 0
var required := 0

func spawn_enemy(enemy : PackedScene, pos : Vector2, scale_stats := true) -> EnemyBase:
	var newEnemy : EnemyBase = enemy.instantiate()
	if scale_stats:
		newEnemy.max_health *= RunManager.enemy_health_mult()
		newEnemy.damage_multiplier = RunManager.enemy_damage_mult()
	newEnemy.global_position = pos
	total_spawned += 1
	newEnemy.died.connect(on_enemy_died, CONNECT_ONE_SHOT)
	add_child(newEnemy)
	return newEnemy

func set_quota(is_boss_level := false) -> void:
	if is_boss_level: required = 0 # boss level exits by killing boss
	else: required = mini(ceili(total_spawned * required_ratio), total_spawned)
	kills_changed.emit(killed, required)

func is_quota_met() -> bool: return killed >= required

func on_enemy_died() -> void:
	killed += 1
	kills_changed.emit(killed, required)
	if killed == required: required_kills_met.emit()
