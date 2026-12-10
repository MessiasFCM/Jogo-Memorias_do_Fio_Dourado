@tool
class_name Prop
extends Area2D
## Scenery drawn in code: park, party hall and beach pieces. Solid kinds get
## a collision at runtime. With `lines` set, the prop can be inspected with E.
## WATER makes the player wade while inside it.

enum Kind { TREE, PALM, LAMP, BENCH, FLOWERS, BUSH, COUCH, TABLE, BALLOONS, DJ, SIGN, BUS, BANANA_BOAT, KIOSK, UMBRELLA, WATER }

const SOLID := {
	Kind.TREE: Rect2(-3, -3, 6, 6), Kind.PALM: Rect2(-3, -3, 6, 6), Kind.LAMP: Rect2(-2, -2, 4, 4),
	Kind.BENCH: Rect2(-10, -3, 20, 6), Kind.BUSH: Rect2(-5, -5, 10, 10), Kind.COUCH: Rect2(-14, -5, 28, 10),
	Kind.TABLE: Rect2(-8, -8, 16, 16), Kind.DJ: Rect2(-12, -6, 24, 12), Kind.BUS: Rect2(-40, -12, 80, 24),
	Kind.KIOSK: Rect2(-14, -10, 28, 20),
}
const LIGHT_TEXTURE := preload("res://fx/soft_glow_texture.tres")
const LEAF_DARK := Color("22492e")
const LEAF := Color("30623a")
const LEAF_LIGHT := Color("468046")
const BARK := Color("5a3a28")

@export var kind := Kind.TREE
## Accent color: flowers, balloons, table cloth, umbrella.
@export var color := Color("e86a8a")
## WATER only: floor size in world units, from the prop's origin.
@export var size := Vector2(96, 96)
## SIGN text.
@export var label := ""
## Shown in the dialog box when the player presses E next to the prop.
@export var lines := PackedStringArray()

var _glow: Node2D
var _time := 0.0


func _ready() -> void:
	_glow = Palette.add_glow_layer(self, _draw_glow)
	collision_layer = 4 if not lines.is_empty() else 0
	collision_mask = 2 if kind == Kind.WATER else 0
	monitoring = kind == Kind.WATER
	set_process(Engine.is_editor_hint() or kind == Kind.WATER)
	if Engine.is_editor_hint():
		return
	if SOLID.has(kind):
		Iso.create_collision(self, SOLID[kind])
	if not lines.is_empty():
		var reach := CollisionPolygon2D.new()
		reach.polygon = Iso.diamond(SOLID.get(kind, Rect2(-8, -8, 16, 16)).grow(10))
		add_child(reach)
	if kind == Kind.WATER:
		var area := CollisionPolygon2D.new()
		area.polygon = Iso.diamond(Rect2(Vector2.ZERO, size))
		add_child(area)
		body_entered.connect(_set_wading.bind(true))
		body_exited.connect(_set_wading.bind(false))
	var light_height := {Kind.LAMP: 30.0, Kind.KIOSK: 20.0, Kind.DJ: 16.0}
	if light_height.has(kind):
		var light := PointLight2D.new()
		light.texture = LIGHT_TEXTURE
		light.color = Color(1, 0.8, 0.5)
		light.texture_scale = 0.9
		light.position = Vector2(0, -light_height[kind])
		add_child(light)


func _process(delta: float) -> void:
	_time += delta
	# Water shimmers a few times per second; the editor redraws for preview.
	if Engine.is_editor_hint() or int(_time * 4.0) != int((_time - delta) * 4.0):
		queue_redraw()
		_glow.queue_redraw()


func interact(_player: Player) -> void:
	Dialog.play(lines)


func get_interaction_hint() -> String:
	return "[E] Ver"


func _set_wading(body: Node2D, wading: bool) -> void:
	if body.has_method("set_wading"):
		body.call("set_wading", wading)


