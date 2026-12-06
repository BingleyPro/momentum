extends MeshInstance3D

@export var SAMPLE_INTERVAL = 0.05

var save_path: String
var times = PackedFloat64Array()
var positions = PackedVector3Array()
var replay_times = PackedFloat64Array()
var replay_positions = PackedVector3Array()
var replay_duration = INF
var replay_index = 0

func _ready() -> void:
	top_level = true
	hide()

func begin(level_path: String, start_position: Vector3) -> void:
	save_path = "user://ghost_" + level_path.sha256_text() + "cfg"
	times.append(0.0)
	positions.append(start_position)
	
	var file = ConfigFile.new()
	if file.load(save_path) != OK:
		return
		
	var saved_times = file.get_value("run", "times", null)
	var saved_positions = file.get_value("run", "positions", null)
	
	if saved_times.size() >= 2 and saved_times.size() == saved_positions.size():
		replay_times = saved_times
		replay_positions = saved_positions
		replay_duration = replay_times[-1]
		print("Ghost loaded: ", replay_times.size(), " samples, ", replay_duration, " s")
		
func tick(time: float, player_position: Vector3) -> void:
	if times.is_empty():
		return
		
	if time >= times[-1] + SAMPLE_INTERVAL:
		times.append(time)
		positions.append(player_position)
		
	if time >= replay_duration or replay_times.is_empty():
		hide()
		return
		
	while replay_index + 1 < replay_times.size() - 1 and replay_times[replay_index + 1] <= time:
		replay_index += 1
		
	var next = replay_index + 1
	var weight = inverse_lerp(replay_times[replay_index], replay_times[next], time)
	global_position = replay_positions[replay_index].lerp(replay_positions[next], weight)
	
	visible = global_position.distance_squared_to(player_position) > 2.25
	
func finish(time: float, player_position: Vector3) -> void:
	hide()
	if times.is_empty() or time <= 0.0 or time >= replay_duration:
		return
		
	if time > times[-1]:
		times.append(time)
		positions.append(player_position)
		
	var file = ConfigFile.new()
	file.set_value("run", "times", times)
	file.set_value("run", "positions", positions)
	if file.save(save_path) != OK:
		push_warning("Could not save the run as a ghost.")
