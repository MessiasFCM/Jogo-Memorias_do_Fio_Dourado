@tool
class_name MemoryDoor
extends Area2D
## A cottage in the lobby plaza, linked to a RoomData. Windows, door, light
## and sparks show whether the room is LOCKED, UNLOCKED or COMPLETED.

const BASE := Rect2(-20, -20, 40, 40)
const WALL_HEIGHT := 32.0
const ROOF_HEIGHT := 18.0
const EAVE := 3.0
const PLASTER_LEFT := Color("d9c7a3")
const PLASTER_RIGHT := Color("b59e80")
const HEART := ["X.X", "XXX", ".X."]

@export var room_data: RoomData
@export var roof_color := Color("9c4438")

var _state: RoomData.State = RoomData.State.UNLOCKED
var _glow: Node2D

@onready var _light: PointLight2D = $DoorLight
@onready var _sparks: GPUParticles2D = $Sparks
@onready var _spawn_point: Marker2D = $SpawnPoint


func _ready() -> void:
	_glow = Palette.add_glow_layer(self, _draw_glow)
	set_process(Engine.is_editor_hint())
	if Engine.is_editor_hint():
		return
	Iso.create_collision(self, BASE)
	var reach := CollisionPolygon2D.new()
	reach.polygon = Iso.diamond(BASE.grow(10))
	add_child(reach)
	if room_data == null:
		push_warning("MemoryDoor '%s' has no RoomData." % name)
		return
	_apply_state(GameManager.get_room_state(room_data))
	if SaveManager.last_door_id == room_data.id:
		_place_player_at_spawn.call_deferred()


func _process(_delta: float) -> void:
	# Editor only: live preview.
	queue_redraw()
	_glow.queue_redraw()


func interact(_player: Player) -> void:
	if _state == RoomData.State.LOCKED:
		var shake := create_tween()
		for offset: float in [-2.0, 2.0, -1.0, 0.0]:
			shake.tween_property(self, "position:x", position.x + offset, 0.05)
		return
	GameManager.enter_room(room_data)


func get_interaction_hint() -> String:
	return "Trancada" if _state == RoomData.State.LOCKED else "[E] Entrar"


func _apply_state(state: RoomData.State) -> void:
	_state = state
	match state:
		RoomData.State.LOCKED:
			_light.energy = 0.0
			_sparks.emitting = false
		RoomData.State.UNLOCKED:
			_sparks.emitting = true
			var breathe := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			breathe.tween_property(_light, "energy", 1.3, 1.2)
			breathe.tween_property(_light, "energy", 0.7, 1.2)
		RoomData.State.COMPLETED:
			_light.energy = 0.6
			_sparks.emitting = true
			_sparks.amount_ratio = 0.4
	queue_redraw()
	_glow.queue_redraw()


func _place_player_at_spawn() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.teleport(_spawn_point.global_position)


func _p(x: float, y: float, height: float) -> Vector2:
	return Iso.lifted(Vector2(x, y), height)


## A quad on the front-left wall (y = 20), from x0 to x1 and h0 to h1.
func _left_quad(x0: float, x1: float, h0: float, h1: float) -> PackedVector2Array:
	var y := BASE.end.y
	return PackedVector2Array([_p(x0, y, h0), _p(x1, y, h0), _p(x1, y, h1), _p(x0, y, h1)])


## A quad on the front-right wall (x = 20), from y0 to y1 and h0 to h1.
func _right_quad(y0: float, y1: float, h0: float, h1: float) -> PackedVector2Array:
	var x := BASE.end.x
	return PackedVector2Array([_p(x, y0, h0), _p(x, y1, h0), _p(x, y1, h1), _p(x, y0, h1)])


func _door_outline() -> PackedVector2Array:
	var y := BASE.end.y
	return PackedVector2Array([
		_p(-6, y, 0), _p(-6, y, 18), _p(-3, y, 21), _p(3, y, 21), _p(6, y, 18), _p(6, y, 0),
	])


