extends MeshInstance3D

@export var SAMPLE_INTERVAL = 0.05

var save_path: String
var times = PackedFloat64Array()
var positions = PackedVector3Array()
var yaws = PackedFloat32Array()
var splits = {}

var replay_times = PackedFloat64Array()
var replay_positions = PackedVector3Array()
var replay_yaws = PackedFloat32Array()
var replay_splits = {}

var replay_duration = INF
var replay_index = 0

var ghost_material: StandardMaterial3D
var base_colour: Color

func _ready() -> void:
	top_level = true
	hide()
	
	ghost_material = material_override.duplicate() as StandardMaterial3D
	material_override = ghost_material
	base_colour = ghost_material.albedo_color

func begin(level_path: String, start_position: Vector3, yaw: float) -> void:
	save_path = "user://ghost_" + level_path.sha256_text() + "cfg"
	times.append(0.0)
	positions.append(start_position)
	yaws.append(yaw)
	
	var file = ConfigFile.new()
	if file.load(save_path) != OK:
		return
		
	var saved_times = file.get_value("run", "times", null)
	var saved_positions = file.get_value("run", "positions", null)
	
	if saved_times.size() >= 2 and saved_times.size() == saved_positions.size():
		replay_times = saved_times
		replay_positions = saved_positions
		replay_duration = replay_times[-1]
		replay_yaws = file.get_value("run", "yaws", PackedFloat32Array())
		replay_splits = file.get_value("run", "splits", {})
		
func tick(time: float, player_position: Vector3, yaw: float) -> void:
	if not Settings.get_option("hud", "show_ghost", true):
		visible = false
		return
	
	if times.is_empty():
		return
		
	if time >= times[-1] + SAMPLE_INTERVAL:
		times.append(time)
		positions.append(player_position)
		yaws.append(yaw)
		
	if time >= replay_duration or replay_times.is_empty():
		hide()
		return
		
	while replay_index + 1 < replay_times.size() - 1 and replay_times[replay_index + 1] <= time:
		replay_index += 1
		
	var next = replay_index + 1
	var weight = inverse_lerp(replay_times[replay_index], replay_times[next], time)
	global_position = replay_positions[replay_index].lerp(replay_positions[next], weight)
	
	if replay_yaws.size() == replay_times.size():
		global_rotation.y = lerp_angle(replay_yaws[replay_index], replay_yaws[next], weight)
	
	var distance = global_position.distance_to(player_position)
	var proximity_fade = smoothstep(1.0, 2.5, distance)
	var finish_fade = smoothstep(0.0, 0.35, replay_duration - time)
	var opacity = proximity_fade * finish_fade
	
	var colour = base_colour
	colour.a *= opacity
	ghost_material.albedo_color = colour
	visible = opacity > 0.01
	
func finish(time: float, player_position: Vector3, yaw: float) -> void:
	hide()
	if times.is_empty() or time <= 0.0 or time >= replay_duration:
		return
		
	if time > times[-1]:
		times.append(time)
		positions.append(player_position)
		yaws.append(yaw)
		
	var file = ConfigFile.new()
	file.set_value("run", "times", times)
	file.set_value("run", "positions", positions)
	file.set_value("run", "yaws", yaws)
	file.set_value("run", "splits", splits)
	if file.save(save_path) != OK:
		push_warning("Could not save the run as a ghost.")
		
func record_split(id: String, time: float):
	if splits.has(id):
		return null
		
	splits[id] = time
	return replay_splits.get(id, null)
