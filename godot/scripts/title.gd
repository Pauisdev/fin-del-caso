extends RichTextLabel
signal show_finished

@export var text_speed: int
var characters_to_show = 0

func _process(delta: float) -> void:
	characters_to_show += delta * text_speed
	visible_characters = characters_to_show
	
func show_text(text_line: String) -> void:
	characters_to_show = 0
	text = text_line

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("click") and visible: # If any text is already showing, skip it
		skip_text()
		
func skip_text() -> void:
	if characters_to_show == 0: return
	if characters_to_show >= len(text):
		show_finished.emit()
	else:
		characters_to_show = len(text)
