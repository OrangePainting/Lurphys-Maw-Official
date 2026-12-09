extends TextureProgressBar

#@export var player: Node #TODO: potentially update with global, though looking unlikely

@export var length_per_charge := 25.0

var num_charges: float = 0
var total_charges: float = 0
var timer := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player := RunManager.player
	num_charges = player.dash_max_charges
	total_charges = player.dash_max_charges
	value = 100
	
	var left_edge_pos := position.x - size.y * scale.y
	size.y = length_per_charge * total_charges
	position.x = left_edge_pos + size.y * scale.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#var player_dir = player.last_move_direction
	#if player_dir.x != 0 && player_dir.x != player_facing: #if player changed facing direction
		#player_facing = player_dir.x
		#if player_facing < 0:
			#position = Vector2(30, -25) #changeable since it's just eyeballed
		#else:
			#position = Vector2(-65, -25) #hardcoded values are bad but it's UI so who gaf
	#if player:
	var cur_charges = RunManager.player.dash_charges #check dash charges
	if cur_charges != num_charges:
		num_charges = cur_charges
		value = float(num_charges/total_charges) * 100 #update progressbar
	if num_charges != total_charges:
		timer += delta
		value += float((timer/RunManager.player.dash_cooldown) * delta/total_charges) * 100 #lerp/smoothly recharge
	else:
		timer = 0.0 #reset timer various ways
	if timer >= RunManager.player.dash_cooldown:
		timer = 0.0
