class_name StoryButton
extends Button
## Minecraft-style menu button in purple velvet: the whole button is drawn here,
## with a gold border and gold text when selected.

## The velvet texture, built once for every button.
static var _velvet: ImageTexture


func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size.y = 18.0
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for style in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	# Hide Godot's own text: _draw writes it.
	for color in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(color, Color.TRANSPARENT)
	mouse_entered.connect(func() -> void:
		if not disabled:
			grab_focus()
	)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _draw() -> void:
	var box := Rect2(Vector2.ZERO, size)
	var mode := get_draw_mode()
	var active := has_focus() and not disabled
	var pressed_down := mode == DRAW_PRESSED or mode == DRAW_HOVER_PRESSED

	draw_rect(box, Color.BLACK)
	var inner := box.grow(-1)
	var tint := Color.WHITE
	if disabled:
		tint = Color(0.55, 0.55, 0.6)
	elif pressed_down:
		tint = Color(0.75, 0.7, 0.8)
	elif active:
		tint = Color(1.35, 1.1, 0.95)
	draw_texture_rect(_velvet_texture(), inner, true, tint)

	# Light edge on top, dark edge below (swapped while pressed).
	var light := Color(1, 1, 1, 0.18)
	var dark := Color(0, 0, 0, 0.45)
	if pressed_down:
		var swap := light
		light = dark
		dark = swap
	draw_rect(Rect2(inner.position, Vector2(inner.size.x, 1)), light)
	draw_rect(Rect2(inner.position, Vector2(1, inner.size.y)), light)
	draw_rect(Rect2(inner.position.x, inner.end.y - 2, inner.size.x, 2), dark)
	draw_rect(Rect2(inner.end.x - 1, inner.position.y, 1, inner.size.y), dark)
	if active:
		draw_rect(box.grow(-0.5), Palette.GOLD, false, 1.0)

	var color := Palette.GOLD if active else Palette.CREAM
	if disabled:
		color = Palette.LILAC.darkened(0.3)
	var text_position := Vector2(size.x / 2.0, roundf(size.y / 2.0 + 3.0) + (1.0 if pressed_down else 0.0))
	Palette.draw_text(self, text, text_position, color, true)


static func _velvet_texture() -> ImageTexture:
	if _velvet:
		return _velvet
	var tones := [Color("3a2552"), Color("3f2858"), Color("35214b"), Color("442c5e"), Color("311e45")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var image := Image.create(32, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 32:
			image.set_pixel(x, y, tones[rng.randi_range(0, tones.size() - 1)])
	_velvet = ImageTexture.create_from_image(image)
	return _velvet
