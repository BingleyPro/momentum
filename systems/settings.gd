extends Node

const FILE_PATH = "user://settings.cfg"

var preset = 1

func _ready() -> void:
	var config = ConfigFile.new()
	config.load(FILE_PATH)
	preset = clampi(int(config.get_value("graphics", "preset", 1)), 0, 2)
	apply()
	
func set_preset(index: int) -> void:
	preset = clampi(index, 0, 2)
	apply()
	
	var config = ConfigFile.new()
	config.load(FILE_PATH)
	config.set_value("graphics", "preset", preset)
	
	var error = config.save(FILE_PATH)
	if error != OK:
		push_warning("Could not save graphics settings: %s" % error_string(error))
		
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
