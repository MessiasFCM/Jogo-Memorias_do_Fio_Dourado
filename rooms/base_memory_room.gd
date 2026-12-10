class_name BaseMemoryRoom
extends Node2D

var _memory_points: Array[MemoryPoint] = []
var _active_point: MemoryPoint
var _exit_unlocked: bool = false

@onready var _modal: MemoryModal = %MemoryModal
@onready var _exit_portal: Area2D = %ExitPortal
@onready var _portal_visual: Node2D = %PortalVisual
@onready var _portal_light: PointLight2D = %PortalLight
@onready var _portal_sparks: GPUParticles2D = %PortalSparks
@onready var _hud_label: Label = %HudLabel


func _ready() -> void:
	for node in find_children("*", "Area2D", true, false):
		if node is MemoryPoint:
			var point: MemoryPoint = node
			_memory_points.append(point)
			point.activated.connect(_on_memory_point_activated)
	_modal.finished.connect(_on_modal_finished)
	_exit_portal.body_entered.connect(_on_exit_portal_body_entered)
	_portal_visual.draw.connect(_draw_portal)

	var room := GameManager.current_room
	if room and GameManager.get_room_state(room) == RoomData.State.COMPLETED:
		_unlock_exit()
	elif get_required_remaining() == 0:
		_complete_room()
	_update_hud()


func get_required_total() -> int:
	return _memory_points.filter(func(p: MemoryPoint) -> bool:
		return p.memory and p.memory.is_required
	).size()


func get_required_remaining() -> int:
	return _memory_points.filter(func(p: MemoryPoint) -> bool:
		return p.memory and p.memory.is_required and not p.is_completed
	).size()


func _update_hud() -> void:
	var room := GameManager.current_room
	var title := room.title if room else ""
	var total := get_required_total()
	var status := "Portal aberto!" if _exit_unlocked else "Memórias %d/%d" % [total - get_required_remaining(), total]
	_hud_label.text = "%s\n%s" % [title, status]


func _on_memory_point_activated(point: MemoryPoint) -> void:
	_active_point = point
	_modal.open(point.memory)


func _on_modal_finished(_memory: MemoryItemData) -> void:
	var point := _active_point
	_active_point = null
	if point == null or point.is_completed:
		return
	point.mark_completed()
	GameManager.complete_memory(point.memory)
	if not _exit_unlocked and get_required_remaining() == 0:
		_complete_room()
	_update_hud()


func _complete_room() -> void:
	GameManager.complete_current_room()
	_unlock_exit()


func _unlock_exit() -> void:
	_exit_unlocked = true
	_portal_sparks.emitting = true
	var reveal := create_tween().set_parallel()
	reveal.tween_property(_portal_visual, "modulate", Color.WHITE, 0.8)
	reveal.tween_property(_portal_light, "energy", 1.2, 0.8)


func _draw_portal() -> void:
	var ring := PackedVector2Array()
	for i in 33:
		var angle := TAU * i / 32.0
		ring.append(Vector2(cos(angle) * 14.0, sin(angle) * 7.0).round())
	_portal_visual.draw_colored_polygon(ring, Color(1, 0.85, 0.55, 0.3))
	_portal_visual.draw_polyline(ring, Palette.GOLD, 1.0)


func _on_exit_portal_body_entered(body: Node2D) -> void:
	if _exit_unlocked and body is Player:
		GameManager.return_to_lobby()
