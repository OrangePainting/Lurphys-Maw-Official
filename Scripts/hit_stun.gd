class_name HitStun extends Node 

const SHADER := preload("res://Scripts/Shaders/hit_stun.gdshader")

@export var sprite: CanvasItem
@export var flash_color := Color.WHITE
@export var hold_time := 0.04 ## sec at full flash
@export var fade_time := 0.1 ## sec fading back

var material: ShaderMaterial
var tween: Tween

static func setup(owner: Node, target_sprite: CanvasItem, color := Color.WHITE):
	var h := HitStun.new()
	h.sprite = target_sprite
	h.flash_color = color
	owner.add_child(h)
	return h

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("flash_color", flash_color)
	sprite.material = material

func flash() -> void:
	if material == null: return
	if tween: tween.kill()
	set_amount(1.0)
	tween = create_tween()
	tween.tween_interval(hold_time)
	tween.tween_method(set_amount, 1.0, 0.0, fade_time)

func set_amount(value: float) -> void:
	material.set_shader_parameter("flash_amount", value)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
