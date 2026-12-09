extends TextureProgressBar

@export var player: Node #TODO: potentially update with global, though looking unlikely

var num_charges: float = 0
var total_charges: float = 0
var timer := 0.0
var player_facing := -1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	num_charges = player.dash_max_charges
	total_charges = player.dash_max_charges
	value = 100


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_dir = player.last_move_direction
	if player_dir.x != 0 && player_dir.x != player_facing:
		player_facing = player_dir.x
		if player_facing < 0:
			position = Vector2(30, -25)
		else:
			position = Vector2(-65, -25)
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
	
