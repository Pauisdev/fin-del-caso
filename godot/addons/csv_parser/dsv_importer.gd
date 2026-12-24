@icon("res://addons/csv_parser/icon.svg")
## [color=orange]↓ Low Level ↓[/color] Parses a CSV (or SSV, TSV, etc.) file or data into structured Arrays of String
## 
## This parser conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url].
## [br][br]
## Use [CSVImporter] for a [color=green]↑ High Level ↑[/color] interface, which is
## slightly slower, but parses fields to types.
class_name DSVImporter extends RefCounted

enum _LineEnd { CRLF, LF, CR, UNKNOWN }

static func _discard(_value: Variant) -> void:
	pass

## [b]Parses a CSV (or SSV, TSV, etc.) file into structured [Array]s of [String][/b][br]
## [br]
## This parser conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url].
## After successfully opening the file, this function interprets its content
## as UTF-8 encoded data.
## [br][br]
## If opening the file fails or an error occurs during parsing,
## this function will terminate with an error and return an empty [Array].
## In case of errors try opening the file in
## [url=https://en.wikipedia.org/wiki/Microsoft_Excel]MS Excel[/url] or
## [url=https://en.wikipedia.org/wiki/LibreOffice_Calc]Libreoffice Calc[/url]
## and save it as a [code].csv[/code] file. If all else should fail,
## consult the limitations defined in [method import_string].
static func import(file_path: String, delimiter: String) -> Array[PackedStringArray]:
	var file: FileAccess=FileAccess.open(file_path,FileAccess.READ)
	if file==null:
		push_error("Opening file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return []
	return import_string(file.get_as_text(), delimiter)

## [b]Parses DSV data into structured arrays of [String][/b][br]
## [br]
## This DSV parser conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url].
## [br]
## If an error occurs during parsing this function will terminate with an
## error and return an empty [Array].
## [br][br]
## [b]Limitations[/b]
## [br][br]
## Delimiters must be [String]s of length [code]1[/code] and must not be
## quotes ([code]'"'[/code]), carriage returns ([code]'\r'[/code]),
## or linebreaks ([code]'\n'[/code]). Further it is recommended that
## only ascii characters are used as delimiters.
## [br][br]
## Each line must have the same number of records (including headers)
## [codeblock lang=text]
## aaa,bbb,ccc
## 111,222,333,444 <- Invalid
## xxx,yyy,zzz
## [/codeblock]
## [codeblock lang=text]
## aaa,bbb,ccc, <- Valid
## 111,222,333,444
## xxx,yyy,zzz, <- Now each row has 4 records
## [/codeblock]
## Records containing carriage returns ([code]'\r'[/code]),
## linebreaks ([code]'\n'[/code]), quotes ([code]'"'[/code]),
## or the delimiter (usually [code]','[/code]) must be enclosed in quotes.
## [codeblock lang=text]
## aaa,"b
## bb",ccc
## xxx,"y, yy",zzz
## [/codeblock]
## A quote ([code]'"'[/code]) appearing inside a record must be escaped with
## another.
## [codeblock lang=text]
## aaa,"b""bb",ccc
## [/codeblock]
## Spaces are considered as part of a record, except if the field is enclosed
## inside quotes.inside
## [codeblock lang=text]
## aaa , bbb , ccc <- Every record has leading or trailing spaces
## xxx , "y, yy"  , zzz <- Except "y, yy" as it's enclosed in quotes
## [/codeblock]
## It is unnecessary to state that [DSVParser] does not convert
## records to types found inside Godot, instead it leaves fields
## as [String]s.
static func import_string(string: String, delimiter: String) -> Array[PackedStringArray]:
	if delimiter.length()!=1:
		push_error("'%s' is not a valid DSV delimiter! DSV delimiters must be characters of length 1!" % delimiter)
		return []
	if delimiter in ['"','\r','\n']:
		var delimit:='"' if delimiter=='"' else ("\\r" if delimiter=='\r' else "\\n")
		push_error("Invalid DSV delimiter '%s'! DSV delimiters must be characters other than linebreaks and quotes!" % delimit)
		return []
	var buffer:=""
	var records: PackedStringArray=[]
	var out: Array[PackedStringArray]=[]
	var record_len:=-1
	var inside_quotes:=false
	var ignore_spaces:=false
	var line_end: _LineEnd=_LineEnd.UNKNOWN
	var i:=0
	while i<string.length():
		var prev:="" if i-1<0 else string[i-1]
		var ch:=string[i]
		var next:="" if i+1>=string.length() else string[i+1]
		if ch=='"':
			if !inside_quotes:
				if buffer.is_empty():
					inside_quotes=true
				elif buffer.count(" ")==buffer.length():
					buffer=""
					push_warning("DSV record contains trailing whitespace outside of quotes! Ignoring spaces")
					ignore_spaces=true
					inside_quotes=true
				else:
					push_error("DSV records containing quotes must be enclosed inside quotes then escaped via another!\nExample: \"Amy said \"\"Hello\"\".\"")
					return []
			elif next=='"':
				buffer+='"'
				i+=1
			else: inside_quotes=false
		elif ch==delimiter:
			if inside_quotes: buffer+=delimiter
			else: _discard(records.push_back(buffer));ignore_spaces=false;buffer=""
		elif ch=='\r':
			if inside_quotes: buffer+='\r'
			else:
				match line_end:
					_LineEnd.CRLF: pass
					_LineEnd.LF:
						push_error("DSV records containing CR must be enclosed in quotes!")
						return []
					_LineEnd.CR:
						if record_len<0: record_len=records.size()+1
						if records.size()+1==record_len:
							_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
							out.push_back(records);records=[]
						else:
							push_error("The number of DSV records in a line does not match previous ones!")
							return []
					_LineEnd.UNKNOWN:
						if next=='\n': line_end=_LineEnd.CRLF
						else:
							line_end=_LineEnd.CR
							if record_len<0: record_len=records.size()+1
							if records.size()+1==record_len:
								_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
								out.push_back(records);records=[]
							else:
								push_error("The number of DSV records in a line does not match previous ones!")
								return []
		elif ch=='\n':
			if inside_quotes: buffer+='\n'
			else:
				match line_end:
					_LineEnd.CRLF:
						if prev!='\r':
							push_error("DSV records containing LF must be enclosed in quotes!")
							return []
						else:
							if record_len<0: record_len=records.size()+1
							if records.size()+1==record_len:
								_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
								out.push_back(records);records=[]
							else:
								push_error("The number of DSV records in a line does not match previous ones!")
								return []
					_LineEnd.LF:
						if record_len<0: record_len=records.size()+1
						if records.size()+1==record_len:
							_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
							out.push_back(records);records=[]
						else:
							push_error("The number of DSV records in a line does not match previous ones!")
							return []
					_LineEnd.CR:
						push_error("DSV records containing LF must be enclosed in quotes!")
						return []
					_LineEnd.UNKNOWN:
						line_end=_LineEnd.LF
						if record_len<0: record_len=records.size()+1
						if records.size()+1==record_len:
							_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
							out.push_back(records);records=[]
						else:
							push_error("The number of DSV records in a line does not match previous ones!")
							return []
		else:
			if inside_quotes || !ignore_spaces:
				buffer+=ch
			elif ch==' ' && ignore_spaces:
				pass
			else:
				push_error("DSV records containing quotes must be enclosed inside quotes then escaped via another!\nExample: \"Amy said \"\"Hello\"\".\"")
				return []
		i+=1
	if (records.size()==record_len-1 || record_len<0) && (record_len>1 || !buffer.is_empty()): # No ending linebreak with correct record size
		if inside_quotes:
			push_error("Unmatched quotes found inside records of DSV data!")
			return []
		else:
			_discard(records.push_back(buffer));ignore_spaces=false;buffer=""
			out.push_back(records);records=[]
	elif !records.is_empty() || !buffer.is_empty(): # No ending linebreak with
		push_error("The number of DSV records in a line does not match previous ones!")
		return []
	return out


static func _tests() -> void:
	_test_rfc_4180()
	_test_spec()

static func _test_rfc_4180() -> void:
	_test_rfc_4180_1()
	_test_rfc_4180_2()
	_test_rfc_4180_3()
	_test_rfc_4180_4()
	_test_rfc_4180_5()
	_test_rfc_4180_6()
	_test_rfc_4180_7()
static func _test_rfc_4180_1() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_2() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nzzz,yyy,xxx", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_3() -> void:
	var lhs:=import_string("field_name,field_name,field_name\r\naaa,bbb,ccc\r\nzzz,yyy,xxx\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["field_name","field_name","field_name"], ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_4() -> void:
	var lhs:=import_string("aaa,bbb,ccc", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_5() -> void:
	var lhs:=import_string("\"aaa\",\"bbb\",\"ccc\"\r\nzzz,yyy,xxx", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["zzz","yyy","xxx"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_6() -> void:
	var lhs:=import_string("\"aaa\",\"b\r\nbb\",\"ccc\"\r\nzzz,yyy,xxx", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","b\r\nbb","ccc"], ["zzz","yyy","xxx"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_rfc_4180_7() -> void:
	var lhs:=import_string("\"aaa\",\"b\"\"bb\",\"ccc\"", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","b\"bb","ccc"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])

static func _test_spec() -> void:
	_test_spec_1()
	_test_spec_2()
	_test_spec_3()
	_test_spec_4()
	_test_spec_5()
	_test_spec_6()
	_test_spec_7()
	_test_spec_8()
	_test_spec_9()
	_test_spec_10()
	_test_spec_11()
	_test_spec_13_CRLF()
	_test_spec_13_LF()
	_test_spec_13_CR()
static func _test_spec_1() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nxxx,yyy,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_2() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nxxx,yyy,zzz", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_3() -> void:
	var lhs:=import_string("field_1,field_2,field_3\r\naaa,bbb,ccc\r\nxxx,yyy,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["field_1","field_2","field_3"], ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_4() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\n111,222,333,444\r\nxxx,yyy,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_5() -> void:
	var lhs:=import_string("aaa,bbb,ccc,\r\nxxx,yyy,zzz,\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc",""], ["xxx","yyy","zzz",""] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_6() -> void:
	var lhs:=import_string("aaa ,  bbb , ccc\r\n xxx, yyy  ,zzz \r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa ","  bbb "," ccc"], [" xxx"," yyy  ","zzz "] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_7() -> void:
	var lhs:=import_string("aaa,\"b\r\nbb\",ccc\r\nxxx,\"y, yy\",zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","b\r\nbb","ccc"], ["xxx","y, yy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_8() -> void:
	var lhs:=import_string("aaa,\"b\"\"bb\",ccc\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa", "b\"bb", "ccc"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_9() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nxxx,  \"y, yy\" ,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","y, yy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_10() -> void:
	var lhs:=import_string("\"aaa\",\"bbb\",\"ccc\"\r\n\"xxx\",yyy,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_11() -> void:
	var lhs:=import_string("10,true,0.3,,aaa\r\n11,false,2.13,,bbb\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["10","true","0.3","","aaa"], ["11","false","2.13","","bbb"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_13_CRLF() -> void:
	var lhs:=import_string("aaa,bbb,ccc\r\nxxx,yyy,zzz\r\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_13_LF() -> void:
	var lhs:=import_string("aaa,bbb,ccc\nxxx,yyy,zzz\n", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_13_CR() -> void:
	var lhs:=import_string("aaa,bbb,ccc\rxxx,yyy,zzz\r", ',')
	var rhs: Array[PackedStringArray]=[ ["aaa","bbb","ccc"], ["xxx","yyy","zzz"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
