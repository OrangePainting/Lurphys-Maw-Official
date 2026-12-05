class_name InputPrompts


## and then show tutorial with ex: Use weapon with [weapon button based on input style]
## make on screen prompts for any input easily, InputPormpts.make_prompt("Dash")

const MOVE_LABEL := "WASD / Arrow Keys / Left Stick"

const CONTROLLER_BUTTONS := ["A", "B", "X", "Y", "View", "Guide", "Menu", "LS", "RS", "LB", "RB", "D-Pad up", "D-pad Down", "D-pad Left", "D-pad Right"]
const CONTROLLER_AXES := ["Left Stick", "Left Stick", "Right Stick", "Right Stick", "LT", "RT"]


static func make_prompt(action: String) -> String:
	if not InputMap.has_action(action): return "unknown input"
	
	var keyboard := ""
	var controller := ""
	for event: Variant in InputMap.action_get_events(action):
		if event is InputEventKey and keyboard == "":
			keyboard = OS.get_keycode_string(event.physical_keycode if 
			event.physical_keycode != null else event.keycode)
		elif event is InputEventMouseButton and keyboard == "": keyboard = event.as_text()
		elif event is InputEventJoypadButton and controller == "" and event.button_index < CONTROLLER_BUTTONS.size():
			controller = CONTROLLER_BUTTONS[event.button_index]
		elif event is InputEventJoypadMotion and controller == "" and event.axis < CONTROLLER_AXES.size():
			controller = CONTROLLER_AXES[event.axis]
	
	if keyboard != "" and controller != "":
		return "%s / %s" % [keyboard, controller]
	
	if keyboard != "": return keyboard
	if controller != "": return controller # just in case for some insane reason the user is not using a keyboard
	
	return "no input bound"

# The only goal for this func is to just do "Dash with {dash}" -> "Dash with Space/A" for example
static func format(text: String, wrap: String = "%s") -> String:
	var result := text.replace("{move}", wrap % MOVE_LABEL)
	for action in InputMap.get_actions():
		var word := "{%s}" % action
		if result.contains(word):
			result = result.replace(word, wrap % make_prompt(action))
	
	return result
