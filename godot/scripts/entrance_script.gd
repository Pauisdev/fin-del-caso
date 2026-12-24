extends Node3D
const ENTRANCE_CSV = "uid://bnedufr7uypax"

func _ready() -> void:	
	var csv = CSVImporter.import(ENTRANCE_CSV)
	csv.pop_front()
	for line in csv:
		var actor = line[0]
		var function = line[1]
		var english_text = line[2]
		var _spanish_text = line[3]
		$Ui.say(english_text)
