@tool
class_name IsoRoom
extends Node2D
## Floor and the two back walls of an isometric room, drawn in code, with
## invisible collisions on the four edges. The back corner of the floor is at
## (0, 0). Used by the lobby plaza and by the memory rooms.

enum FloorStyle { CHECKER, COBBLE, PLANKS, GRASS, SAND }

const WINDOW_SPACING := 48.0
const POST_SPACING := 64.0
const BULB_COLORS: Array[Color] = [Color("ffd36b"), Color("fff0c8"), Color("ffb45a")]

@export var size := Vector2(256, 256)
@export var wall_height := 56.0
@export var floor_style := FloorStyle.CHECKER
@export var floor_a := Color("3b2d4f")
@export var floor_b := Color("45355b")
@export var floor_line := Color("2a2038")
@export var wall_left := Color("4a3358")
@export var wall_right := Color("5a3f68")
@export var wall_top := Color("7a5a86")
## Off for open places (park, beach): no walls, windows or string lights.
@export var walls := true
## Half-timber beams with warm lit windows on the walls.
@export var windows := true
@export var string_lights := true

var _glow: Node2D


func _ready() -> void:
	_glow = Palette.add_glow_layer(self, _draw_glow)
	set_process(Engine.is_editor_hint())
	if Engine.is_editor_hint():
		return
	Iso.create_collision(self, Rect2(-32, -32, size.x + 64, 32))
	Iso.create_collision(self, Rect2(-32, 0, 32, size.y))
	Iso.create_collision(self, Rect2(size.x, 0, 32, size.y))
	Iso.create_collision(self, Rect2(-32, size.y, size.x + 64, 32))


func _process(_delta: float) -> void:
	# Editor only: live preview while tweaking the exports.
	queue_redraw()
	_glow.queue_redraw()


func _draw() -> void:
	_draw_floor()
	if walls:
		_draw_walls()


func _draw_floor() -> void:
	var outline := Iso.diamond(Rect2(Vector2.ZERO, size))
	var drop := Vector2(0, 8)
	draw_colored_polygon(PackedVector2Array([outline[3], outline[2], outline[2] + drop, outline[3] + drop]), floor_line.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([outline[2], outline[1], outline[1] + drop, outline[2] + drop]), floor_line.darkened(0.5))
	var columns := int(size.x / Iso.TILE)
	var rows := int(size.y / Iso.TILE)
	match floor_style:
		FloorStyle.CHECKER:
			draw_colored_polygon(outline, floor_a)
			for i in columns:
				for j in rows:
					if (i + j) % 2 == 0:
						draw_colored_polygon(_tile(i, j, 0.0), floor_b)
			for i in columns + 1:
				draw_line(Iso.to_screen(Vector2(i * Iso.TILE, 0)), Iso.to_screen(Vector2(i * Iso.TILE, size.y)), floor_line)
			for j in rows + 1:
				draw_line(Iso.to_screen(Vector2(0, j * Iso.TILE)), Iso.to_screen(Vector2(size.x, j * Iso.TILE)), floor_line)
		FloorStyle.COBBLE:
			draw_colored_polygon(outline, floor_line)
			var tones: Array[Color] = [floor_a, floor_b, floor_a.lerp(floor_b, 0.5)]
			for i in columns:
				for j in rows:
					draw_colored_polygon(_tile(i, j, 1.0), tones[(i * 7 + j * 13 + i * j) % 3])
		FloorStyle.PLANKS:
			var band := Iso.TILE / 2.0
			for j in int(size.y / band):
				var y := j * band
				draw_colored_polygon(Iso.diamond(Rect2(0, y, size.x, band)), floor_a if j % 2 == 0 else floor_b)
				draw_line(Iso.to_screen(Vector2(0, y)), Iso.to_screen(Vector2(size.x, y)), floor_line)
				var x := float((j * 37) % 48)
				while x < size.x:
					draw_line(Iso.to_screen(Vector2(x, y)), Iso.to_screen(Vector2(x, y + band)), floor_line)
					x += 48.0
		FloorStyle.GRASS, FloorStyle.SAND:
			draw_colored_polygon(outline, floor_a)
			for i in columns:
				for j in rows:
					if (i * 5 + j * 3 + i * j) % 4 == 0:
						draw_colored_polygon(_tile(i, j, 0.0), floor_b)
			# Tufts of grass or specks of sand, scattered but fixed.
			var rng := RandomNumberGenerator.new()
			rng.seed = 21
			for k in int(size.x * size.y / 160.0):
				var spot := Iso.to_screen(Vector2(rng.randf() * size.x, rng.randf() * size.y)).round()
				if floor_style == FloorStyle.GRASS:
					draw_rect(Rect2(spot, Vector2(1, 2)), floor_line)
					draw_rect(Rect2(spot + Vector2(2, 1), Vector2(1, 1)), floor_line)
				else:
					draw_rect(Rect2(spot, Vector2.ONE), floor_line)


