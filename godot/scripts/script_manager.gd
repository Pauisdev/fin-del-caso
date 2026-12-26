extends Node
var current_script: Array[Array] = []
var current_line := 0

func _ready() -> void:
	Ui.connect("finished_execution", on_finished_execution)

func on_finished_execution():
	execute_next_line()

func execute_next_line():
	var line = current_script[current_line]
	current_line += 1
	execute_line(line)

func execute_line(line: Array) -> void:
	var actor = line[0] as String
	var function = (line[1] as String).to_lower() # Ignore case
	var english_text = line[2] as String
	var _spanish_text = line[3] as String

	if english_text == "": # Functions available when not talking at all
		match function:
			"hide all ui": Ui.hide_all()
			"show only textbox": Ui.show_only_textbox()
			"show title": Ui.show_title()
			"hide title": Ui.hide_title()
		if function.begins_with("go to scene "):
			var scene_name = function.erase(0, len("go to scene "))
			var full_scene_name = "res://scenes/stages/" + scene_name + ".tscn"
			get_tree().change_scene_to_file(full_scene_name)
	else: # Functions available when talking (title or textbox)
		Ui.display_actor(actor)
		match function:
			"as title": Ui.title(english_text)
			_: Ui.say(english_text)
		


## Swaps old (or non-existent) previous script with a new one.
## Lines still waiting to be executed will be aborted immediately.
## Caution: Lines still executing will get cut-off half way.
func swap_script(script: Array[Array]) -> void:
	current_script = script
	current_line = 0
	execute_next_line()
