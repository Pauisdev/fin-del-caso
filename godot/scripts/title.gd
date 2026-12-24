extends RichTextLabel

@export var text_speed: int
var characters_to_show = 0
var line_wait_list = []

func _process(delta: float) -> void:
	characters_to_show += delta * text_speed
	visible_characters = characters_to_show
	
func read_list():
	while $"../".is_working:
		await sleep(0.1)
	$"../".is_working = true
	for line in line_wait_list:
		show_text(line)
		await sleep(len(line) / (text_speed as float))
	$"../".is_working = false	
	line_wait_list.clear()
	
func show_locking(text_line: String) -> void:
	line_wait_list.append(text_line)
	read_list()
	
func show_text(text_line: String) -> void:
	characters_to_show = 0
	text = text_line
		
func sleep(s: float):
	await get_tree().create_timer(s).timeout
