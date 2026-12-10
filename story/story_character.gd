class_name StoryCharacter
extends Node2D
## A character moved by the story (Messias): faces, walks and wades.

@export var speed := 60.0

var _wading := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _water: Node2D = $Water


func _ready() -> void:
	_water.draw.connect(_draw_water)


func face(view: String) -> void:
	_sprite.play("idle_" + view)


func set_wading(wading: bool) -> void:
	_wading = wading
	_water.queue_redraw()


func _draw() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 6.0, Palette.SHADOW)


func _draw_water() -> void:
	if _wading:
		Iso.draw_blob(_water, Vector2(0, -3), 9.0, Player.WATER)
		_water.draw_line(Vector2(-8, -5), Vector2(8, -5), Player.WATER_LIGHT)