func _p(x: float, y: float, height: float) -> Vector2:
	return Iso.lifted(Vector2(x, y), height)


## A block that starts `bottom` px above the floor.
func _block(base: Rect2, bottom: float, top: float, top_color: Color, left: Color, right: Color) -> void:
	draw_set_transform(Vector2(0, -bottom))
	Iso.draw_block(self, base, top - bottom, top_color, left, right)
	draw_set_transform(Vector2.ZERO)


## A quad on a face of constant y (front-left faces), x0..x1, h0..h1.
func _quad_y(y: float, x0: float, x1: float, h0: float, h1: float) -> PackedVector2Array:
	return PackedVector2Array([_p(x0, y, h0), _p(x1, y, h0), _p(x1, y, h1), _p(x0, y, h1)])


## A quad on a face of constant x (front-right faces), y0..y1, h0..h1.
func _quad_x(x: float, y0: float, y1: float, h0: float, h1: float) -> PackedVector2Array:
	return PackedVector2Array([_p(x, y0, h0), _p(x, y1, h0), _p(x, y1, h1), _p(x, y0, h1)])


func _ellipse(center: Vector2, radius: Vector2, fill: Color) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, radius.y / radius.x))
	draw_circle(Vector2.ZERO, radius.x, fill)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	match kind:
		Kind.TREE: _draw_tree()
		Kind.PALM: _draw_palm()
		Kind.LAMP: _draw_lamp()
		Kind.BENCH: _draw_bench()
		Kind.FLOWERS: _draw_flowers()
		Kind.BUSH: _draw_bush()
		Kind.COUCH: _draw_couch()
		Kind.TABLE: _draw_table()
		Kind.BALLOONS: _draw_balloons()
		Kind.DJ: _draw_dj()
		Kind.SIGN: _draw_sign()
		Kind.BUS: _draw_bus()
		Kind.BANANA_BOAT: _draw_banana_boat()
		Kind.KIOSK: _draw_kiosk()
		Kind.UMBRELLA: _draw_umbrella()
		Kind.WATER: _draw_water()


func _draw_tree() -> void:
	Iso.draw_blob(self, Vector2(0, 2), 14.0, Palette.SHADOW)
	Iso.draw_block(self, Rect2(-2, -2, 4, 4), 14.0, BARK, BARK.lightened(0.1), BARK.darkened(0.3))
	var top := Vector2(0, -26)
	draw_circle(top + Vector2(0, 3), 13.0, LEAF_DARK)
	draw_circle(top + Vector2(-5, -1), 9.0, LEAF)
	draw_circle(top + Vector2(5, -3), 8.0, LEAF)
	draw_circle(top + Vector2(-2, -7), 6.0, LEAF_LIGHT)


func _draw_palm() -> void:
	Iso.draw_blob(self, Vector2(0, 2), 12.0, Palette.SHADOW)
	var top := Vector2.ZERO
	for i in 12:
		top = Vector2(roundf(sin(i * 0.15) * 4.0), -i * 3.0)
		draw_rect(Rect2(top + Vector2(-2, -3), Vector2(4, 3)), Color("7a5a3a") if i % 2 == 0 else Color("664a30"))
	top += Vector2(0, -3)
	for angle: float in [-2.8, -2.2, -1.5, -0.9, -0.3, 0.3]:
		var direction := Vector2(cos(angle), sin(angle) * 0.6)
		var normal := Vector2(-direction.y, direction.x)
		draw_colored_polygon(PackedVector2Array([
			top, top + direction * 10.0 + normal * 3.0, top + direction * 18.0 + Vector2(0, 6), top + direction * 10.0 - normal * 1.0,
		]), LEAF if angle < -1.0 else LEAF_LIGHT)
	draw_rect(Rect2(top + Vector2(-2, 0), Vector2(2, 2)), Color("4a3020"))
	draw_rect(Rect2(top + Vector2(1, 1), Vector2(2, 2)), Color("4a3020"))


