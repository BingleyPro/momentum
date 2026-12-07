extends Control

@onready var level_1 = %Level1
@onready var level_2 = %Level2
@onready var level_3 = %Level3
@onready var level_4 = %Level4
@onready var level_5 = %Level5
@onready var settings_button = %Settings

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var file = ConfigFile.new()
	file.load("user://best_times.cfg")
	label_button(level_1, "Level 1", "res://levels/level01.tscn", file)
	label_button(level_2, "Level 2", "res://levels/level02.tscn", file)
	label_button(level_3, "Level 3", "res://levels/level03.tscn", file)
	label_button(level_4, "Level 4", "res://levels/level04.tscn", file)
	label_button(level_5, "Level 5", "res://levels/level05.tscn", file)
	
func label_button(button: Button, title, path, file):
	var best = file.get_value("times", path, INF)
	if best == INF:
		button.text = title
	else:
		var minutes = int(best) / 60
		button.text = "%s   %d:%05.2f" % [title, minutes, fmod(best, 60.0)]

func _on_level_1_pressed():
	get_tree().change_scene_to_file("res://levels/level01.tscn")

func _on_level_2_pressed():
	get_tree().change_scene_to_file("res://levels/level02.tscn")

func _on_level_3_pressed():
	get_tree().change_scene_to_file("res://levels/level03.tscn")
	
func _on_level_4_pressed():
	get_tree().change_scene_to_file("res://levels/level04.tscn")
	
func _on_level_5_pressed():
	get_tree().change_scene_to_file("res://levels/level05.tscn")

func _on_reset_pressed():
	DirAccess.remove_absolute("user://best_times.cfg")
	
	for file_name in DirAccess.get_files_at("user://"):
		if file_name.begins_with("ghost_") and file_name.ends_with("cfg"):
			DirAccess.remove_absolute("user://" + file_name)
	
	_ready()

func _on_settings_pressed():
	var hide_focus = not $VBoxContainer/Settings.has_focus(true)
	
	$VBoxContainer.hide()
	%SettingsMenu.open(hide_focus)

func _on_settings_closed(hide_focus: bool):
	$VBoxContainer.show()
	$VBoxContainer/Settings.grab_focus(hide_focus)
