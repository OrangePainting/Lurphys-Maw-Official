extends Node2D

const TUTORIAL_SCENE := preload("res://Scenes/tutorial.tscn")

@onready var _upgrade_station: Interactable = %UpgradeStation
@onready var _weapon_station: Interactable = %WeaponStation

@onready var _upgrade_shop: UpgradeShop = %UpgradeShop
@onready var _weapon_shop: WeaponShop = %WeaponShop
@onready var _run_portal: Interactable = %RunPortal

@onready var _player: Player = %Player
@onready var _dummy: TrainingDummy = %TrainingDummy


func _ready() -> void:
	_upgrade_station.interacted.connect(_upgrade_shop.open)
	_weapon_station.interacted.connect(_weapon_shop.open)
	SaveManager.loadout_changed.connect(_player.apply_loadout)
	_run_portal.interacted.connect(_on_run_portal_interacted)
	
	var replay_tutorial := GameLoop.check_tutorial_click()
	if replay_tutorial or not SaveManager.tutorial_done: start_tutorial()


func start_tutorial() -> void:
	_run_portal.enabled = false
	_upgrade_station.enabled = false
	_weapon_station.enabled = false
	var tutorial := TUTORIAL_SCENE.instantiate() as Tutorial
	add_child(tutorial)
	tutorial.setup(_player, _dummy, _run_portal, _upgrade_station, _weapon_station)


func _on_run_portal_interacted() -> void:
	# PLACEHOLDER: swap this for loading the real run scene once the team
	# decides how runs start.
	GameLoop.start_run()