func _draw_lamp() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 5.0, Palette.SHADOW)
	draw_rect(Rect2(-2, -2, 4, 2), Color("1c1826"))
	draw_rect(Rect2(-1, -30, 2, 28), Color("2a2436"))
	draw_rect(Rect2(-3, -35, 6, 6), Color("1c1826"))


func _draw_bench() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 12.0, Palette.SHADOW)
	var wood := Color("8a5a36")
	for x: float in [-10.0, 8.0]:
		Iso.draw_block(self, Rect2(x, -3, 2, 6), 5.0, Color("2a2436"), Color("2a2436"), Color("1c1826"))
	_block(Rect2(-10, -3, 20, 6), 5.0, 7.0, wood.lightened(0.15), wood, wood.darkened(0.3))
	_block(Rect2(-10, -3, 20, 1.5), 7.0, 14.0, wood.lightened(0.1), wood, wood.darkened(0.3))


func _draw_flowers() -> void:
	for spot: Vector2 in [Vector2(-6, -1), Vector2(-2, 2), Vector2(3, -2), Vector2(6, 1), Vector2(0, -4), Vector2(-4, -4), Vector2(4, 3)]:
		draw_rect(Rect2(spot + Vector2(0, -1), Vector2(1, 2)), LEAF_LIGHT)
		draw_rect(Rect2(spot + Vector2(-1, -3), Vector2(2, 2)), color)
		draw_rect(Rect2(spot + Vector2(0, -3), Vector2.ONE), color.lightened(0.5))


func _draw_bush() -> void:
	Iso.draw_blob(self, Vector2(0, 1), 9.0, Palette.SHADOW)
	draw_circle(Vector2(-3, -5), 6.0, LEAF_DARK)
	draw_circle(Vector2(3, -6), 6.0, LEAF)
	draw_circle(Vector2(0, -9), 5.0, LEAF_LIGHT)
	for spot: Vector2 in [Vector2(-4, -7), Vector2(2, -10), Vector2(5, -5)]:
		draw_rect(Rect2(spot, Vector2.ONE), color)


## A brown leather couch with a cup of tea on the arm.
func _draw_couch() -> void:
	var leather := Color("7a4428")
	Iso.draw_blob(self, Vector2.ZERO, 18.0, Palette.SHADOW)
	Iso.draw_block(self, Rect2(-14, -5, 28, 10), 7.0, leather.lightened(0.15), leather, leather.darkened(0.35))
	_block(Rect2(-14, -5, 28, 3), 7.0, 15.0, leather.lightened(0.2), leather.lightened(0.05), leather.darkened(0.3))
	for x: float in [-14.0, 11.0]:
		_block(Rect2(x, -5, 3, 10), 7.0, 11.0, leather.lightened(0.25), leather, leather.darkened(0.3))
	draw_line(_p(0, -2, 7), _p(0, 5, 7), leather.darkened(0.4))
	var cup := _p(12.5, 1, 11).round()
	draw_rect(Rect2(cup + Vector2(-3, 0), Vector2(6, 1)), Color("e8e4dc"))
	draw_rect(Rect2(cup + Vector2(-2, -3), Vector2(4, 3)), Color("f4f2ee"))
	draw_rect(Rect2(cup + Vector2(-2, -3), Vector2(4, 1)), Color("4a6aa8"))
	draw_rect(Rect2(cup + Vector2(2, -2), Vector2(1, 1)), Color("f4f2ee"))


func _draw_table() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 11.0, Palette.SHADOW)
	draw_rect(Rect2(-1, -9, 2, 9), Color("2a2436"))
	draw_rect(Rect2(-9, -10, 18, 6), color.darkened(0.25))
	_ellipse(Vector2(0, -4), Vector2(9, 4.5), color.darkened(0.25))
	_ellipse(Vector2(0, -10), Vector2(9, 4.5), color)
	draw_rect(Rect2(-3, -12, 2, 2), Color("e86a8a"))
	draw_rect(Rect2(1, -12, 2, 2), Color("ffd36b"))