func _draw() -> void:
	Iso.draw_blob(self, Iso.to_screen(Vector2(4, 4)), 34.0, Palette.SHADOW)
	Iso.draw_block(self, BASE, WALL_HEIGHT, roof_color, PLASTER_LEFT, PLASTER_RIGHT)

	# Half-timber frame.
	var wood := Palette.WOOD
	for x: float in [-20.0, -9.0, 9.0, 19.0]:
		draw_colored_polygon(_left_quad(x, x + 1.5, 0, WALL_HEIGHT), wood)
	for y: float in [-20.0, -1.0, 19.0]:
		draw_colored_polygon(_right_quad(y, y + 1.5, 0, WALL_HEIGHT), wood)
	draw_colored_polygon(_left_quad(-20, 20, WALL_HEIGHT - 3, WALL_HEIGHT), wood)
	draw_colored_polygon(_right_quad(-20, 20, WALL_HEIGHT - 3, WALL_HEIGHT), wood)
	draw_colored_polygon(_right_quad(-20, 20, 11, 12.5), wood)

	var door := _door_outline()
	draw_colored_polygon(door, Color("3b2a22") if _state == RoomData.State.LOCKED else Color("6e4a2e"))
	draw_line(_p(0, BASE.end.y, 1), _p(0, BASE.end.y, 20), Color("2a1c16"))
	if _state == RoomData.State.LOCKED:
		_draw_windows(self, Palette.DARK_WINDOW)
	_draw_roof()


func _draw_windows(canvas: CanvasItem, color: Color) -> void:
	for quad: PackedVector2Array in [
		_left_quad(11, 17, 12, 22), _left_quad(-17, -11, 12, 22),
		_right_quad(-14, -6, 15, 25), _right_quad(6, 14, 15, 25),
	]:
		canvas.draw_colored_polygon(quad, color)
		canvas.draw_line(quad[0].lerp(quad[1], 0.5), quad[3].lerp(quad[2], 0.5), Palette.WOOD)


func _draw_roof() -> void:
	var eave := WALL_HEIGHT - 1.0
	var ridge := WALL_HEIGHT + ROOF_HEIGHT
	var x0 := BASE.position.x - EAVE
	var x1 := BASE.end.x + EAVE
	var back := BASE.position.y - EAVE
	var front := BASE.end.y + EAVE
	var shade := roof_color.darkened(0.35)
	draw_colored_polygon(PackedVector2Array([_p(x0, 0, ridge), _p(x1, 0, ridge), _p(x1, back, eave), _p(x0, back, eave)]), shade)
	draw_colored_polygon(PackedVector2Array([_p(20, -20, WALL_HEIGHT), _p(20, 20, WALL_HEIGHT), _p(20, 0, ridge - 2)]), PLASTER_RIGHT.darkened(0.1))
	draw_colored_polygon(PackedVector2Array([_p(x0, front, eave), _p(x1, front, eave), _p(x1, 0, ridge), _p(x0, 0, ridge)]), roof_color)
	for k in range(1, 5):
		var t := k / 5.0
		draw_line(_p(x0, lerpf(front, 0, t), lerpf(eave, ridge, t)), _p(x1, lerpf(front, 0, t), lerpf(eave, ridge, t)), shade)
	draw_line(_p(x1, front, eave), _p(x1, 0, ridge), shade)
	draw_line(_p(x0, 0, ridge), _p(x1, 0, ridge), roof_color.lightened(0.3))


func _draw_glow() -> void:
	if _state != RoomData.State.LOCKED:
		_draw_windows(_glow, Palette.WARM_WINDOW)
		_glow.draw_polyline(_door_outline(), Palette.GOLD, 1.0)
	if _state == RoomData.State.COMPLETED:
		var origin := _p(0, BASE.end.y, 27).round() - Vector2(1, 0)
		for y in HEART.size():
			for x in HEART[y].length():
				if HEART[y][x] == "X":
					_glow.draw_rect(Rect2(origin + Vector2(x, y), Vector2.ONE), Palette.GOLD)
	if room_data:
		var color := Palette.LILAC if _state == RoomData.State.LOCKED else Palette.GOLD
		Palette.draw_text(_glow, room_data.title, _p(0, 0, WALL_HEIGHT + ROOF_HEIGHT) + Vector2(0, -6), color, true)
