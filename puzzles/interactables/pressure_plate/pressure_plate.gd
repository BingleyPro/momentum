extends Node3D

signal state_update(state: bool)

@export var idle_color: Color = Color("#ed0000")
@export var active_color: Color = Color("#109f00")

@export_range(0.0, 1.0, 0.01) var color_blend = 0.0:
	set(value):
		color_blend = value
		if is_instance_valid(surface_material):
			surface_material.albedo_color = idle_color.lerp(active_color, value)

var is_on: bool = false
var occupants: Array[Node3D] = []

@onready var detector: Area3D = $Detector
@onready var animation_player = $AnimationPlayer

@onready var surface_material = $Mesh.get_surface_override_material(0)

func _ready() -> void:
	detector.body_entered.connect(_on_body_entered)
	detector.body_exited.connect(_on_body_exited)
	
	surface_material.albedo_color = idle_color.lerp(active_color, color_blend)

func _on_body_entered(body) -> void:
	if not body.is_in_group("plate_activators"):
		return
	
	if not occupants.has(body):
			occupants.append(body)
			
	update_state()
	
func _on_body_exited(body) -> void:
	occupants.erase(body)
	update_state()
	
func update_state() -> void:
	var new_state = not occupants.is_empty()
	
	if new_state != is_on:
		is_on = new_state
		
		if is_on:
			animation_player.play("press")
		else:
			animation_player.play_backwards("press")
		
		state_update.emit(is_on)
