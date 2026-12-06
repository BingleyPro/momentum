@tool
extends EditorScript

const WALL_MATERIAL = "res://assets/materials/wall_concrete.tres"
const WALL_SCENES = [
	"res://building/wall_1m.tscn",
	"res://building/wall_2m.tscn",
	"res://building/wall_4m.tscn",
	"res://building/wall_8m.tscn"
]

func _run() -> void:
	var level = get_scene()
	if level == null or level.scene_file_path != "res://levels/level04.tscn":
		return
	
	var wall_concrete = load(WALL_MATERIAL) as Material
	if wall_concrete == null:
		return

	for node in level.find_children("*", "Node3D"):
		if node.scene_file_path not in WALL_SCENES:
			continue
			
		var mesh = node.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh == null:
			continue
			
		level.set_editable_instance(node, true)
		mesh.material_override = wall_concrete
