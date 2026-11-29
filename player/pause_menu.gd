extends PanelContainer

signal resume_requested

func _ready() -> void:
	var picker: OptionButton = $VBoxContainer/GraphicsPreset
	
	picker.add_item("Graphics: Performance")
	picker.add_item("Graphics: Balanced")
	picker.add_item("Graphics: Quality")
	picker.select(Settings.preset)
	picker.item_selected.connect(Settings.set_preset)

func _unhandled_input(event) -> void:
	if event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()
