extends Control

signal closed

func _ready() -> void:
	%GraphicsPreset.select(Settings.preset)
	%GraphicsPreset.item_selected.connect(Settings.set_preset)
	%Back.pressed.connect(close)
	hide()
	
func open() -> void:
	%GraphicsPreset.select(Settings.preset)
	show()
	%Back.grab_focus()
	
func close() -> void:
	hide()
	closed.emit()
	
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		close()
