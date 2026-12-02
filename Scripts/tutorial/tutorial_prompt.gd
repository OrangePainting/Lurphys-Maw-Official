class_name TutorialPrompt extends CanvasLayer

const FINISH_TIME := 0.6

@onready var label: RichTextLabel = %TextLabel


var step: TutorialStep # current step in the tutorial
var header := ""
var body := ""
var progress := ""

func show_step(stp: TutorialStep, index: int, total: int) -> void:
	if step and step.progress_happened.is_connected(on_progress):
		step.progress_happened.disconnect(on_progress)
	step = stp
	step.progress_happened.connect(on_progress)
	
	header = "%d/%d" % [index + 1, total]
	body = InputPrompts.format(step.prompt, "[b]%s[/b]") # ex: {Dash} -> "Space / A"
	progress = ""
	
	var temp_text := "[center][font_size=12][color=#aaaaaa]%s[/color][/font_size]\n%s" % [header, body]
	label.text = temp_text


func on_progress(text: String) -> void:
	progress = text
	
	var temp_text := "[center][font_size=12][color=#aaaaaa]%s[/color][/font_size]\n%s" % [header, body]
	if progress != "":
		temp_text += "\n[color=#66ddff]%s[/color]" % progress
	temp_text += "\n[font_size=10][color=#888888]%s[/color][/font_size]" % InputPrompts.format("Press {SkipTutorial} to Skip")
	label.text = temp_text

func flash_done() -> void:
	await get_tree().create_timer(FINISH_TIME, true, false, true).timeout
