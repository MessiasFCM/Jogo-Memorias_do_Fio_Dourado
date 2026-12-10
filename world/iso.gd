class_name Iso
extends RefCounted
## Isometric math. The "world" is the floor seen from above, with 16 x 16
## tiles; on screen each tile is a 32 x 16 diamond.

const TILE := 16.0


static func to_screen(world: Vector2) -> Vector2:
	return Vector2(world.x - world.y, (world.x + world.y) * 0.5)


static func to_world(screen: Vector2) -> Vector2:
	return Vector2(screen.y + screen.x * 0.5, screen.y - screen.x * 0.5)


## A floor point raised `height` px.
static func lifted(world: Vector2, height: float) -> Vector2:
	return to_screen(world) - Vector2(0, height)


## Corners of a floor rectangle on screen: top, right, bottom, left.
static func diamond(rect: Rect2) -> PackedVector2Array:
	var a := rect.position
	var b := rect.end
	return PackedVector2Array([to_screen(a), to_screen(Vector2(b.x, a.y)), to_screen(b), to_screen(Vector2(a.x, b.y))])


## A block standing on `base`, `height` px tall. Only the faces the camera sees.
static func draw_block(item: CanvasItem, base: Rect2, height: float, top: Color, left: Color, right: Color) -> void:
	var ground := diamond(base)
	var up := Vector2(0, -height)
	item.draw_colored_polygon(PackedVector2Array([ground[3], ground[2], ground[2] + up, ground[3] + up]), left)
	item.draw_colored_polygon(PackedVector2Array([ground[2], ground[1], ground[1] + up, ground[2] + up]), right)
	item.draw_colored_polygon(PackedVector2Array([ground[0] + up, ground[1] + up, ground[2] + up, ground[3] + up]), top)


## A flattened ellipse on the floor, for shadows and glows.
static func draw_blob(item: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	item.draw_set_transform(center, 0.0, Vector2(1.0, 0.5))
	item.draw_circle(Vector2.ZERO, radius, color)
	item.draw_set_transform(Vector2.ZERO)


static func create_collision(parent: Node, base: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionPolygon2D.new()
	shape.polygon = diamond(base)
	body.add_child(shape)
	parent.add_child(body)
	return body
