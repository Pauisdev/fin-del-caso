extends CanvasLayer
signal finished_execution

const NORMAL_SIZE_TEXT_BOX := preload("uid://dp47tl488p62j")
const BIG_SIZE_TEXT_BOX := preload("uid://dwae2t4fmr6ik")

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func hide_title():
	_hide_title()
	finished_execution.emit()

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func show_title():
	_show_title()
	finished_execution.emit()

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func show_speaking():
	_show_speaking()
	finished_execution.emit()

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func show_non_speaking():
	_show_non_speaking()
	finished_execution.emit()

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func hide_all():
	_hide_all()
	finished_execution.emit()

## Caution: Sends finished_execution. Use '_' for a silent alternative.
func show_only_textbox():
	_show_only_textbox()
	finished_execution.emit()

func say(text: String) -> void:
	$TextBox.show_text(text)

func title(title_text: String) -> void:
	$Title.show_text(title_text)

## Doesn't send finished_execution.
func display_actor(actor_name: String) -> void:
	if len(actor_name) >= 8:
		$Actor.size.x = 400.0
		$TextBox.texture = BIG_SIZE_TEXT_BOX
	else:
		$Actor.size.x = 224.0
		$TextBox.texture = NORMAL_SIZE_TEXT_BOX
	$Actor.text = "[color=#ff0]" + actor_name

func _ready() -> void:
	$TextBox.connect("show_finished", on_show_finished)
	$Title.connect("show_finished", on_show_finished)

func on_show_finished():
	finished_execution.emit()

func _show_speaking():
	$TextBox/Text.size.x = 550.0
	$Actor.show()
	$TextBox.show()
	$Shadow.show()
	$Character.show()
	$Badge.show()
	$Inventory.hide()

func _show_non_speaking():
	$Actor.hide()
	$TextBox.hide()
	$Shadow.hide()
	$Character.hide()
	$Badge.hide()
	$Inventory.show()

func _hide_all():
	_show_non_speaking()
	$Inventory.hide()

func _show_only_textbox():
	_hide_all()
	$TextBox/Text.size.x = 903.0
	$Actor.show()
	$TextBox.show()

func _hide_title():
	$Title.hide()

func _show_title():
	$Title.show()
