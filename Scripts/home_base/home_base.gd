extends Node2D

const TUTORIAL_SCENE := preload("res://Scenes/tutorial.tscn")

@onready var _upgrade_station: Interactable = %UpgradeStation
@onready var _run_portal: Interactable = %RunPortal
@onready var _shop: UpgradeShop = %UpgradeShop
@onready var _player: Player = %Player
@onready var _dummy: TrainingDummy = %TrainingDummy


func _ready() -> void:
	_upgrade_station.interacted.connect(_shop.open)
	_run_portal.interacted.connect(_on_run_portal_interacted)
	
	var replay_tutorial := GameLoop.check_tutorial_click()
	if replay_tutorial or not SaveManager.tutorial_done: start_tutorial()


func start_tutorial() -> void:
	_run_portal.enabled = false
	var tutorial := TUTORIAL_SCENE.instantiate() as Tutorial
	add_child(tutorial)
	tutorial.setup(_player, _dummy, _run_portal)
	print("[HomeBase] steps=", tutorial.steps.size(), " prompt_ui=", tutorial.prompt_ui)


func _on_run_portal_interacted() -> void:
	# PLACEHOLDER: swap this for loading the real run scene once the team
	# decides how runs start.
	GameLoop.start_run()
