extends MeshInstance3D
@export_group("Shader settings")
@export var background_color: Color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mesh.material.set_shader_parameter("background_color", background_color)
