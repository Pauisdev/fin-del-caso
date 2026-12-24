@icon("res://addons/csv_parser/icon.svg")
## [color=orange]↓ Low Level ↓[/color] Exports structured Arrays of String into CSV (or SSV, TSV, etc.) files or data 
## 
## Input fields need only be in plaintext, as the exporter properly escapes
## all special characters.
## [br][br]
## Use [CSVExporter] for a [color=green]↑ High Level ↑[/color] interface, which is
## slightly slower, but works on most types.
class_name DSVExporter extends RefCounted

static func _discard(_value: Variant) -> void:
	pass

## [b]Exports a structured [Array] of [String]s into a CSV (or SSV, TSV, etc.) file[/b][br]
## [br]
## After successfully opening the file, this function writes records (which do not
## necessarily need to be the same length) into the file as delimiter separated values.
## [br]
## Linebreaks are encoded as CRLF, delimiters and special characters (quotes - [code]'"'[/code],
## carriage returns - [code]'\r'[/code], and linebreaks- [code]'\n'[/code]) are properly
## escaped. This function expects the content of the individual fields to be
## plaintext.
## [br][br]
## If opening the file fails or an error occurs,
## this function will terminate with an error and return with [code]false[/code].
static func export(data: Array[PackedStringArray], file_path: String, delimiter: String) -> bool:
	if delimiter.length()!=1:
		push_error("'%s' is not a valid DSV delimiter! DSV delimiters must be characters of length 1!" % delimiter)
		return false
	if delimiter in ['"','\r','\n']:
		var delimit:='"' if delimiter=='"' else ("\\r" if delimiter=='\r' else "\\n")
		push_error("Invalid DSV delimiter '%s'! DSV delimiters must be characters other than linebreaks and quotes!" % delimit)
		return false
	var file: FileAccess=FileAccess.open(file_path,FileAccess.WRITE)
	if file==null:
		push_error("Opening file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return false
	var string:=export_string(data,delimiter)
	var res:=file.store_string(string)
	if !res:
		push_error("Writing to file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return false
	return true

## [b]Exports a structured [Array] of [String]s into delimiter separated values[/b][br]
## [br]
## This function combines records (which do not necessarily need to be the same length)
## into delimiter separated values.
## [br]
## Linebreaks are encoded as CRLF, delimiters and special characters (quotes - [code]'"'[/code],
## carriage returns - [code]'\r'[/code], and linebreaks- [code]'\n'[/code]) are properly
## escaped. This function expects the content of the individual fields to be
## plaintext.
## [br][br]
## If an error occurs, this function will terminate with an error and return with
## [code]false[/code].
static func export_string(data: Array[PackedStringArray], delimiter: String) -> String:
	var buffer:=""
	if delimiter.length()!=1:
		push_error("'%s' is not a valid DSV delimiter! DSV delimiters must be characters of length 1!" % delimiter)
		return ""
	if delimiter in ['"','\r','\n']:
		var delimit:='"' if delimiter=='"' else ("\\r" if delimiter=='\r' else "\\n")
		push_error("Invalid DSV delimiter '%s'! DSV delimiters must be characters other than linebreaks and quotes!" % delimit)
		return ""
	var record_len: int=data.map(func(line: PackedStringArray) -> int: return line.size()).max()
	var out: Array[PackedStringArray]=[]
	for i in data.size():
		out.push_back(PackedStringArray())
		for j in data[i].size(): _discard(out[i].push_back(data[i][j]))
		while out[i].size()<record_len: _discard(out[i].push_back(""))
	for i in out.size():
		for j in out[i].size():
			out[i][j]=out[i][j].replace('"',"\"\"")
			var record:=out[i][j]
			if delimiter in record || '"' in record || '\r' in record || '\n' in record:
				out[i][j]="\"%s\"" % record
	for records in out:
		buffer+="%s\r\n" % delimiter.join(records)
	return buffer


static func _tests() -> void:
	_test_rev_rfc_4180()
	_test_spec()

static func _test_rev_rfc_4180() -> void:
	_test_rev_rfc_4180_1()
	_test_rev_rfc_4180_3()
	_test_rev_rfc_4180_4()
	_test_rev_rfc_4180_6()
	_test_rev_rfc_4180_7()
static func _test_rev_rfc_4180_1() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ], ',')
	var rhs:="aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_rfc_4180_3() -> void:
	var lhs:=export_string([ ["field_name","field_name","field_name"], ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ], ',')
	var rhs:="field_name,field_name,field_name\r\naaa,bbb,ccc\r\nzzz,yyy,xxx\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_rfc_4180_4() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc"] ], ',')
	var rhs:="aaa,bbb,ccc\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_rfc_4180_6() -> void:
	var lhs:=export_string([ ["aaa","b\r\nbb","ccc"], ["zzz","yyy","xxx"] ], ',')
	var rhs:="aaa,\"b\r\nbb\",ccc\r\nzzz,yyy,xxx\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_rfc_4180_7() -> void:
	var lhs:=export_string([ ["aaa","b\"bb","ccc"] ], ',')
	var rhs:="aaa,\"b\"\"bb\",ccc\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])

static func _test_spec() -> void:
	_test_rev_spec_1()
	_test_rev_spec_3()
	_test_rev_spec_4()
	_test_rev_spec_5()
	_test_rev_spec_6()
	_test_rev_spec_7()
	_test_rev_spec_8()
	_test_rev_spec_11()
	_test_spec_14()
static func _test_rev_spec_1() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ], ',')
	var rhs:="aaa,bbb,ccc\r\nxxx,yyy,zzz\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_3() -> void:
	var lhs:=export_string([ ["field_1","field_2","field_3"], ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ], ',')
	var rhs:="field_1,field_2,field_3\r\naaa,bbb,ccc\r\nxxx,yyy,zzz\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_4() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc"], ["111","222","333","444"], ["xxx","yyy","zzz"] ], ',')
	var rhs:="aaa,bbb,ccc,\r\n111,222,333,444\r\nxxx,yyy,zzz,\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_5() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc",""], ["xxx","yyy","zzz",""] ], ',')
	var rhs:="aaa,bbb,ccc,\r\nxxx,yyy,zzz,\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_6() -> void:
	var lhs:=export_string([ ["aaa ","  bbb "," ccc"], [" xxx"," yyy  ","zzz "] ], ',')
	var rhs:="aaa ,  bbb , ccc\r\n xxx, yyy  ,zzz \r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_7() -> void:
	var lhs:=export_string([ ["aaa","b\r\nbb","ccc"], ["xxx","y, yy","zzz"] ], ',')
	var rhs:="aaa,\"b\r\nbb\",ccc\r\nxxx,\"y, yy\",zzz\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_8() -> void:
	var lhs:=export_string([ ["aaa", "b\"bb", "ccc"] ], ',')
	var rhs:="aaa,\"b\"\"bb\",ccc\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rev_spec_11() -> void:
	var lhs:=export_string([ ["10","true","0.3","","aaa"], ["11","false","2.13","","bbb"] ], ',')
	var rhs:="10,true,0.3,,aaa\r\n11,false,2.13,,bbb\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_14() -> void:
	var lhs:=export_string([ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ], ',')
	var rhs:="aaa,bbb,ccc\r\nxxx,yyy,zzz\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
