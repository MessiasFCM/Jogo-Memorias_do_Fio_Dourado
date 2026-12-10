class_name StoryStep
extends Marker2D
## One moment of a chapter: Messias waits here; when Marcela reaches him the
## lines play. Steps run in the order they appear under the chapter's Steps.

## "Name: text" lines (see Dialog).
@export var lines := PackedStringArray()
## Marcela walks up to Messias and they kiss before the lines.
@export var kiss := false
@export_enum("down", "up", "left", "right") var messias_facing := "down"
## Messias is standing in the water here.
@export var wading := false
