extends TextureRect

@export var text_speed: int
var characters_to_show = 0
const SPECIAL_TEXTS = {
	SKIP = "_SKIP"
}

var line_wait_list = []

func _process(delta: float) -> void:
	characters_to_show += delta * text_speed
	$Text.visible_characters = characters_to_show
	
func read_list():
	while $"../".is_working:
		await sleep(0.1)
	$"../".is_working = true
	for line in line_wait_list:
		show_text(line)
		await sleep(len(line) / (text_speed as float))
	$"../".is_working = false
	line_wait_list.clear()
	
func show_locking(text: String) -> void:
	line_wait_list.append(text)
	read_list()
	
func show_text(text: String) -> void:
	if text == SPECIAL_TEXTS.SKIP: 
		if characters_to_show == 0: return
		if characters_to_show >= len($Text.text):
			get_parent().show_non_speaking_ui()
		else:
			characters_to_show = len($Text.text)
		return
	characters_to_show = 0
	$Text.text = text
	
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("click") and visible: # If any text is already showing, skip it
		skip_text()
		
func skip_text() -> void:
	show_text(SPECIAL_TEXTS.SKIP)

func sleep(s: float):
	await get_tree().create_timer(s).timeout
