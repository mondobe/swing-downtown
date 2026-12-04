
class_name SelectableButton
extends Button
@export var scene: SelectedScreen
@export var title: String = "Default"
signal toggled_button(toggled_on: bool, button: Button)
# Called when the node enters the scene tree for the first time.


func _toggled(toggled_on: bool) -> void:
	toggled_button.emit(toggled_on, self)

func toggle_scene(toggle: bool) -> void:
	if(scene != null):
		scene._toggle(toggle,self)

func _pressed() -> void:
	if(scene == null):
		toggled_button.emit(true, self)


func _apply_export_overrides() -> void:
	pass
