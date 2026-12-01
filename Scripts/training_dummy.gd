class_name TrainingDummy
extends EnemyBase

signal hit

func take_damage(amount: float, knockback := Vector2.ZERO) -> void:
	super(amount, knockback)
	if amount > 0.0: hit.emit()

func die() -> void:
	died.emit()
	current_health = max_health
	health_bar.value = current_health
