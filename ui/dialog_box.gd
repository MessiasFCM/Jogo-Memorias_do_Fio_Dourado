extends CanvasLayer
## Autoload "Dialog": story text at the bottom of the screen and chapter
## title cards. Lines written as "Name: text" show the name above the text.
##
##     await Dialog.play(["Marcela: Oi!", "Messias: Oi..."])

signal finished

const CHARS_PER_SECOND := 40.0

var is_open := false

var _lines := PackedStringArray()
var _index := 0
var _owns_lock := false
var _opened_frame := -1

@onready var _box: Control = $Box
@onready var _speaker: Label = %Speaker
@onready var _text: RichTextLabel = %Text
@onready var _card: Control = $Card
@onready var _card_title: Label = %CardTitle
@onready var _card_subtitle: Label = %CardSubtitle


func _ready() -> void:
	_box.hide()
	_card.hide()


func play(lines: PackedStringArray) -> void:
	if lines.is_empty():
		return
	if is_open:
		await finished
	_lines = lines
	_index = 0
	is_open = true
	_opened_frame = Engine.get_process_frames()
	# Cutscenes may already hold the lock; only release it if we took it.
	_owns_lock = not GameManager.is_ui_open
	GameManager.set_ui_open(true)
	_box.show()
	_show_line()
	await finished


func title_card(title: String, subtitle: String) -> void:
	_card_title.text = title
	_card_subtitle.text = subtitle
	_card.modulate.a = 0.0
	_card.show()
	var fade := create_tween()
	fade.tween_property(_card, "modulate:a", 1.0, 0.6)
	fade.tween_interval(1.8)
	fade.tween_property(_card, "modulate:a", 0.0, 0.6)
	await fade.finished
	_card.hide()


func _process(delta: float) -> void:
	if is_open and _text.visible_ratio < 1.0:
		_text.visible_characters += maxi(1, int(CHARS_PER_SECOND * delta + 0.5))


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or Engine.get_process_frames() == _opened_frame:
		return
	var click := event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	var advance: bool = event.is_action_pressed("interact") or click
	if not advance:
		return
	get_viewport().set_input_as_handled()
	advance_line()


## Shows the whole line if it is still typing, otherwise goes to the next one.
func advance_line() -> void:
	if _text.visible_ratio < 1.0:
		_text.visible_characters = -1
		return
	_index += 1
	if _index < _lines.size():
		_show_line()
		return
	_box.hide()
	is_open = false
	if _owns_lock:
		GameManager.set_ui_open(false)
	finished.emit()


func _show_line() -> void:
	var line := _lines[_index]
	var colon := line.find(": ")
	var speaker := ""
	if colon > 0 and colon <= 16 and not line.substr(0, colon).contains(" "):
		speaker = line.substr(0, colon)
		line = line.substr(colon + 2)
	_speaker.text = speaker
	_speaker.visible = not speaker.is_empty()
	_text.text = line
	_text.visible_characters = 0
