extends Node

const SAVE_PATH := "user://save.json"

var completed_rooms: Array[String] = []
var last_door_id: String = ""
## Setting, not progress: survives reset().
var music_volume: float = 0.3


func _ready() -> void:
	if OS.has_feature("web") and not OS.is_userfs_persistent():
		push_warning("SaveManager: browser storage (IndexedDB) unavailable, progress will not persist.")
	load_game()


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: cannot write %s (%s)" % [SAVE_PATH, error_string(FileAccess.get_open_error())])
		return
	file.store_string(JSON.stringify({
		"completed_rooms": completed_rooms,
		"last_door_id": last_door_id,
		"music_volume": music_volume,
	}))
	# On Web, closing the file is what schedules the sync to IndexedDB.
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary:
		push_warning("SaveManager: invalid save file, starting fresh.")
		return
	var data: Dictionary = parsed
	completed_rooms.clear()
	for room_id: Variant in data.get("completed_rooms", []):
		completed_rooms.append(str(room_id))
	last_door_id = str(data.get("last_door_id", ""))
	music_volume = float(data.get("music_volume", music_volume))


func is_room_completed(room_id: String) -> bool:
	return completed_rooms.has(room_id)


func mark_room_completed(room_id: String) -> void:
	if is_room_completed(room_id):
		return
	completed_rooms.append(room_id)
	save_game()


func reset() -> void:
	completed_rooms.clear()
	last_door_id = ""
	save_game()


func set_last_door(door_id: String) -> void:
	last_door_id = door_id
	save_game()
