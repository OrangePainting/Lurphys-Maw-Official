extends TextureProgressBar

#@export var player: Node #TODO: potentially update with global, though looking unlikely

const STAMINABARPIP := preload("res://Scenes/stamina_bar_pip.tscn")

@export var length_per_charge := 22.0

var total_charges := 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in get_children(): i.queue_free()
	
	if not is_instance_valid(RunManager.player): return
	total_charges = maxf(float(RunManager.player.dash_max_charges), 1.0)
	value = 100
	
	var left_edge_pos := position.x - size.y * scale.y
	size.y = length_per_charge * total_charges
	position.x = left_edge_pos + size.y * scale.y
	
	draw_pips()

func draw_pips() -> void:
	for i in RunManager.player.dash_max_charges - 1:
		var pip = STAMINABARPIP.instantiate()
		add_child(pip)
		pip.position = Vector2(7, size.y - (size.y / RunManager.player.dash_max_charges - pip.position.y + i * length_per_charge))
		#print(position, pip.position)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_instance_valid(RunManager.player): return
	
	var player := RunManager.player
	total_charges = maxf(float(player.dash_max_charges), 1.0)
	var cur_charges = float(player.dash_charges) #check dash charges
	
	var parital_charge := 0.0 # the charge being refilled right now
	if cur_charges < total_charges:
		parital_charge = clampf(player.get_dash_charge_progress(), 0.0, 1.0)
	
	var target_value = ((cur_charges + parital_charge) / total_charges) * 100.0
	target_value = clampf(target_value, 0.0, 100.0)
	
	value = lerpf(value, target_value, 1.0 - exp(-20 * delta)) # lerp / smoothly recharge
	
