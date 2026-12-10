extends Node2D
class_name LurphyLevel

@onready var player := %Player
@onready var ui: PlayerUI = $UILayer/PlayerUI

@export var exitZone : Area2D
@export var exitZoneCS : CollisionPolygon2D
@export var levelMan : LevelManager
@export var camera : Camera2D
var levelRes : Level

func _ready() -> void:
	levelRes = RunManager.currentLevel
	levelMan.update_level_to_levelres(levelRes)
	levelMan.lurphyLevel = self
	levelMan.enemyMan.required_kills_met.connect(on_quota_met)
	ui.bind_enemy_manager(levelMan.enemyMan) # after quota set
	RelicManager.apply_level_start()
	camera.limit_right = int(levelMan.levelDimensions.x)
	camera.limit_bottom = int(levelMan.levelDimensions.y)
	camera.make_current()
	camera.reset_smoothing.call_deferred()


func _on_exit_zone_body_entered(body: Node2D) -> void:
	if not body is Player: return
	if not levelMan.enemyMan.is_quota_met():
		ui.flash_kills_warning()
		return
	RunManager.load_next_level()

func on_quota_met() -> void:
	for body in exitZone.get_overlapping_bodies():
		if body is Player:
			RunManager.load_next_level()
			return
