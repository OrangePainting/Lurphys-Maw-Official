extends Node

@export var brief_description: RichTextLabel
@export var image: TextureRect

var pressed_before = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if brief_description: #check for null
		brief_description.hide()
	else:
		print_debug("invalid brief description, please attach something")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func setBriefDescription(new_desc: String) -> void:
	brief_description.text = new_desc

func getBriefDescription() -> String:
	return brief_description.text

func setImage(new_image: Texture2D)->void:
	image.texture = new_image

func _on_mouse_entered() -> void:
	if brief_description:
		brief_description.show()
	else:
		print_debug("invalid brief description, please attach something")


func _on_mouse_exited() -> void:
	if brief_description:
		brief_description.hide()
	else:
		print_debug("invalid brief description, please attach something")




func _on_pressed() -> void:
	if pressed_before:
		if brief_description:
			brief_description.show()
		else:
			print_debug("invalid description, please attach something")
	else:
		if brief_description:
			brief_description.hide()
		else:
			print_debug("invalid description, please attach something")
			
	pressed_before = !pressed_before
	
