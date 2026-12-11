extends Control
class_name PlayerUI

@onready var kills_text: RichTextLabel = $"Kills Text"
var kills_tween: Tween


@onready var health_bar = $"health + scrap/HealthBarHolder/Health Bar"
@onready var pause_menu = $PauseMenu/MenuHolder
@onready var stats_menu = $StatsMenu/StatsHolder 
@onready var settings_menu = $PauseMenu/SettingsMaster
@onready var scrap_text = $"health + scrap/Scrap Number"
@onready var itemButtons = { #dictionary of items
	0: $"Items/Item 1",
	1: $"Items/Item 2",
	2: $"Items/Item 3",
	3: $"Items/Item 4"
}
@onready var weaponButton = $WeaponContainer/Weapon

var paused = false;
var num_scrap = 0;
var timer := 0.0
var drop_text_shown = false

var abandon_first_click := false
@onready var abandon_text: RichTextLabel = $PauseMenu/MenuHolder/MainMenu/MenuText

@export var RelicText: RichTextLabel
@export var health: float = 100
@export var player: Node #TODO: change. Need a global so UI can know how much health the player has.
@export var default_texture: Texture2D
@export var stat_texts: Array[RichTextLabel] = [] #add stats into this array


func _ready() -> void:
	RelicText.modulate.a = 0.0
	num_scrap = RunManager.scrap
	RunManager.UIManager = self
	set_scrap(num_scrap)
	
	health_bar.max_value = player.max_health
	health_bar.value = player.current_health
	health = player.current_health
	
	pause_menu.hide()
	stats_menu.hide()
	settings_menu.hide()
	abandon_text.text = "Abandon Run"
	sync_relics()

func sync_relics() -> void:
	var shown_relics := mini(RunManager.equippedRelics.size(), itemButtons.size())
	for i in shown_relics:
		var relic: Relic = RunManager.equippedRelics[i]
		setItem(i, relic.image, relic.description)
	
	if RunManager.relic_popup_pending:
		RunManager.relic_popup_pending = false
		relic_text()

func cancel_abandon() -> void:
	abandon_first_click = false
	abandon_text.text = "Abandon Run"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	health_bar.value = player.get_health() #TODO: change once global health is set up or another method is decided
	if RunManager.scrap != num_scrap:
		num_scrap = RunManager.scrap
		set_scrap(num_scrap)
	if Input.is_action_just_pressed("Pause"):
		pauseMenu()
	#TODO: update for better placement of script/less hard coded
	for i in 4: if Input.is_action_just_pressed("Active %d" % (i + 1)): use_Item(i, true)
	if drop_text_shown:
		timer = timer + delta
		if timer >= 1.0: #edit for time I'm too lazy to make it export
			RelicText.modulate.a = 0.0
			drop_text_shown = false
			timer = 0
	else:
		RelicText.modulate.a = 0.0
		

func pauseMenu() -> void:
	if paused:
		paused = false
		pause_menu.hide()
		stats_menu.hide()
		settings_menu.hide()
		Engine.time_scale = 1
		cancel_abandon()
	else:
		paused = true
		pause_menu.show()
		%Resume.grab_focus()
		Engine.time_scale = 0

#sets the item the player holds. Needs all components. Call as integration of the relic system
func setItem(itemNumber : int, sprite : Texture2D, brief_desc : String) -> void:
	var item = itemButtons[itemNumber]
	item.setImage(sprite)
	item.setBriefDescription(brief_desc)

func getItem(itemNumber : int) -> Texture2D:
	return itemButtons[itemNumber].texture_normal

func setWeapon(sprite : Texture2D) -> void:
	weaponButton.texture_normal = sprite

func getWeapon() -> Texture2D:
	return weaponButton.texture_normal

func _on_resume_pressed() -> void:
	cancel_abandon()
	pause_menu.hide()
	Engine.time_scale = 1
	paused = false

func _on_stats_pressed() -> void:
	cancel_abandon()
	pause_menu.hide()
	stats_menu.show()
	%ReturnStats.grab_focus()

func _on_main_menu_pressed() -> void:
	if not abandon_first_click:
		abandon_first_click = true
		abandon_text.text = "U sure? Click again"
		return
	RunManager.end_run("abandon")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_stats_return_pressed() -> void:
	stats_menu.hide()
	pause_menu.show()
	%Resume.grab_focus()

func get_stat(stat_num: int) -> String: #call for the counting number, not index
	if stat_num >= stat_texts.size():
		return "Index out of bounds, try again"
	else:
		return stat_texts[stat_num-1].text
		
func set_stat(stat_num: int, new_stat: String) -> String: #returns confirmation that it succeeded
	if stat_num >= stat_texts.size():
		return "Index out of bounds, try again"
	else:
		stat_texts[stat_num-1].text = new_stat
		return "Updated stats"

func get_stat_texts_size() -> int: #returns the size variable, not the max index
	return stat_texts.size()

func set_stat_texts_size(new_size: int) -> void:
	stat_texts.resize(new_size)
	
func use_Item(item_num: int, destroyed: bool)->void: #update based on ui design decisions on what to do when an item is used
	if destroyed:
		setItem(item_num, default_texture, "")

func relic_text() -> void:
	timer = 0
	drop_text_shown = true
	RelicText.modulate.a = 1.0

func _on_settings_pressed() -> void:
	cancel_abandon()
	pause_menu.hide()
	settings_menu.show()
	%ReturnSettings.grab_focus()

func _on_return_settings_pressed() -> void:
	settings_menu.hide()
	pause_menu.show()
	%Resume.grab_focus()

func set_scrap(new_scrap: int) -> void:
	scrap_text.text = " " + str(new_scrap)

func bind_enemy_manager(enemy_manager: EnemyManager) -> void:
	enemy_manager.kills_changed.connect(on_kills_changed)
	on_kills_changed(enemy_manager.killed, enemy_manager.required)

func on_kills_changed(killed: int, required: int) -> void:
	kills_text.visible = required > 0
	if killed >= required:
		kills_text.text = "[center][color=#66ff99]Exit open![/color][/center]"
	else:
		kills_text.text = "[center]Defeat enemies: %d / %d[/center]" % [killed, required]

func flash_kills_warning() -> void:
	if kills_tween: kills_tween.kill()
	kills_text.modulate = Color.WHITE
	kills_tween = create_tween()
	kills_tween.tween_property(kills_text, "modulate", Color(1, 0.3, 0.3), 0.1)
	kills_tween.tween_property(kills_text, "modulate", Color.WHITE, 0.4)
