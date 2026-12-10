extends Node

signal memory_completed(memory: MemoryItemData)
signal room_completed(room: RoomData)

const MENU_SCENE := "res://ui/main_menu.tscn"
const LOBBY_SCENE := "res://lobby/lobby.tscn"
## Edit this resource in the Inspector to add or reorder rooms.
const ROOM_CATALOG: RoomCatalog = preload("res://data/room_catalog.tres")
const FADE_DURATION := 0.6
const FADE_COLOR := Color(0.06, 0.04, 0.14)
## Background music: drop the file at one of these paths (not included).
const MUSIC_PATHS: Array[String] = ["res://assets/audio/music.ogg", "res://assets/audio/music.mp3"]

var current_room: RoomData
var is_ui_open: bool = false
var is_transitioning: bool = false

var _fade_rect: ColorRect
var _music: AudioStreamPlayer


func _ready() -> void:
	_build_fade_overlay()
	_start_music()


func _unhandled_input(event: InputEvent) -> void:
	# Esc in any game scene goes back to the main menu.
	var scene := get_tree().current_scene
	if event.is_action_pressed("ui_cancel") and scene and scene.scene_file_path != MENU_SCENE and not is_player_locked():
		get_viewport().set_input_as_handled()
		go_to_menu()


## Plays the story chapters not seen yet (prologue, trip), then the park.
func start_game() -> void:
	if is_transitioning:
		return
	var chapter := _next_story_chapter()
	if chapter:
		enter_room(chapter)
	else:
		_transition_to(LOBBY_SCENE)


func finish_story_chapter() -> void:
	complete_current_room()
	var chapter := _next_story_chapter()
	if chapter:
		enter_room(chapter)
	else:
		return_to_lobby()


func set_music_volume(volume: float) -> void:
	SaveManager.music_volume = clampf(volume, 0.0, 1.0)
	SaveManager.save_game()
	_music.volume_db = linear_to_db(SaveManager.music_volume) if SaveManager.music_volume > 0.0 else -80.0


func go_to_menu() -> void:
	if is_transitioning:
		return
	current_room = null
	_transition_to(MENU_SCENE)


func get_room_state(room: RoomData) -> RoomData.State:
	if SaveManager.is_room_completed(room.id):
		return RoomData.State.COMPLETED
	var index := _index_of(room)
	if index == -1:
		push_warning("GameManager: room '%s' is not in the RoomCatalog." % room.id)
		return RoomData.State.LOCKED
	if index == 0 or SaveManager.is_room_completed(ROOM_CATALOG.rooms[index - 1].id):
		return RoomData.State.UNLOCKED
	return RoomData.State.LOCKED


func is_player_locked() -> bool:
	return is_ui_open or is_transitioning


func set_ui_open(open: bool) -> void:
	is_ui_open = open


func enter_room(room: RoomData) -> void:
	if is_transitioning or get_room_state(room) == RoomData.State.LOCKED:
		return
	current_room = room
	SaveManager.set_last_door(room.id)
	_transition_to(room.scene_path)


func return_to_lobby() -> void:
	if is_transitioning:
		return
	current_room = null
	_transition_to(LOBBY_SCENE)


func complete_memory(memory: MemoryItemData) -> void:
	memory_completed.emit(memory)


func complete_current_room() -> void:
	if current_room == null:
		return
	SaveManager.mark_room_completed(current_room.id)
	room_completed.emit(current_room)


func _next_story_chapter() -> RoomData:
	for room in ROOM_CATALOG.rooms:
		if room.is_story and not SaveManager.is_room_completed(room.id):
			return room
	return null


func _start_music() -> void:
	_music = AudioStreamPlayer.new()
	add_child(_music)
	for path in MUSIC_PATHS:
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path)
			if "loop" in stream:
				stream.set("loop", true)
			_music.stream = stream
			break
	_music.volume_db = linear_to_db(SaveManager.music_volume) if SaveManager.music_volume > 0.0 else -80.0
	if _music.stream:
		_music.play()


func _index_of(room: RoomData) -> int:
	for i in ROOM_CATALOG.rooms.size():
		if ROOM_CATALOG.rooms[i].id == room.id:
			return i
	return -1


func _transition_to(scene_path: String) -> void:
	is_transitioning = true
	await _fade_to(1.0)
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("GameManager: cannot load %s (%s)" % [scene_path, error_string(error)])
	await get_tree().process_frame
	await _fade_to(0.0)
	is_transitioning = false


func _fade_to(alpha: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade_rect, "color:a", alpha, FADE_DURATION)
	await tween.finished


func _build_fade_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(FADE_COLOR, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade_rect)
	add_child(layer)