func _draw_balloons() -> void:
	draw_rect(Rect2(-1, -2, 3, 2), Color("2a2436"))
	var tones: Array[Color] = [color, Palette.GOLD, Color("b48ce6")]
	var spots: Array[Vector2] = [Vector2(-5, -30), Vector2(1, -37), Vector2(6, -29)]
	for i in spots.size():
		draw_line(Vector2(0, -2), spots[i] + Vector2(0, 4), Color(1, 1, 1, 0.4))
		draw_circle(spots[i], 4.0, tones[i])
		draw_rect(Rect2(spots[i] + Vector2(-2, -2), Vector2.ONE), tones[i].lightened(0.6))


func _draw_dj() -> void:
	Iso.draw_blob(self, Vector2.ZERO, 16.0, Palette.SHADOW)
	Iso.draw_block(self, Rect2(-12, -6, 24, 12), 12.0, Color("3a3448"), Color("2a2436"), Color("1c1826"))
	for x: float in [-6.0, 6.0]:
		_ellipse(_p(x, 0, 12), Vector2(4, 2), Color("121018"))


func _draw_sign() -> void:
	var half := roundf(maxf(40.0, Palette.FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, Palette.FONT_SIZE).x + 12.0) / 2.0)
	for x: float in [-half + 6.0, half - 8.0]:
		draw_rect(Rect2(x, -20, 2, 20), BARK)
	draw_rect(Rect2(-half, -34, half * 2.0, 15), Color("2a1c30"))
	draw_rect(Rect2(-half, -34, half * 2.0, 15), Palette.GOLD_DARK, false, 1.0)


func _draw_bus() -> void:
	var base := Rect2(-40, -12, 80, 24)
	Iso.draw_blob(self, Vector2(0, 2), 46.0, Palette.SHADOW)
	Iso.draw_block(self, base, 30.0, Color("eeeef2"), Color("d6d6de"), Color("b4b4c0"))
	draw_colored_polygon(_quad_y(12, -40, 40, 7, 11), Color("3c6ebe"))
	draw_colored_polygon(_quad_x(40, -12, 12, 7, 11), Color("3c6ebe"))
	draw_colored_polygon(_quad_y(12, 28, 35, 1, 25), Color("8a8a98"))
	for x: float in [-26.0, 24.0]:
		_ellipse(_p(x, 12, 3), Vector2(5, 4), Color("16141c"))
		_ellipse(_p(x, 12, 3), Vector2(2, 1.5), Color("6a6a78"))


func _draw_banana_boat() -> void:
	for i in 9:
		var x := -20.0 + i * 5.0
		var height := 3.0 + pow(i - 4.0, 2.0) * 0.35
		draw_circle(_p(x, 0, height - 1.0), 4.0, Color("c89a20"))
		draw_circle(_p(x, 0, height), 4.0, Color("f8d43c"))
	for x: float in [-10.0, 0.0, 10.0]:
		draw_rect(Rect2(_p(x, 0, 8).round(), Vector2(1, 2)), Color("2a2436"))
	draw_circle(_p(-22, 0, 10), 2.0, Color("e84a3c"))


