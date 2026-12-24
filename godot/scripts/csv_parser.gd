extends Node

## Accepts any type of path to the file.
## Converts a .csv file into an array of arrays of strings.
func parse_file(uri: String) -> Array[Array]:
	var csv = CSVImporter.import(uri)
	csv.pop_front()
	return csv