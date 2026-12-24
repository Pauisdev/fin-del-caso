extends Node
@export_group("Scene settings")
@export_file var script_file: String

func _ready() -> void:	
    var csv = CsvParser.parse_file(script_file)
    ScriptManager.swap_script(csv)