class_name Projectile extends Area2D

@export var speed := 100.0
@export var lifespan := 5.0
@export var knockback := 250.0

var direction := Vector2.RIGHT
var damage := 10.0
# The thing shooting the projectile
var weapon_shooting_this: Node2D

#region SFX
const SFX_PROJECTILE_HIT = preload("res://Assets/audio/sfx/projectile_hit.wav")
#endregion

# sorry for the poor naming, I'll fix it later if it becomes a problem (i don't see it being a problem, more being annoying if anything)
func setup(direction_: Vector2, damage_: float, coming_from: Node2D, start_pos: Vector2) -> void:
	direction = direction_
	damage = damage_
	weapon_shooting_this = coming_from
	global_position = start_pos
	rotation = direction.angle()

func _ready() -> void:
	$AnimatedSprite2D.play("default")


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifespan -= delta
	if lifespan < 0.0: queue_free()


func _on_body_entered(body: Node2D) -> void:
	#if body == weapon_shooting_this or (body is Player): return
	if body == weapon_shooting_this: return
	on_hit(body)


func on_hit(body: Node2D) -> void:
	# play hit sound
	SfxManagerSpatial.play_at_node(SFX_PROJECTILE_HIT, body)
	
	if body.has_method("take_damage"): body.take_damage(damage, direction * knockback)
	queue_free()
