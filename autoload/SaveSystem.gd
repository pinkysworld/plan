extends Node
class_name SaveSystem

const SAVE_DIR := "user://saves"
const CONFIG_PATH := "user://config.json"
const AUTOSAVE_SLOTS := 3

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func save_game(slot_name: String) -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var save_data := GameState.to_save_dict()
	save_data["checksum"] = _checksum(save_data)
	var file := FileAccess.open("%s/%s.json" % [SAVE_DIR, slot_name], FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "  "))

func load_game(slot_name: String) -> bool:
	var path := "%s/%s.json" % [SAVE_DIR, slot_name]
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return false
	var data := JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var checksum := data.get("checksum", "")
	data.erase("checksum")
	if checksum != _checksum(data):
		return false
	GameState.load_from_save(data)
	return true

func autosave() -> void:
	var slot := "autosave_%d" % (GameState.current_day % AUTOSAVE_SLOTS)
	save_game(slot)

func quicksave() -> void:
	save_game("quicksave")

func load_config() -> Dictionary:
	if not FileAccess.file_exists(CONFIG_PATH):
		return {}
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file:
		var data := JSON.parse_string(file.get_as_text())
		if typeof(data) == TYPE_DICTIONARY:
			return data
	return {}

func save_config(config: Dictionary) -> void:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(config, "  "))

func _checksum(data: Dictionary) -> String:
	var text := JSON.stringify(data)
	return text.sha256_text()
