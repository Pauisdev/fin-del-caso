extends Node3D
const ENTRANCE_CSV = "uid://bnedufr7uypax"

func _ready() -> void:	
	var csv = CSVImporter.import(ENTRANCE_CSV)
	csv.pop_front()
	for line in csv:
		print(line)
		var actor = line[0] as String
		var function = line[1] as String
		var english_text = line[2] as String
		var _spanish_text = line[3] as String
		
		if function.to_lower() == "as title":
			$Ui.title(english_text)
		elif function.to_lower() == "hide all ui":
			$Ui.hide_all_ui()
		elif function.to_lower() == "show only textbox":
			$Ui.show_only_textbox()
		else:
			$Ui.say(english_text)
