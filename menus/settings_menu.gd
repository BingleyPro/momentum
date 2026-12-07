extends Control

signal closed(hide_focus: bool)

@onready var body: VBoxContainer = $Center/Panel/Body
@onready var tabs: TabContainer = $Center/Panel/Body/Tabs
@onready var back: Button = $Center/Panel/Body/Footer/Back
@onready var preset: OptionButton = %GraphicsPreset/OptionButton
@onready var fps: OptionButton = %FrameLimit/OptionButton

func _ready() -> void:
	preset.item_selected.connect(Settings.set_preset)
	
	var saved_limit = Settings.get_option("graphics", "frame_limit", 0)
	fps.select(maxi(0, Settings.FRAME_LIMITS.find(saved_limit)))
	fps.item_selected.connect(func(index: int) -> void:
		Settings.set_option("graphics", "frame_limit", Settings.FRAME_LIMITS[index])
		Settings.apply_display())
		
	bind_toggle(%Fullscreen/CheckButton, "graphics", "fullscreen", false, Settings.apply_display)
	bind_toggle(%VSync/CheckButton, "graphics", "vsync", true, Settings.apply_display)
	bind_slider(%FieldOfView/HSlider, "graphics", "base_fov", 75.0)
	bind_slider(%MasterVolume/HSlider, "audio", "master", 100.0, Settings.apply_audio)
	bind_slider(%EffectsVolume/HSlider, "audio", "effects", 100.0, Settings.apply_audio)
	bind_slider(%AmbienceVolume/HSlider, "audio", "ambience", 100.0, Settings.apply_audio)
	bind_slider(%MouseSensitivity/HSlider, "controls", "sensitivity", 50.0)
	bind_toggle(%InvertY/CheckButton, "controls", "invert_y", false)
	bind_toggle(%SpeedFOV/CheckButton, "controls", "speed_fov", false)
	bind_toggle(%CameraShake/CheckButton, "controls", "camera_shake", false)
	bind_toggle(%SlideCamera/CheckButton, "controls", "slide_camera", false)
	bind_toggle(%ShowGhost/CheckButton, "hud", "show_ghost", true)
	bind_toggle(%ShowSplitTimes/CheckButton, "hud", "show_split_times", true)
	bind_toggle(%ShowSpeed/CheckButton, "hud", "show_speed", true)
	
	back.pressed.connect(func() -> void:
		close(not back.has_focus(true)))
	hide()
	
func open(hide_focus: bool) -> void:
	preset.select(Settings.preset)
	tabs.current_tab = 0
	show()
	back.grab_focus()
	tabs.get_tab_bar().grab_focus(hide_focus)
	
func close(hide_focus: bool) -> void:
	Settings.save_options()
	hide()
	closed.emit(hide_focus)
	
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		close(false)

func bind_toggle(button: CheckButton, section: String, key: String, fallback: bool, apply = Callable()) -> void:
	var enabled = Settings.get_option(section, key, fallback)
	button.set_pressed_no_signal(enabled)
	button.toggled.connect(func(value: bool) -> void:
		Settings.set_option(section, key, value)
		if apply.is_valid():
			apply.call())

func bind_slider(slider: HSlider, section: String, key: String, fallback: float, apply = Callable()) -> void:
	slider.set_value_no_signal(Settings.get_option(section, key, fallback))
	slider.value_changed.connect(func(value: float) -> void:
		Settings.set_option(section, key, value)
		if apply.is_valid():
			apply.call())
