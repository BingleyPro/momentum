extends PanelContainer

signal resume_requested

@onready var settings_menu = %SettingsMenu

func _ready() -> void:
	$VBoxContainer/Settings.pressed.connect(_on_settings_pressed)
	settings_menu.closed.connect(_on_settings_closed)
	
func _on_settings_pressed() -> void:
	var hide_focus = not $VBoxContainer/Settings.has_focus(true)
	
	hide()
	settings_menu.open(hide_focus)
	
func _on_settings_closed(hide_focus: bool) -> void:
	show()
	$VBoxContainer/Settings.grab_focus(hide_focus)

func _unhandled_input(event) -> void:
	if visible and event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()
