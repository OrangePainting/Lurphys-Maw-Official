extends Node
# autoload

const Bubbles = preload("uid://es4fchmn1rku")

#region HitStop
const HITSTOP_SCALE := 0.05
var hitstop_timer := 0 ## in milliseconds
var hitstop_running = false
#endregion

#region Shake
const SHAKE_MAX_OFFSET := 5.0
const SHAKE_DECAY := 1.0
var shake_strength := 1.0
var shake_offset := 0.0
#endregion

func _ready() -> void:
	pass


func _process(delta: float) -> void:
	if shake_offset <= 0.0 or delta <= 0.0: return
	shake_offset = maxf(shake_offset - SHAKE_DECAY * delta, 0.0)
	var camera = get_viewport().get_camera_2d()
	if camera == null: return
	var jitter = Vector2(randf_range(-3.0, 1.0), randf_range(-3.0, 1.0))
	camera.offset = (jitter * SHAKE_MAX_OFFSET * shake_offset * shake_offset * shake_strength).round()

func spawn_bubbles(position: Vector2, direction := Vector2.ZERO, speed := 0.0):
	var b = Bubbles.instantiate()
	b.position = position
	if direction != Vector2.ZERO:
		b.velocity = direction * speed
		b.rotation = direction.angle() + PI / 2.0
	add_child(b)
	b.show()
	return b

func impact(stop: float, offset: float) -> void:
	hit_stop(stop)
	shake(offset)

func hit_stop(duration: float) -> void:
	if duration <= 0.0: return
	hitstop_timer = maxi(hitstop_timer, Time.get_ticks_msec() + int(duration * 1000.0))
	if hitstop_running or Engine.time_scale != 1.0: return
	
	hitstop_running = true
	Engine.time_scale = HITSTOP_SCALE
	while Time.get_ticks_msec() < hitstop_timer:
		await get_tree().create_timer((hitstop_timer - Time.get_ticks_msec()) / 1000.0, true, false, true).timeout
	hitstop_running = false
	
	if is_equal_approx(Engine.time_scale, HITSTOP_SCALE):
		Engine.time_scale = 1.0

func shake(offset: float) -> void: shake_offset = maxf(shake_offset, clampf(offset, 0.0, 1.0))
