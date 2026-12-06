@tool
extends Node3D

signal state_update(state: bool)

## Whether the door is open by default.
@export var is_open: bool = false

@export_group("Colour")
@export var door_colour = Color("#00D3D3"):
	set(value):
		door_colour = value
		if is_node_ready():
			update_colour()
			
@onready var mesh = $AnimatableBody3D/MeshInstance3D
@onready var animation_player = $AnimationPlayer

func _ready() -> void:
	var material = mesh.get_surface_override_material(0)
	mesh.set_surface_override_material(0, material.duplicate())
	update_colour()
	
func update_colour() -> void:
	var material = mesh.get_surface_override_material(0)
	material.albedo_color = door_colour

func set_open(value: bool) -> void:
	if is_open == value:
		return
		
	is_open = value
		
	if is_open:
		animation_player.play("open")
	else:
		animation_player.play_backwards("open")
		
	state_update.emit(is_open)

func set_active(active) -> void:
	set_open(active)
