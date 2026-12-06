extends NodeState

@export var character_body_2d: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var latch_hitbox: Area2D

@export var stun_duration: float = 4.0

var stun_timer: float = 0.0

func enter():
	stun_timer = stun_duration
	
	if animated_sprite_2d:
		animated_sprite_2d.play("idle")
	
	if latch_hitbox:
		latch_hitbox.set_deferred("monitoring", false)

func on_physics_process(delta: float):
	character_body_2d.velocity = character_body_2d.velocity.move_toward(Vector2.ZERO, 800 * delta)
	character_body_2d.move_and_slide()
	
	stun_timer -= delta
	if stun_timer <= 0.0:
		state_machine.transition_to("walk")

func exit():
	if latch_hitbox:
		latch_hitbox.set_deferred("monitoring", true)
