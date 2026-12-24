@icon("res://addons/csv_parser/icon.svg")
## [color=green]↑ High Level ↑[/color] Parses a CSV (or SSV, TSV, etc.) file or data into Arrays of rows / structures
## 
## This parser mostly conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] and
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url].
## [br][br]
## Use [DSVImporter] for a [color=orange]↓ Low Level ↓[/color] interface, which is
## faster, but does not parse [String]s.
class_name CSVImporter extends RefCounted

## [b]Whether to cast fields inside a column into the same type[/b][br]
## [br]
## Toggling this off can be useful when a column has variadic
## data in it.
static var cast_fields_to_same_type: bool = true

## [b]Parses a CSV (or SSV, TSV, etc.) file into structured [Array]s of rows[/b][br]
## [br]
## Reads and interprets data as lines and transforms it into a 2 dimensional array with
## uniform dimensions along rows (i.e. [code]resuls[i].size() == resuls[j].size()[/code]).
## [br][br]
## This parser mostly conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url], and provides methods
## for converting [String]s to [Variant]s, which are used by default.
## 
## Technically a maximally compliant implementation can be used accordingly
## [codeblock]
## CSVImporter.import(
##     file_path, ',',
##     func(val: String, _args: Array) -> Variant: return val
## )
## [/codeblock]
## though in practice automatic conversions are more useful.
## 
## After successfully opening the file, this function interprets its content
## as UTF-8 encoded data.
## [br][br]
## If opening the file fails or an error occurs during parsing,
## this function will terminate with an error and return an empty [Array].
## In case of errors try opening the file in
## [url=https://en.wikipedia.org/wiki/Microsoft_Excel]MS Excel[/url] or
## [url=https://en.wikipedia.org/wiki/LibreOffice_Calc]Libreoffice Calc[/url]
## and save it as a [code].csv[/code] file. If all else should fail,
## consult the limitations defined in [method DSVImporter.import_string].
static func import(file_path: String, delimiter: String=',', str2var: Callable=_parse_record, ...args: Array) -> Array[Array]:
	var file: FileAccess=FileAccess.open(file_path,FileAccess.READ)
	if file==null:
		push_error("Opening file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return []
	return import_string(file.get_as_text(), delimiter, str2var, args)

## [b]Parses DSV data into structured [Array]s of rows[/b][br]
## [br]
## Reads and interprets data as lines and transforms it into a 2 dimensional array with
## uniform dimensions along rows (i.e. [code]resuls[i].size() == resuls[j].size()[/code]).
## [br][br]
## This parser mostly conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url], and provides methods
## for converting [String]s to [Variant]s, which are used by default.
## 
## Technically a maximally compliant implementation can be used accordingly
## [codeblock]
## CSVImporter.import_string(
##     string, ',',
##     func(val: String, _args: Array) -> Variant: return val
## )
## [/codeblock]
## though in practice automatic conversions are more useful.
## [br]
## If an error occurs during parsing this function will terminate with an
## error and return an empty [Array].
## [br][br]
## If an error occurs during parsing, this function will terminate with an
## error and return an empty [Array].
## In case of obscure errors, please consult the limitations defined in
## [method DSVImporter.import_string].
static func import_string(string: String, delimiter: String=',', str2var: Callable=_parse_record, ...args: Array) -> Array[Array]:
	var out: Array[Array]=[]
	var data:=DSVImporter.import_string(string, delimiter)
	var types: Array[Variant.Type]=[]
	for k in data.size():
		var records:=data[k]
		var line: Array=[]
		for i in records.size():
			var record:=records[i]
			if i<types.size() && types[i]==TYPE_STRING:
				line.push_back(record)
				continue
			var res: Variant=str2var.call(record,args)
			if cast_fields_to_same_type:
				if i>=types.size(): types.push_back(typeof(res))
				var ty:=_compare(typeof(res),types[i])
				var old_ty:=types[i]
				if ty!=types[i]:
					types[i]=ty
					for j in out.size():
						if i<out[j].size():
							out[j][i]=_cast(old_ty,ty,out[j][i],data[j][i])
				line.push_back(_cast(typeof(res),ty,res,records[i]))
			else: line.push_back(res)
		out.push_back(line)
	return out

## [b]Parses a CSV (or SSV, TSV, etc.) file into [Array]s of structures[/b][br]
## [br]
## Reads and interprets data as structures of the same type and transforms it into 
## [Array]s of [Dictionary]s.
## [br][br]
## This parser mostly conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url], and provides methods
## for converting [String]s to [Variant]s, which are used by default.
## 
## Technically a maximally compliant implementation can be used accordingly
## [codeblock]
## CSVImporter.import_with_headers(
##     file_path, ',',
##     func(val: String, _args: Array) -> Variant: return val
## )
## [/codeblock]
## though in practice automatic conversions are more useful.
## 
## After successfully opening the file, this function interprets its content
## as UTF-8 encoded data.
## [br][br]
## If opening the file fails or an error occurs during parsing,
## this function will terminate with an error and return an empty [Array].
## In case of errors try opening the file in
## [url=https://en.wikipedia.org/wiki/Microsoft_Excel]MS Excel[/url] or
## [url=https://en.wikipedia.org/wiki/LibreOffice_Calc]Libreoffice Calc[/url]
## and save it as a [code].csv[/code] file. If all else should fail,
## consult the limitations defined in [method DSVImporter.import_string].
static func import_with_headers(file_path: String, delimiter: String=',', str2var: Callable=_parse_record, ...args: Array) -> Array[Dictionary]:
	var file: FileAccess=FileAccess.open(file_path,FileAccess.READ)
	if file==null:
		push_error("Opening file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return []
	return import_string_with_headers(file.get_as_text(), delimiter, str2var, args)

## [b]Parses DSV data into [Array]s of structures[/b][br]
## [br]
## Reads and interprets data as structures of the same type and transforms it into 
## [Array]s of [Dictionary]s.
## [br][br]
## This parser mostly conforms to
## [url=https://datatracker.ietf.org/doc/html/rfc4180]RFC 4180[/url] as well as 
## [url=https://csv-spec.org/]CSV Spec 0.9.0-draft.2[/url], and provides methods
## for converting [String]s to [Variant]s, which are used by default.
## 
## Technically a maximally compliant implementation can be used accordingly
## [codeblock]
## CSVImporter.import_string_with_headers(
##     string, ',',
##     func(val: String, _args: Array) -> Variant: return val
## )
## [/codeblock]
## though in practice automatic conversions are more useful.
## [br]
## If an error occurs during parsing this function will terminate with an
## error and return an empty [Array].
## [br][br]
## If an error occurs during parsing, this function will terminate with an
## error and return an empty [Array].
## In case of obscure errors, please consult the limitations defined in
## [method DSVImporter.import_string].
static func import_string_with_headers(string: String, delimiter: String=',', str2var: Callable=_parse_record, ...args: Array) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	var data:=DSVImporter.import_string(string, delimiter)
	var types: Array[Variant.Type]=[]
	var head: PackedStringArray=data[0]
	for k in range(1,data.size()):
		var records:=data[k]
		var dict: Dictionary={}
		for i in records.size():
			var record:=records[i]
			if i<types.size() && types[i]==TYPE_STRING:
				dict[head[i]]=record
				continue
			var res: Variant=str2var.call(record,args)
			if cast_fields_to_same_type:
				if i>=types.size(): types.push_back(typeof(res))
				var ty:=_compare(typeof(res),types[i])
				var old_ty:=types[i]
				if ty!=types[i]:
					types[i]=ty
					for j in out.size():
						if head[i] in out[j]:
							out[j][head[i]]=_cast(old_ty,ty,out[j][head[i]],data[j+1][i])
				dict[head[i]]=_cast(typeof(res),ty,res,records[i])
			else: dict[head[i]]=res
		out.push_back(dict)
	return out

static func _compare(ty1: Variant.Type, ty2: Variant.Type) -> Variant.Type:
	if ty1==ty2: return ty1
	match [ty1,ty2]:
		[TYPE_INT,TYPE_FLOAT],[TYPE_FLOAT,TYPE_INT]: return TYPE_FLOAT
		[TYPE_VECTOR2,TYPE_VECTOR2I],[TYPE_VECTOR2I,TYPE_VECTOR2]: return TYPE_VECTOR2
		[TYPE_VECTOR3,TYPE_VECTOR3I],[TYPE_VECTOR3I,TYPE_VECTOR3]: return TYPE_VECTOR3
		[TYPE_VECTOR4,TYPE_VECTOR4I],[TYPE_VECTOR4I,TYPE_VECTOR4]: return TYPE_VECTOR4
		[TYPE_NIL,var ty]: return ty
		[var ty,TYPE_NIL]: return ty
	return TYPE_STRING

static func _cast(old_ty: Variant.Type, ty: Variant.Type, res: Variant, record: String) -> Variant:
	if old_ty==ty: return res
	if ty==TYPE_STRING: return record
	if res==null: return res
	match ty:
		TYPE_FLOAT: return res as float
		TYPE_VECTOR2: return res as Vector2
		TYPE_VECTOR3: return res as Vector3
		TYPE_VECTOR4: return res as Vector4
	return res

static func _parse_record(record: String, _args: Array) -> Variant:
	if record.is_empty(): return null													  # TYPE_NIL
	elif record in ["true","True","TRUE"]: return true									  # TYPE_BOOL
	elif record in ["false","False","FALSE"]: return false								  # TYPE_BOOL
	elif record.is_valid_int(): return record.to_int()									  # TYPE_INT
	elif record.is_valid_float(): return record.to_float()								  # TYPE_FLOAT
	elif record.begins_with("PackedColorArray(") && record.ends_with(')'): 								# TYPE_PACKED_COLOR_ARRAY
		var res: Variant = str_to_var(record)
		var arr: Variant = str_to_var("[%s]" % record.trim_prefix("PackedColorArray(").trim_suffix(')'))
		if res==null && typeof(arr)==TYPE_ARRAY: return PackedColorArray(arr as Array)
		else: return res
	elif record.begins_with("Color(") && record.ends_with(')'):								# TYPE_COLOR
		var col: Variant = str_to_var(record)
		if col==null: return record
		else: return col
	elif record.begins_with('#') && record.is_valid_html_color(): return Color.html(record)	# TYPE_COLOR
	var rec: Variant = str_to_var(record)
	if rec==null: return record
	elif record.begins_with("Vector2i(") && record.ends_with(')'): return rec	  # TYPE_VECTOR2I
	elif record.begins_with("Vector2(") && record.ends_with(')'): return rec	  # TYPE_VECTOR2
	elif record.begins_with("Vector3i(") && record.ends_with(')'): return rec	  # TYPE_VECTOR3I
	elif record.begins_with("Vector3(") && record.ends_with(')'): return rec	  # TYPE_VECTOR3
	elif record.begins_with("Vector4i(") && record.ends_with(')'): return rec	  # TYPE_VECTOR4I
	elif record.begins_with("Vector4(") && record.ends_with(')'): return rec	  # TYPE_VECTOR4
	elif record.begins_with("Rect2i(") && record.ends_with(')'): return rec		  # TYPE_RECT2I
	elif record.begins_with("Rect2(") && record.ends_with(')'): return rec		  # TYPE_RECT2
	elif record.begins_with("AABB(") && record.ends_with(')'): return rec		  # TYPE_AABB
	elif record.begins_with("Transform2D(") && record.ends_with(')'): return rec  # TYPE_TRANSFORM2D
	elif record.begins_with("Basis(") && record.ends_with(')'): return rec		  # TYPE_BASIS
	elif record.begins_with("Transform3D(") && record.ends_with(')'): return rec  # TYPE_TRANSFORM3D
	elif record.begins_with("Projection(") && record.ends_with(')'): return rec	  # TYPE_PROJECTION
	elif record.begins_with("Quaternion(") && record.ends_with(')'): return rec	  # TYPE_QUATERNION
	elif record.begins_with("&\"") && record.ends_with('"'): return rec			  # TYPE_STRING_NAME
	elif record.begins_with("NodePath(") && record.ends_with(')'): return rec	  # TYPE_NODEPATH
	elif record.begins_with("[") && record.ends_with("]"): return rec			  # TYPE_ARRAY
	elif record.begins_with("Array[") && record.ends_with("])"): return rec		  # TYPE_ARRAY
	elif record.begins_with("PackedByteArray(") && record.ends_with(')'): return rec	# TYPE_PACKED_BYTE_ARRAY
	elif record.begins_with("PackedInt32Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_INT32_ARRAY
	elif record.begins_with("PackedInt64Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_INT64_ARRAY
	elif record.begins_with("PackedFloat32Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_FLOAT32_ARRAY
	elif record.begins_with("PackedFloat64Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_FLOAT64_ARRAY
	elif record.begins_with("PackedStringArray(") && record.ends_with(')'): return rec	# TYPE_PACKED_STRING_ARRAY
	elif record.begins_with("PackedVector2Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_VECTOR2_ARRAY
	elif record.begins_with("PackedVector3Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_VECTOR3_ARRAY
	elif record.begins_with("PackedVector4Array(") && record.ends_with(')'): return rec	# TYPE_PACKED_VECTOR4_ARRAY
	elif record.begins_with("{") && record.ends_with("}"): return rec					# TYPE_DICTIONARY
	elif record.begins_with("Dictionary[") && record.ends_with("})"): return rec		# TYPE_DICTIONARY
	return record																		# TYPE_STRING


static func _tests() -> void:
	_test_rev_spec_11()
	_test_types()
	_test_conversions()

static func _test_rev_spec_11() -> void:
	var lhs:=import_string("10,true,0.3,,aaa\r\n11,false,2.13,,bbb\r\n", ',')
	var rhs: Array[Array]=[ [10, true, 0.3, null, "aaa"], [11, false, 2.13, null, "bbb"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])

static func _test_types() -> void:
	_test_types_null()
	_test_types_bool()
	_test_types_int()
	_test_types_float()
	_test_types_color()
	_test_types_string()
	_test_types_vector2()
	_test_types_vector3()
	_test_types_vector4()
	_test_types_rect2()
	_test_types_aabb()
	_test_types_transform2d()
	_test_types_basis()
	_test_types_transform3d()
	_test_types_projection()
	_test_types_quaternion()
	_test_types_stringname()
	_test_types_nodepath()
	_test_types_array()
	_test_types_packedbytearray()
	_test_types_packedint32array()
	_test_types_packedint64_array()
	_test_types_packedfloat32array()
	_test_types_packedfloat64array()
	_test_types_packedvector2array()
	_test_types_packedvector3array()
	_test_types_packedvector4array()
	_test_types_packedstringarray()
	_test_types_packedcolorarray()
	_test_types_dictionary()
static func _test_types_null() -> void:
	var lhs:=import_string("\r\n", ',')
	var rhs: Array[Array]=[ [null] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_bool() -> void:
	var lhs:=import_string("true,false\r\nTrue,False\r\nTRUE,FALSE\r\n", ',')
	var rhs: Array[Array]=[ [true, false], [true, false], [true, false] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_int() -> void:
	var lhs:=import_string("0,27\r\n9223372036854775807,-9223372036854775808\r\n9223372036854775808,-9223372036854775809\r\n", ',')
	var rhs: Array[Array]=[ [0, 27],
		[9_223_372_036_854_775_807, -9_223_372_036_854_775_808],
		[-9_223_372_036_854_775_808, 9_223_372_036_854_775_807]
	]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_float() -> void:
	var lhs:=import_string("0.0,0.5\r\n1.0,-1.0\r\n1.79769e308,-1.79769e308\r\n", ',')
	var rhs: Array[Array]=[
		[0.0, 0.5],
		[1.0, -1.0],
		[1.79769e308,-1.79769e308]
	]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_color() -> void:
	var lhs:=import_string("\"Color(1,0,0,1)\",#00FF00,#0000ff\r\n", ',')
	var rhs: Array[Array]=[ [Color.RED, Color.GREEN, Color.BLUE] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_string() -> void:
	var lhs:=import_string("Hello,World!\r\n", ',')
	var rhs: Array[Array]=[ ["Hello", "World!"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector2() -> void:
	var lhs:=import_string("\"Vector2(0,1)\",\"Vector2i(1,0)\"\r\n\"Vector2(3.40282347e38,-3.40282347e38)\",\"Vector2i(2147483647,-2147483648)\"\r\n", ',')
	var rhs: Array[Array]=[
		[Vector2(0,1), Vector2i(1,0)],
		[Vector2(3.40282347e38,-3.40282347e38), Vector2i(2_147_483_647,-2_147_483_648)]
	]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector3() -> void:
	var lhs:=import_string("\"Vector3(1,0,-1)\",\"Vector3i(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [Vector3(1,0,-1), Vector3i(-1,0,1)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector4() -> void:
	var lhs:=import_string("\"Vector4(1,0,-1,0)\",\"Vector4i(-1,0,1,0)\"\r\n", ',')
	var rhs: Array[Array]=[ [Vector4(1,0,-1,0), Vector4i(-1,0,1,0)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_rect2() -> void:
	var lhs:=import_string("\"Rect2(0,0,10,20)\",\"Rect2i(10,20,30,40)\"\r\n", ',')
	var rhs: Array[Array]=[ [Rect2(0,0,10,20), Rect2i(10,20,30,40)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_aabb() -> void:
	var lhs:=import_string("\"AABB(1,2,3,4,5,6)\"\r\n", ',')
	var rhs: Array[Array]=[ [AABB(Vector3(1,2,3),Vector3(4,5,6))] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_transform2d() -> void:
	var lhs:=import_string("\"Transform2D(1,0,0,1,0,0)\"\r\n", ',')
	var rhs: Array[Array]=[ [Transform2D(Vector2(1,0),Vector2(0,1),Vector2(0,0))] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_basis() -> void:
	var lhs:=import_string("\"Basis(1,0,0,0,1,0,0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [Basis(Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1))] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_transform3d() -> void:
	var lhs:=import_string("\"Transform3D(1,0,0,0,1,0,0,0,1,0,0,0)\"\r\n", ',')
	var rhs: Array[Array]=[ [Transform3D(Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1),Vector3(0,0,0))] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_projection() -> void:
	var lhs:=import_string("\"Projection(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [Projection(Vector4(1,0,0,0),Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(0,0,0,1))] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_quaternion() -> void:
	var lhs:=import_string("\"Quaternion(1,2,3,4)\"\r\n", ',')
	var rhs: Array[Array]=[ [Quaternion(1,2,3,4)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_stringname() -> void:
	var lhs:=import_string("\"&\"\"StringName\"\"\"\r\n", ',')
	var rhs: Array[Array]=[ [&"StringName"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_nodepath() -> void:
	var lhs:=import_string("\"NodePath(\"\"/root\"\")\"\r\n", ',')
	var rhs: Array[Array]=[ [^"/root"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_array() -> void:
	var lhs:=import_string("\"[1,2.0,\"\"Hello World\"\"]\",\"Array[int]([1,2,3])\"\r\n", ',')
	var rhs: Array[Array]=[ [[1,2.0,"Hello World"], [1,2,3]] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedbytearray() -> void:
	var lhs:=import_string("\"PackedByteArray(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedByteArray([-1,0,1])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedint32array() -> void:
	var lhs:=import_string("\"PackedInt32Array(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedInt32Array([-1,0,1])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedint64_array() -> void:
	var lhs:=import_string("\"PackedInt64Array(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedInt64Array([-1,0,1])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedfloat32array() -> void:
	var lhs:=import_string("\"PackedFloat32Array(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedFloat32Array([-1,0,1])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedfloat64array() -> void:
	var lhs:=import_string("\"PackedFloat64Array(-1,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedFloat64Array([-1,0,1])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector2array() -> void:
	var lhs:=import_string("\"PackedVector2Array(1,0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedVector2Array([Vector2(1,0),Vector2(0,1)])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector3array() -> void:
	var lhs:=import_string("\"PackedVector3Array(1,0,0,0,1,0,0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedVector3Array([Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1)])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector4array() -> void:
	var lhs:=import_string("\"PackedVector4Array(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [
			PackedVector4Array([
				Vector4(1,0,0,0),Vector4(0,1,0,0),
				Vector4(0,0,1,0),Vector4(0,0,0,1)
			])
		]
	]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedstringarray() -> void:
	var lhs:=import_string("\"PackedStringArray(\"\"Hello\"\",\"\"World\"\")\"\r\n", ',')
	var rhs: Array[Array]=[ [PackedStringArray(["Hello","World"])] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedcolorarray() -> void:
	var lhs:=import_string("\"PackedColorArray(1,0,0,1,0,1,0,1,0,0,1,1)\",\"PackedColorArray(#ffffff,#000000)\"\r\n", ',')
	var rhs: Array[Array]=[ [
		PackedColorArray([Color.RED,Color.GREEN,Color.BLUE]),
		PackedColorArray([Color.WHITE,Color.BLACK])
	] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_dictionary() -> void:
	var lhs:=import_string("\"{1:2,\"\"Hello\"\":\"\"World\"\"}\",\"Dictionary[float,int]({1.0:1,2.0:2})\"\r\n", ',')
	var rhs: Array[Array]=[ [{1:2,"Hello":"World"}, {1.0:1,2.0:2}] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])

static func _test_conversions() -> void:
	_test_conversions_float()
	_test_conversions_vector2()
	_test_conversions_vector3()
	_test_conversions_vector4()
	_test_conversions_null()
	_test_conversions_string()
static func _test_conversions_float() -> void:
	var lhs:=import_string("0\r\n1.0\r\n2\r\n", ',')
	var rhs: Array[Array]=[ [0.0], [1.0], [2.0] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_conversions_vector2() -> void:
	var lhs:=import_string("\"Vector2i(1,0)\"\r\n\"Vector2(0,1)\"\r\n\"Vector2i(0,0)\"\r\n", ',')
	var rhs: Array[Array]=[ [Vector2(1,0)], [Vector2(0,1)], [Vector2(0,0)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_conversions_vector3() -> void:
	var lhs:=import_string("\"Vector3i(1,0,0)\"\r\n\"Vector3(0,1,0)\"\r\n\"Vector3i(0,0,1)\"\r\n", ',')
	var rhs: Array[Array]=[ [Vector3(1,0,0)], [Vector3(0,1,0)], [Vector3(0,0,1)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_conversions_vector4() -> void:
	var lhs:=import_string("\"Vector4i(1,0,0,0)\"\r\n\"Vector4(0,1,0,0)\"\r\n\"Vector4i(0,0,1,0)\"\r\n", ',')
	var rhs: Array[Array]=[ [Vector4(1,0,0,0)], [Vector4(0,1,0,0)], [Vector4(0,0,1,0)] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_conversions_null() -> void:
	var lhs:=import_string("1,4.0,\r\n,2.0,Hello\r\n2,,World\r\n", ',')
	var rhs: Array[Array]=[ [1,4.0,""], [null,2.0,"Hello"], [2,null,"World"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_conversions_string() -> void:
	var lhs:=import_string("1\r\n2.0\r\nHello\r\n", ',')
	var rhs: Array[Array]=[ ["1"], ["2.0"], ["Hello"] ]
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
