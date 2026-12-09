extends TextureProgressBar

const HEALTHBARPIP := preload("res://Scenes/health_bar_pip.tscn")

@export var length_per_charge := 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	
	for i in get_children(): i.queue_free()
	
	if not is_instance_valid(RunManager.player): return
	
	draw_pips()

func draw_pips() -> void:
	var i := float(length_per_charge)
	while i < size.x:
		var pip := HEALTHBARPIP.instantiate()
		add_child(pip)
		pip.rotation_degrees = 90
		pip.position = Vector2(i, 16.0)
		i += float(length_per_charge)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
