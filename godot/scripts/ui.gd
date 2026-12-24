extends CanvasLayer
var is_working = false
var waiting_work = []


func _process(delta: float) -> void:
	while is_working and not waiting_work.is_empty():
		sleep(0.1)

func show_speaking_ui():
	$TextBox.show()
	$Shadow.show()
	$Character.show()
	$Badge.show()
	$Inventory.hide()

func show_non_speaking_ui():
	$TextBox.hide()
	$Shadow.hide()
	$Character.hide()
	$Badge.hide()
	$Inventory.show()

func say(text: String) -> void:
	$TextBox.show_locking(text)

func show_text(text: String) -> void:
	show_speaking_ui()
	$TextBox.show_text(text)

func is_showing_text() -> bool:
	return $TextBox.visible

func title(title_line: String) -> void:
	$Title.show_locking(title_line)

func hide_all_ui():
	if is_working:
		waiting_work.append("hide_all_ui")
	else:
		show_non_speaking_ui()
		$Inventory.hide()
		
func show_only_textbox():
	hide_all_ui()
	$TextBox.show()
	
func sleep(s: float):
	await get_tree().create_timer(s).timeout
