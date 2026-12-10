extends NodeState

@export var character_body_2d: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var latch_hitbox: Area2D

@export_group("Latch Stats")
@export var tick_damage: float = 5.0
@export var tick_rate: float = 2.0
@export var escape_damage: float = 30.0
@export var latch_offset: Vector2 = Vector2(0, -20)
@export var pull_down_speed: float = 150.0

var player: CharacterBody2D
var tick_timer: float = 0.0

func _ready():
	if latch_hitbox:
		latch_hitbox.body_entered.connect(_on_latch_hitbox_body_entered)

func _on_latch_hitbox_body_entered(body: Node2D):
	if body.is_in_group("Player") and state_machine.current_node_state_name != "latch":
		state_machine.transition_to("latch")

func enter():
	player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
	if not player:
		state_machine.transition_to("walk")
		return
	
	character_body_2d.get_node("CollisionShape2D").set_deferred("disabled", true)
	
	if animated_sprite_2d:
		animated_sprite_2d.play("attack")
	
	tick_timer = tick_rate
	
	if not player.dash_started.is_connected(_on_player_dashed):
		player.dash_started.connect(_on_player_dashed)

func on_physics_process(delta: float):
	if not player:
		return
	
	if not player.is_dashing:
		var collision = player.move_and_collide(Vector2(0, pull_down_speed * delta))
		if collision:
			player.move_and_collide(collision.get_remainder().slide(collision.get_normal()))
	
	character_body_2d.global_position = player.global_position + latch_offset
	
	tick_timer -= delta
	if tick_timer <= 0.0:
		if player.has_method("hurt"):
			player.hurt(tick_damage * damage_mult_of(character_body_2d))
		tick_timer = tick_rate

func _on_player_dashed(_direction: Vector2):
	if character_body_2d.has_method("take_damage"):
		character_body_2d.take_damage(escape_damage)
	
	if character_body_2d.current_health > 0:
		state_machine.transition_to("stunned")

func exit():
	character_body_2d.get_node("CollisionShape2D").set_deferred("disabled", false)
	
	if player and player.dash_started.is_connected(_on_player_dashed):
		player.dash_started.disconnect(_on_player_dashed)
