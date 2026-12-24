extends CanvasLayer
var is_working = false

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
	show_speaking_ui()
	$TextBox.show_locking(text)

func show_text(text: String) -> void:
	show_speaking_ui()
	$TextBox.show_text(text)

func is_showing_text() -> bool:
	return $TextBox.visible

func title(title_line: String) -> void:
	$Title.show_locking(title_line)
