extends Area3D

@export var split_id: String = ""

@onready var preview = $PreviewMesh

func _ready() -> void:
	preview.hide()
	
	if split_id.strip_edges().is_empty():
		return
		
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("reach_split"):
		body.reach_split(split_id)
