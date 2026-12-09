extends TextureProgressBar

@export var player: Node #TODO: potentially update with global, though looking unlikely

var dash_charge_texture = "res://icon.svg" #TODO: update when dash charge exists as a sprite
var num_charges: float = 0
var total_charges: float = 0
var timer := 0.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	num_charges = player.dash_max_charges
	total_charges = player.dash_max_charges
	value = 100


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var cur_charges = player.dash_charges
	if cur_charges != num_charges:
		num_charges = cur_charges
		value = float(num_charges/total_charges) * 100
	if num_charges != total_charges:
		timer += delta
		value += float((timer/player.dash_cooldown) * delta/total_charges) * 100
	else:
		timer = 0.0
	if timer >= player.dash_cooldown:
		timer = 0.0
	
