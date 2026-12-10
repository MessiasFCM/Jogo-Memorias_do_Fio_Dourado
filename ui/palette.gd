class_name Palette
extends RefCounted
## Shared colors and fonts.

const NIGHT := Color("140e28")
const VELVET := Color("3a2552")
const GOLD := Color("ffd36b")
const GOLD_DARK := Color("b8792a")
const CREAM := Color("f3e6cf")
const LILAC := Color("a99bc4")
const WARM_WINDOW := Color("ffc861")
const DARK_WINDOW := Color("2a2440")
const WOOD := Color("5a3a28")
const SHADOW := Color(0, 0, 0, 0.35)

## Silkscreen stays crisp at multiples of 8.
const FONT := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const FONT_BOLD := preload("res://assets/fonts/Silkscreen-Bold.ttf")
const FONT_SIZE := 8
const UNSHADED := preload("res://fx/unshaded_material.tres")


## Text with a 1 px dark shadow, like the rest of the UI.
static func draw_text(item: CanvasItem, text: String, position: Vector2, color: Color, centered := false) -> void:
	if centered:
		position.x = roundf(position.x - FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x / 2.0)
	item.draw_string(FONT, position + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.BLACK)
	item.draw_string(FONT, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


## Child canvas that ignores CanvasModulate and lights, for things that glow
## (lit windows, bulbs, labels). It draws right after its parent.
static func add_glow_layer(parent: CanvasItem, draw_callback: Callable) -> Node2D:
	var layer := Node2D.new()
	layer.material = UNSHADED
	layer.draw.connect(draw_callback)
	parent.add_child(layer, false, Node.INTERNAL_MODE_FRONT)
	return layer