func _tile(i: int, j: int, inset: float) -> PackedVector2Array:
	return Iso.diamond(Rect2(i * Iso.TILE + inset, j * Iso.TILE + inset, Iso.TILE - inset * 2.0, Iso.TILE - inset * 2.0))


func _draw_walls() -> void:
	var up := Vector2(0, -wall_height)
	var corner := Iso.to_screen(Vector2.ZERO)
	var right_end := Iso.to_screen(Vector2(size.x, 0))
	var left_end := Iso.to_screen(Vector2(0, size.y))
	draw_colored_polygon(PackedVector2Array([corner, right_end, right_end + up, corner + up]), wall_right)
	draw_colored_polygon(PackedVector2Array([corner, left_end, left_end + up, corner + up]), wall_left)

	if windows:
		_draw_beams(Vector2.RIGHT, size.x)
		_draw_beams(Vector2.DOWN, size.y)
	if string_lights:
		_draw_wires(Vector2.RIGHT, size.x)
		_draw_wires(Vector2.DOWN, size.y)

	var top_right := Iso.diamond(Rect2(-6, -6, size.x + 6, 6))
	var top_left := Iso.diamond(Rect2(-6, 0, 6, size.y))
	for i in 4:
		top_right[i] += up
		top_left[i] += up
	draw_colored_polygon(top_right, wall_top)
	draw_colored_polygon(top_left, wall_top)


func _wall_point(axis: Vector2, along: float, height: float) -> Vector2:
	return Iso.lifted(axis * along, height)


func _wall_quad(axis: Vector2, from: float, to: float, bottom: float, top: float) -> PackedVector2Array:
	return PackedVector2Array([
		_wall_point(axis, from, bottom), _wall_point(axis, to, bottom),
		_wall_point(axis, to, top), _wall_point(axis, from, top),
	])


## Dark timber: posts between windows and a beam across the wall.
func _draw_beams(axis: Vector2, length: float) -> void:
	var beam := wall_left.darkened(0.55)
	draw_colored_polygon(_wall_quad(axis, 0.0, length, wall_height - 14.0, wall_height - 11.0), beam)
	draw_colored_polygon(_wall_quad(axis, 0.0, length, 2.0, 0.0), beam)
	var along := WINDOW_SPACING / 2.0
	while along < length:
		draw_colored_polygon(_wall_quad(axis, along - 1.5, along + 1.5, 0.0, wall_height), beam)
		along += WINDOW_SPACING


func _draw_wires(axis: Vector2, length: float) -> void:
	var along := 0.0
	while along < length:
		draw_polyline(_wire(axis, along, minf(along + POST_SPACING, length)), Color("1c1424"), 1.0)
		along += POST_SPACING


func _wire(axis: Vector2, from: float, to: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var a := _wall_point(axis, from, wall_height - 4.0)
	var b := _wall_point(axis, to, wall_height - 4.0)
	for step in 17:
		var t := step / 16.0
		points.append((a.lerp(b, t) + Vector2(0, 8.0 * 4.0 * t * (1.0 - t))).round())
	return points


func _draw_glow() -> void:
	if not walls:
		return
	if windows:
		_draw_windows(Vector2.RIGHT, size.x)
		_draw_windows(Vector2.DOWN, size.y)
	if string_lights:
		for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			var length := size.x if axis == Vector2.RIGHT else size.y
			var along := 0.0
			var index := 0
			while along < length:
				var wire := _wire(axis, along, minf(along + POST_SPACING, length))
				for k in range(2, wire.size() - 1, 3):
					_glow.draw_rect(Rect2(wire[k] + Vector2(0, 1), Vector2.ONE), BULB_COLORS[index % BULB_COLORS.size()])
					index += 1
				along += POST_SPACING


func _draw_windows(axis: Vector2, length: float) -> void:
	var along := WINDOW_SPACING
	while along < length - 8.0:
		var from := along - 8.0
		var to := along + 8.0
		_glow.draw_colored_polygon(_wall_quad(axis, from, to, 14.0, 34.0), Palette.WARM_WINDOW)
		_glow.draw_colored_polygon(_wall_quad(axis, from, to, 24.0, 34.0), Palette.WARM_WINDOW.lightened(0.25))
		var frame := wall_left.darkened(0.55)
		_glow.draw_colored_polygon(_wall_quad(axis, along - 0.75, along + 0.75, 14.0, 34.0), frame)
		_glow.draw_colored_polygon(_wall_quad(axis, from, to, 23.0, 24.5), frame)
		along += WINDOW_SPACING
