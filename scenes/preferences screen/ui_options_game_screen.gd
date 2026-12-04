@tool
class_name UI_OptionsPanel
extends DialogicLayoutLayer

signal open_requested()
signal close_requested()
signal switch_panel()
var currentSelectedButton: Button = null:
	set(newButton):
		currentSelectedButton = newButton
		switch_panel.emit()
var button_group: ButtonGroup

@export_group("Buttons")

@export_group("Options")
@export var options_color: Color = Color.RED
@export_group("Save Slots")
@export var save_slots_background_color: Color = Color.BLUE
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.visible = false
	button_group = ButtonGroup.new()
	for child : SelectableButton in %SelectableOptions.get_children():
		child.toggled_button.connect(_on_button_toggled)
		child.button_group = button_group
	%Save_Slots_Container.exit_scene.connect(stop_interaction)
# Called every frame. 'delta' is the elapsed time since the previous frame.

func _on_button_toggled(toggled_on: bool, button: Button) -> void:
	if(currentSelectedButton != null and currentSelectedButton != button):
		button.toggle_scene(toggled_on)
	elif(currentSelectedButton == button and toggled_on == false):
		button.toggle_scene(toggled_on)
	if(currentSelectedButton == null):
		currentSelectedButton = button
		currentSelectedButton.toggle_scene(toggled_on)
	else:
		if(currentSelectedButton == button):
			return
		currentSelectedButton = button


func stop_interaction() -> void:
	self.visible = false
	currentSelectedButton = null

func start_interaction() -> void:
	self.visible = true
func _on_return_pressed() -> void:
	close_requested.emit()
	self.visible = false

func open_with_button_pressed(button_name: String):
	for button in button_group.get_buttons():
		if button.name == button_name:
			_on_button_toggled(true, button)
			button.button_pressed = true
			start_interaction()
			return
	push_error("no such button exists")
