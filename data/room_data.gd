class_name RoomData
extends Resource

enum State { LOCKED, UNLOCKED, COMPLETED }

## Unique and stable: this is the key stored in the save file.
@export var id: String = ""
@export var title: String = ""
@export var date_text: String = ""
## Path instead of PackedScene to avoid a cyclic reference (room scene -> RoomData -> room scene).
@export_file("*.tscn") var scene_path: String = ""
## Story chapters play in order when the game starts (prologue, trip); the
## other rooms are cottages in the park.
@export var is_story: bool = false
