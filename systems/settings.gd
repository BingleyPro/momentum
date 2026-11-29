extends Node

const FILE_PATH = "user://settings.cfg"

const FRAME_LIMITS = [0, 30, 60, 120, 240]

var preset = 1
var options = ConfigFile.new()

func _ready() -> void:
	options.load(FILE_PATH)
	preset = clampi(int(options.get_value("graphics", "preset", 1)), 0, 2)
	apply()
	apply_audio()
	apply_display()
	
func get_option(section: String, key: String, fallback: Variant) -> Variant:
	return options.get_value(section, key, fallback)
	
func set_option(section: String, key: String, value: Variant) -> void:
	options.set_value(section, key, value)
	
func save_options() -> void:
	var error = options.save(FILE_PATH)
	if error != OK:
		push_warning("Could not save settings: %s" % error_string(error))
		
func set_preset(index: int) -> void:
	preset = clampi(index, 0, 2)
	set_option("graphics", "preset", preset)
	apply()
		
func apply() -> void:
	var viewport = get_tree().root
	
	viewport.scaling_3d_scale = [0.67, 0.85, 1.0][preset]
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	
	match preset:
		1:
			viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		2:
			viewport.msaa_3d = Viewport.MSAA_2X
			
func apply_display() -> void:
	var window = get_tree().root
	var fullscreen = get_option("graphics", "fullscreen", false)
	var vsync = get_option("graphics", "vsync", true)
	
	window.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	)
	Engine.max_fps = int(get_option("graphics", "frame_limit", 0))
	
func apply_audio() -> void:
	var buses = {
		"Master": "master",
		"Effects": "effects",
		"Ambience": "ambience"
	}
	
	for bus in buses:
		var index = AudioServer.get_bus_index(bus)
		var percent = float(get_option("audio", buses[bus], 100.0))
		
		AudioServer.set_bus_mute(index, percent <= 0.0)
		
		if percent > 0.0:
			AudioServer.set_bus_volume_db(index, linear_to_db(percent / 100.0))
