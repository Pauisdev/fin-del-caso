@icon("res://addons/csv_parser/icon.svg")
## [color=green]↑ High Level ↑[/color] Exports Arrays of rows / structures into CSV (or SSV, TSV, etc.) files or data 
## 
## Types are automatically converted by functions, which return whether or not the
## operation was a success.
## [br][br]
## Use [DSVExporter] for a [color=orange]↓ Low Level ↓[/color] interface, which is
## faster, but only works on [String]s.
class_name CSVExporter extends RefCounted

static func _discard(_value: Variant) -> void:
	pass

## [b]Exports a structured [Array] of rows into a CSV (or SSV, TSV, etc.) file[/b][br]
## [br]
## After successfully opening the file, this function stringifies and writes records
## (which do not necessarily need to be the same length) into the file as delimiter
## separated values.
## [br]
## If opening the file fails or an error occurs,
## this function will terminate with an error and return with [code]false[/code].
static func export(data: Array[Array], file_path: String, delimiter: String=',', var2str: Callable=_stringify, ...args: Array) -> bool:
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
	args.push_front(var2str);args.push_front(delimiter);args.push_front(data)
	var string: String=export_string.callv(args)
	var res:=file.store_string(string)
	if !res:
		push_error("Writing to file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return false
	return true

## [b]Exports a structured [Array] of rows into delimiter separated values[/b][br]
## [br]
## This function this function stringifies and combines records (which do not necessarily
## need to be the same length) into delimiter separated values.
## [br]
## If an error occurs, this function will terminate with an error and return with
## [code]false[/code].
static func export_string(data: Array[Array], delimiter: String=',', var2str: Callable=_stringify, ...args: Array) -> String:
	var out: Array[PackedStringArray]=[]
	for line in data:
		var arr: PackedStringArray=[]
		for elem: Variant in line:
			_discard(arr.push_back(var2str.call(elem,args) as String))
		out.push_back(arr)
	return DSVExporter.export_string(out, delimiter)

## [b]Exports an [Array] of structures into a CSV (or SSV, TSV, etc.) file[/b][br]
## [br]
## After successfully opening the file, this function stringifies and writes structures
## into the file as delimiter separated
## values.
## [br]
## If opening the file fails or an error occurs,
## this function will terminate with an error and return with [code]false[/code].
static func export_with_headers(data: Array[Dictionary], file_path: String, delimiter: String=',', var2str: Callable=_stringify, ...args: Array) -> bool:
	var file: FileAccess=FileAccess.open(file_path,FileAccess.WRITE)
	if file==null:
		push_error("Opening file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return false
	args.push_front(var2str);args.push_front(delimiter);args.push_front(data)
	var string: String=export_string_with_headers.callv(args)
	print(string)
	var res:=file.store_string(string)
	if !res:
		push_error("Writing to file '%s' failed! Reason: %s" % [file,error_string(FileAccess.get_open_error())])
		return false
	return true

## [b]Exports a structured [Array] of structures into delimiter separated values[/b][br]
## [br]
## This function this function stringifies and combines structures into delimiter
## separated values.
## [br]
## If an error occurs, this function will terminate with an error and return with
## [code]false[/code].
static func export_string_with_headers(data: Array[Dictionary], delimiter: String=',', var2str: Callable=_stringify, ...args: Array) -> String:
	var out: Array[PackedStringArray]=[[]]
	for struct in data:
		var arr: PackedStringArray=[]
		for __ in out[0].size(): _discard(arr.push_back(""))
		for field: Variant in struct:
			var val: Variant=struct[field]
			var key_str: String=var2str.call(field,args)
			var val_str: String=var2str.call(val,args)
			var i:=out[0].find(key_str)
			if i>=0: arr[i]=val_str
			else:
				_discard(out[0].push_back(key_str))
				_discard(arr.push_back(val_str))
		out.push_back(arr)
	return DSVExporter.export_string(out, delimiter)

static func _stringify(val: Variant, args: Array) -> String:
	var colour_as_hex: bool=false if args.is_empty() || typeof(args[0])!=TYPE_BOOL else args[0] as bool
	var hex_include_alpha: bool=false if args.size()<2 || typeof(args[1])!=TYPE_BOOL else args[1] as bool
	match typeof(val):
		TYPE_NIL:			return ""
		TYPE_BOOL:			return "true" if val else "false"
		TYPE_INT:			return var_to_str(val)
		TYPE_FLOAT:			return var_to_str(val)
		TYPE_STRING:		return val as String
		TYPE_VECTOR2:		return var_to_str(val)
		TYPE_VECTOR2I:		return var_to_str(val)
		TYPE_RECT2:			return var_to_str(val)
		TYPE_RECT2I:		return var_to_str(val)
		TYPE_VECTOR3:		return var_to_str(val)
		TYPE_VECTOR3I:		return var_to_str(val)
		TYPE_TRANSFORM2D:	return var_to_str(val)
		TYPE_VECTOR4:		return var_to_str(val)
		TYPE_VECTOR4I:		return var_to_str(val)
		TYPE_PLANE:			return var_to_str(val)
		TYPE_QUATERNION:	return var_to_str(val)
		TYPE_AABB:			return var_to_str(val)
		TYPE_BASIS:			return var_to_str(val)
		TYPE_TRANSFORM3D:	return var_to_str(val)
		TYPE_PROJECTION:	return var_to_str(val)
		TYPE_COLOR:
			if colour_as_hex:		return '#'+(val as Color).to_html(hex_include_alpha)
			else:					return var_to_str(val)
		TYPE_STRING_NAME:	return var_to_str(val)
		TYPE_NODE_PATH:		return var_to_str(val)
		TYPE_DICTIONARY:	return var_to_str(val)
		TYPE_ARRAY:			return var_to_str(val)
		TYPE_PACKED_BYTE_ARRAY:		return var_to_str(val)
		TYPE_PACKED_INT32_ARRAY:	return var_to_str(val)
		TYPE_PACKED_INT64_ARRAY:	return var_to_str(val)
		TYPE_PACKED_FLOAT32_ARRAY:	return var_to_str(val)
		TYPE_PACKED_FLOAT64_ARRAY:	return var_to_str(val)
		TYPE_PACKED_STRING_ARRAY:	return var_to_str(val)
		TYPE_PACKED_VECTOR2_ARRAY:	return var_to_str(val)
		TYPE_PACKED_VECTOR3_ARRAY:	return var_to_str(val)
		TYPE_PACKED_COLOR_ARRAY:
			if colour_as_hex:
				return "PackedColorArray(%s)" % ','.join(Array(val as PackedColorArray)
				.map(func (col: Color) -> String: return _stringify(col,args)))
			else: return var_to_str(val)
		TYPE_PACKED_VECTOR4_ARRAY:	return var_to_str(val)
	return var_to_str(val)


static func _tests() -> void:
	_test_spec_11()
	_test_spec_12()
	_test_types()

static func _test_spec_11() -> void:
	var lhs:=export_string([ [10, true, 0.3, null, "aaa"], [11, false, 2.13, "", "bbb"] ])
	var rhs:="10,true,0.3,,aaa\r\n11,false,2.13,,bbb\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_spec_12() -> void:
	var lhs:=export_string([ [1,0,-1], [1.21,0.0,-2.34], [null, true, false] ])
	var rhs:="1,0,-1\r\n1.21,0.0,-2.34\r\n,true,false\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])

static func _test_types() -> void:
	_test_types_null()
	_test_types_bool()
	_test_types_int()
	_test_types_float()
	_test_types_color()
	_test_types_color_hex()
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
	_test_types_packedcolorarray_hex()
	_test_types_dictionary()
static func _test_types_null() -> void:
	var lhs:=export_string([ [null] ], ',')
	var rhs:="\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_bool() -> void:
	var lhs:=export_string([ [true, false] ], ',')
	var rhs:="true,false\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_int() -> void:
	var lhs:=export_string([ [0, 27],
		[9_223_372_036_854_775_807, -9_223_372_036_854_775_808],
		[-9_223_372_036_854_775_808, 9_223_372_036_854_775_807]
	], ',')
	var rhs:="0,27\r\n9223372036854775807,-9223372036854775808\r\n-9223372036854775808,9223372036854775807\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_float() -> void:
	var lhs:=export_string([
		[0.0, 0.5],
		[1.0, -1.0],
		[1.79769e308,-1.79769e308]
	], ',')
	var rhs:="0.0,0.5\r\n1.0,-1.0\r\n1.79769e+308,-1.79769e+308\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_color() -> void:
	var lhs:=export_string([ [Color.RED, Color.GREEN, Color.BLUE] ], ',').replace(' ','')
	var rhs:="\"Color(1,0,0,1)\",\"Color(0,1,0,1)\",\"Color(0,0,1,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_color_hex() -> void:
	var lhs:=export_string([ [Color.RED, Color.GREEN, Color.BLUE] ], ',', _stringify, true)
	var rhs:="#ff0000,#00ff00,#0000ff\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_string() -> void:
	var lhs:=export_string([ ["Hello", "World!"] ], ',')
	var rhs:="Hello,World!\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector2() -> void:
	var lhs:=export_string([
		[Vector2(0,1), Vector2i(1,0)],
		[Vector2(3.40282347e38,-3.40282347e38), Vector2i(2_147_483_647,-2_147_483_648)]
	], ',').replace(' ','')
	var rhs:="\"Vector2(0,1)\",\"Vector2i(1,0)\"\r\n\"Vector2(3.4028235e+38,-3.4028235e+38)\",\"Vector2i(2147483647,-2147483648)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector3() -> void:
	var lhs:=export_string([ [Vector3(1,0,-1), Vector3i(-1,0,1)] ], ',').replace(' ','')
	var rhs:="\"Vector3(1,0,-1)\",\"Vector3i(-1,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_vector4() -> void:
	var lhs:=export_string([ [Vector4(1,0,-1,0), Vector4i(-1,0,1,0)] ], ',').replace(' ','')
	var rhs:="\"Vector4(1,0,-1,0)\",\"Vector4i(-1,0,1,0)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_rect2() -> void:
	var lhs:=export_string([ [Rect2(0,0,10,20), Rect2i(10,20,30,40)] ], ',').replace(' ','')
	var rhs:="\"Rect2(0,0,10,20)\",\"Rect2i(10,20,30,40)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_aabb() -> void:
	var lhs:=export_string([ [AABB(Vector3(1,2,3),Vector3(4,5,6))] ], ',').replace(' ','')
	var rhs:="\"AABB(1,2,3,4,5,6)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_transform2d() -> void:
	var lhs:=export_string([ [Transform2D(Vector2(1,0),Vector2(0,1),Vector2(0,0))] ], ',').replace(' ','')
	var rhs:="\"Transform2D(1,0,0,1,0,0)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_basis() -> void:
	var lhs:=export_string([ [Basis(Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1))] ], ',').replace(' ','')
	var rhs:="\"Basis(1,0,0,0,1,0,0,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_transform3d() -> void:
	var lhs:=export_string([ [Transform3D(Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1),Vector3(0,0,0))] ], ',').replace(' ','')
	var rhs:="\"Transform3D(1,0,0,0,1,0,0,0,1,0,0,0)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_projection() -> void:
	var lhs:=export_string([ [Projection(Vector4(1,0,0,0),Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(0,0,0,1))] ], ',').replace(' ','')
	var rhs:="\"Projection(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_quaternion() -> void:
	var lhs:=export_string([ [Quaternion(1,2,3,4)] ], ',').replace(' ','')
	var rhs:="\"Quaternion(1,2,3,4)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_stringname() -> void:
	var lhs:=export_string([ [&"StringName"] ], ',')
	var rhs:="\"&\"\"StringName\"\"\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_nodepath() -> void:
	var lhs:=export_string([ [^"/root"] ], ',')
	var rhs:="\"NodePath(\"\"/root\"\")\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_array() -> void:
	var lhs:=export_string([ [[1,2.0,"Hello World"], [1,2,3]] ], ',')
	var rhs:="\"[1, 2.0, \"\"Hello World\"\"]\",\"[1, 2, 3]\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedbytearray() -> void:
	var lhs:=export_string([ [PackedByteArray([-1,0,1])] ], ',').replace(' ','')
	var rhs:="\"PackedByteArray(255,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedint32array() -> void:
	var lhs:=export_string([ [PackedInt32Array([-1,0,1])] ], ',').replace(' ','')
	var rhs:="\"PackedInt32Array(-1,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedint64_array() -> void:
	var lhs:=export_string([ [PackedInt64Array([-1,0,1])] ], ',').replace(' ','')
	var rhs:="\"PackedInt64Array(-1,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedfloat32array() -> void:
	var lhs:=export_string([ [PackedFloat32Array([-1,0,1])] ], ',').replace(' ','')
	var rhs:="\"PackedFloat32Array(-1,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedfloat64array() -> void:
	var lhs:=export_string([ [PackedFloat64Array([-1,0,1])] ], ',').replace(' ','')
	var rhs:="\"PackedFloat64Array(-1,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector2array() -> void:
	var lhs:=export_string([ [PackedVector2Array([Vector2(1,0),Vector2(0,1)])] ], ',').replace(' ','')
	var rhs:="\"PackedVector2Array(1,0,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector3array() -> void:
	var lhs:=export_string([ [PackedVector3Array([Vector3(1,0,0),Vector3(0,1,0),Vector3(0,0,1)])] ], ',').replace(' ','')
	var rhs:="\"PackedVector3Array(1,0,0,0,1,0,0,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedvector4array() -> void:
	var lhs:=export_string([ [
			PackedVector4Array([
				Vector4(1,0,0,0),Vector4(0,1,0,0),
				Vector4(0,0,1,0),Vector4(0,0,0,1)
			])
		]
	], ',').replace(' ','')
	var rhs:="\"PackedVector4Array(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedstringarray() -> void:
	var lhs:=export_string([ [PackedStringArray(["Hello","World"])] ], ',').replace(' ','')
	var rhs:="\"PackedStringArray(\"\"Hello\"\",\"\"World\"\")\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedcolorarray() -> void:
	var lhs:=export_string([ [PackedColorArray([Color.RED,Color.GREEN,Color.BLUE])] ], ',').replace(' ','')
	var rhs:="\"PackedColorArray(1,0,0,1,0,1,0,1,0,0,1,1)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_packedcolorarray_hex() -> void:
	var lhs:=export_string([ [PackedColorArray([Color.WHITE,Color.BLACK])] ], ',', _stringify, true).replace(' ','')
	var rhs:="\"PackedColorArray(#ffffff,#000000)\"\r\n"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
static func _test_types_dictionary() -> void:
	var lhs:=export_string([ [{1:2,"Hello":"World"}, {1.0:1,2.0:2}] ], ',').replace(' ','').replace('\n','').replace('\t','')
	var rhs:="\"{1:2,\"\"Hello\"\":\"\"World\"\"}\",\"{1.0:1,2.0:2}\"\r"
	assert(lhs==rhs,"'%s' does not match '%s'!" % [lhs, rhs])
