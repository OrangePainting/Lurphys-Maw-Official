class_name EnemyBase
extends CharacterBody2D

@export_group("Enemy Stats")
@export var max_health: float = 100.0
@export_group("Knockback")
@export var knockback_decay: float = 1500.0 ## how quickly knockback disappears
@export var knockback_strength: float = 1.0 ## 0 works for bosses cuz they're immune, smaller enemies like latchers can have higher multipliers

@onready var health_bar: ProgressBar = $HealthBar
@onready var state_machine := get_node_or_null("StateMachine") as NodeFiniteStateMachine

var current_health: float
var knockback_velocity := Vector2.ZERO
var hit_stun: HitStun
var damage_multiplier := 1.0

signal health_changed(new_health, max_health)
signal died

func _ready():
	LimboConsole.add_eval_input("enemy", self)
	current_health = max_health
	hit_stun = HitStun.setup(self, $AnimatedSprite2D)
	
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
		health_bar.visible = false

func _physics_process(delta: float) -> void:
	if knockback_velocity == Vector2.ZERO: return
	velocity = knockback_velocity
	move_and_slide()
	knockback_velocity = velocity.move_toward(Vector2.ZERO, knockback_decay * delta) # do i need a tolerance for this if it takes too long?
	if knockback_velocity == Vector2.ZERO and state_machine: state_machine.unlock()

func take_damage(amount: float, knockback := Vector2.ZERO):
	current_health -= amount
	health_changed.emit(current_health, max_health)
	
	if health_bar:
		health_bar.value = current_health
		health_bar.visible = true
	
	if current_health <= 0:
		FxManager.impact(0.09, 0.6)
		die()
		return
	
	hit_stun.flash()
	FxManager.impact(0.05, 0.4)
	apply_knockback(knockback)

func apply_knockback(impulse: Vector2) -> void: # impulse = dir * force
	impulse *= knockback_strength
	if impulse == Vector2.ZERO: return
	knockback_velocity = impulse
	if state_machine: state_machine.lock()

func die():
	died.emit()
	ScrapSpawner.spawn(get_parent().get_parent(), global_position, floori(max_health / 20))
	queue_free()
