class_name WeaponShop extends CanvasLayer
## Lists everything in WeaponCatalog and lets the player buy it.
## Pauses the game while open. Esc or the Close button closes it.

signal closed

@onready var _rows: VBoxContainer = %Rows
@onready var _currency_label: Label = %CurrencyLabel
@onready var _close_button: Button = %CloseButton

var _row_widgets: Dictionary = {} # weapon id -> {buy: Button, primary: Button, secondary: Button}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keep working while the game is paused
	hide()
	_build_rows()
	_close_button.pressed.connect(close)
	SaveManager.coins_changed.connect(_refresh.unbind(1))
	SaveManager.weapon_unlocked.connect(_refresh.unbind(1))
	SaveManager.loadout_changed.connect(_refresh)
	_refresh()


func open() -> void:
	if visible:
		return
	show()
	get_tree().paused = true
	_refresh()
	_close_button.grab_focus()


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


#func _level(id: StringName) -> int:
	#return levels.get(id, 0)
#
#
#func _cost(entry: Dictionary) -> int:
	#return entry["base_cost"] + entry["cost_step"] * _level(entry["id"])
#
#
#func _buy(entry: Dictionary) -> void:
	#var id: StringName = entry["id"]
	#if _level(id) >= entry["max_level"] or currency < _cost(entry):
		#return
	#currency -= _cost(entry)
	#levels[id] = _level(id) + 1
	#_refresh()


func _build_rows() -> void:
	for entry in WeaponCatalog.ALL:
		var id := String(entry["id"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		_rows.add_child(row)

		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)

		var name_label := Label.new()
		name_label.text = entry["name"]
		text.add_child(name_label)

		var desc_label := Label.new()
		desc_label.text = entry["description"]
		desc_label.modulate = Color(1, 1, 1, 0.7)
		text.add_child(desc_label)


		var buy_button := Button.new()
		buy_button.custom_minimum_size.x = 140
		buy_button.pressed.connect(SaveManager.try_buy_weapon.bind(id))
		row.add_child(buy_button)
		
		var primary_button := Button.new()
		primary_button.custom_minimum_size.x = 130
		primary_button.pressed.connect(SaveManager.equip_weapon.bind(id, true))
		row.add_child(primary_button)
		
		var secondary_button := Button.new()
		secondary_button.custom_minimum_size.x = 130
		secondary_button.pressed.connect(SaveManager.equip_weapon.bind(id, false))
		row.add_child(secondary_button)

		_row_widgets[entry["id"]] = {"buy": buy_button, "primary": primary_button, "secondary": secondary_button}


func _refresh() -> void:
	_currency_label.text = "Coins: %d" % SaveManager.coins
	for entry in WeaponCatalog.ALL:
		var widgets: Dictionary = _row_widgets[entry["id"]]
		var buy: Button = widgets["buy"]
		var primary: Button = widgets["primary"]
		var secondary: Button = widgets["secondary"]
		
		var owned := SaveManager.owns_weapon(entry["id"])
		var is_primary: bool = SaveManager.loadout_primary == entry["id"]
		var is_secondary: bool = SaveManager.loadout_secondary == entry["id"]
		
		buy.visible = not owned
		primary.visible = owned
		secondary.visible = owned
		
		if not owned:
			buy.text = "Buy (%d)" % entry["cost"]
			buy.disabled = SaveManager.coins < int(entry["cost"])
		else:
			primary.text = "Primary [equipped]" if is_primary else "Primary"
			primary.disabled = is_primary
			secondary.text = "Secondary [equipped]" if is_secondary else "Secondary"
			secondary.disabled = is_secondary or (is_primary and SaveManager.loadout_secondary == "")
		
	var focused = get_viewport().gui_get_focus_owner()
	var focused_button := focused as BaseButton
	if visible and (focused == null or (focused_button != null and focused_button.disabled)):
		_close_button.grab_focus()
