class_name SelectedScreen
extends Control


signal exit_scene()
@export var color: Color
@export var title: String = "Default Title"
@export var main_panel_container: PanelContainer
@export var background: ColorRect
@export var _title: RichTextLabel
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	background.color = color
	_title.text = title


func _toggle(toggle: bool, caller: SelectableButton) -> void:
	visible = toggle
	_title.text = caller.title