func _draw_kiosk() -> void:
	var wood := Color("9a6a40")
	var base := Rect2(-14, -10, 28, 20)
	Iso.draw_blob(self, Vector2(0, 2), 22.0, Palette.SHADOW)
	Iso.draw_block(self, base, 14.0, wood.lightened(0.2), wood, wood.darkened(0.3))
	draw_colored_polygon(_quad_y(10, -14, 14, 12, 14), wood.lightened(0.35))
	for corner: Vector2 in [Vector2(-14, 10), Vector2(14, 10), Vector2(14, -10)]:
		draw_line(_p(corner.x, corner.y, 14), _p(corner.x, corner.y, 22), Color("5a3a28"))
	var roof := Iso.diamond(base.grow(5))
	for i in roof.size():
		roof[i] += Vector2(0, -22)
	draw_colored_polygon(roof, Color("c8a050"))
	for i in 9:
		var t := i / 8.0
		var edge := roof[3].lerp(roof[2], t)
		draw_line(edge, edge + Vector2(0, 3), Color("a07a38"))
		edge = roof[2].lerp(roof[1], t)
		draw_line(edge, edge + Vector2(0, 3), Color("8a6630"))
	for x: float in [-7.0, 5.0]:
		Iso.draw_block(self, Rect2(x, 15, 3, 3), 6.0, Color("c84a3c"), Color("9a3a30"), Color("7a2a24"))


func _draw_umbrella() -> void:
	Iso.draw_blob(self, Vector2(6, 3), 13.0, Palette.SHADOW)
	draw_rect(Rect2(0, -26, 1, 26), Color("d0d0d8"))
	var apex := Vector2(0, -32)
	for i in 8:
		var a0 := PI * i / 8.0
		var a1 := PI * (i + 1) / 8.0
		var rim0 := Vector2(-cos(a0) * 14.0, -24 + sin(a0) * 3.0)
		var rim1 := Vector2(-cos(a1) * 14.0, -24 + sin(a1) * 3.0)
		draw_colored_polygon(PackedVector2Array([apex, rim0, rim1]), color if i % 2 == 0 else Color("f4f2ee"))


func _draw_water() -> void:
	var outline := Iso.diamond(Rect2(Vector2.ZERO, size))
	draw_colored_polygon(outline, Color("26487e"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var phase := int(_time * 4.0)
	for k in int(size.x * size.y / 120.0):
		var spot := Iso.to_screen(Vector2(rng.randf() * size.x, rng.randf() * size.y)).round()
		if (k + phase) % 3 == 0:
			draw_rect(Rect2(spot, Vector2(3, 1)), Color("4a78b4"))
	# Foam where the sea meets the sand.
	draw_polyline(PackedVector2Array([outline[3], outline[0], outline[1]]), Color("c8dcf0"), 1.0)


func _draw_glow() -> void:
	match kind:
		Kind.LAMP:
			_glow.draw_rect(Rect2(-2, -34, 4, 4), Palette.WARM_WINDOW)
		Kind.TABLE:
			_glow.draw_rect(Rect2(0, -15, 1, 3), Color("fff0c8"))
		Kind.DJ:
			var tones: Array[Color] = [Color("ff5a8a"), Color("5ad2ff"), Palette.GOLD, Color("b48ce6")]
			for i in 6:
				var spot := _p(-10 + i * 4, 6, 6).round()
				_glow.draw_rect(Rect2(spot, Vector2(2, 2)), tones[i % tones.size()])
		Kind.SIGN:
			Palette.draw_text(_glow, label, Vector2(0, -23), Palette.GOLD, true)
		Kind.BUS:
			for x in range(-34, 24, 9):
				_glow.draw_colored_polygon(_quad_y(12, x, x + 7, 15, 25), Color("ffd890"))
			_glow.draw_colored_polygon(_quad_x(40, -10, 10, 13, 27), Color("9ab8d8"))
			for y: float in [-9.0, 7.0]:
				_glow.draw_colored_polygon(_quad_x(40, y, y + 3, 3, 6), Color("fff6c8"))
		Kind.KIOSK:
			for i in 7:
				var spot := Iso.diamond(Rect2(-19, -15, 38, 30))[3].lerp(Iso.diamond(Rect2(-19, -15, 38, 30))[2], (i + 0.5) / 7.0)
				_glow.draw_rect(Rect2((spot + Vector2(0, -18)).round(), Vector2.ONE), [Palette.GOLD, Color("ff8a6a"), Color("fff0c8")][i % 3])
			Palette.draw_text(_glow, "BAR", Vector2(0, -32), Palette.GOLD, true)
