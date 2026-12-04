class_name SaveSlotScreen
extends SelectedScreen
@export var grid_of_save_slots: GridContainer
var save_slots: Array[Node]
var max_slots_shown: int
const SAVES_PATH := "user://dialogic/saves"
var save_dict : Dictionary[Button, String]

enum State {SAVING, LOADING}
@export var currentState: State
func _ready() -> void:
	super._ready()
	save_slots = grid_of_save_slots.get_children()
	max_slots_shown = grid_of_save_slots.get_child_count()
	_update_save_slots()
	connect_buttons()


func _get_save_slots() -> PackedStringArray:
	var dir = DirAccess.open(SAVES_PATH + "/saves")
	if(dir == null):
		DirAccess.open(SAVES_PATH).make_dir("saves");
		dir = DirAccess.open(SAVES_PATH + "/saves")
	#directory will be of directories
	return dir.get_directories()
	
func _update_save_slots() -> void:
	var save_folder := _get_save_slots()
	var folders_by_slot := {}
	var regex := RegEx.create_from_string("(\\d+)$")  # trailing digits
	for folder_name in save_folder:
		var result := regex.search(folder_name)
		if result == null:
			continue
		folders_by_slot[result.get_string(1).to_int()] = folder_name

	for i in range(0, max_slots_shown):
		var slot_number := i + 1

		if not folders_by_slot.has(slot_number):
			save_dict.get_or_add(save_slots[i], "")
			continue

		var save: String = folders_by_slot[slot_number]
		var path := SAVES_PATH.path_join("saves/" + save)
		
		save_dict.get_or_add(save_slots[i], path)

		var thumbnail = Image.load_from_file(path.path_join("thumbnail.png"))
		var slot := save_slots[i] as Button
		slot.icon = ImageTexture.create_from_image(thumbnail)
		slot.text = save


func _toggle(toggle: bool, caller: SelectableButton) -> void:
	super._toggle(toggle, caller)
	if toggle:
		match caller.title:
			"Save":
				currentState = State.SAVING
			"Load":
				currentState = State.LOADING
			_:
				print("no")


func connect_buttons() -> void:
	for button : SelectableButton in save_slots:
		button.toggled_button.connect(on_click)

@warning_ignore("unused_parameter")
func on_click(toggled: bool, button: Button)-> void:
	print("save_slot_clicked")
	match currentState:
		State.SAVING:
			Dialogic.Save.save("saves".path_join(\
			button.name.capitalize()), false, \
			Dialogic.Save.ThumbnailMode.STORE_ONLY);
			_update_save_slots()
		State.LOADING:
			var slot_name : String = save_dict.get(button)
			if(slot_name.is_empty()):
				print("this slot is empty")
				return
			slot_name = slot_name.split(SAVES_PATH)[1]
			var state = Dialogic.Save.load_file(slot_name, "state.txt", null)
			if state != null:
				Dialogic.load_full_state(state)
				Dialogic.Save.loaded.emit({"slot_name": slot_name})
				print('[Dialogic] Loaded from "'+slot_name+'".')
				exit_scene.emit()

		_:
			print("no state selected")
