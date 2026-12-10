class_name MemoryModal
extends CanvasLayer

signal finished(memory: MemoryItemData)

const FADE_DURATION := 0.25

var _memory: MemoryItemData
var _page_index: int = 0
var _quiz_passed: bool = false
var _previous_scale_mode: Window.ContentScaleMode

@onready var _root: Control = $Root
@onready var _photo_frame: Control = %PhotoFrame
@onready var _photo: TextureRect = %Photo
@onready var _title: Label = %Title
@onready var _date: Label = %Date
@onready var _body: RichTextLabel = %Body
@onready var _quiz_box: Control = %QuizBox
@onready var _question: Label = %Question
@onready var _options: VBoxContainer = %Options
@onready var _feedback: Label = %Feedback
@onready var _page_label: Label = %PageLabel
@onready var _continue_button: Button = %ContinueButton


func _ready() -> void:
	visible = false
	_continue_button.pressed.connect(_on_continue_pressed)


func open(memory: MemoryItemData) -> void:
	_memory = memory
	_page_index = 0
	_quiz_passed = memory.quiz == null
	_title.text = memory.title
	_date.text = memory.date_text
	_date.visible = not memory.date_text.is_empty()
	_photo.texture = memory.photo
	_photo_frame.visible = memory.photo != null
	_show_page()

	GameManager.set_ui_open(true)
	# The game is drawn at 480x270; switch to full window resolution while
	# open so the photo shows in HD instead of being pixelated.
	_previous_scale_mode = get_window().content_scale_mode
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	visible = true
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, FADE_DURATION)
	_continue_button.grab_focus()


func _show_page() -> void:
	var pages := _memory.pages
	_quiz_box.visible = false
	_body.visible = true
	_body.text = pages[_page_index] if _page_index < pages.size() else ""
	_page_label.text = "%d / %d" % [_page_index + 1, pages.size()]
	_page_label.visible = pages.size() > 1
	_continue_button.disabled = false


func _show_quiz() -> void:
	var quiz := _memory.quiz
	_body.visible = false
	_page_label.visible = false
	_quiz_box.visible = true
	_question.text = quiz.question
	_feedback.text = ""
	for child in _options.get_children():
		child.queue_free()
	var first_option: Button = null
	for i in quiz.options.size():
		var option := StoryButton.new()
		option.text = quiz.options[i]
		option.pressed.connect(_on_option_pressed.bind(i, option))
		_options.add_child(option)
		if first_option == null:
			first_option = option
	_continue_button.disabled = true
	if first_option:
		first_option.grab_focus()


func _on_continue_pressed() -> void:
	if _quiz_box.visible:
		_close()
	elif _page_index < _memory.pages.size() - 1:
		_page_index += 1
		_show_page()
	elif not _quiz_passed:
		_show_quiz()
	else:
		_close()


func _on_option_pressed(index: int, option: Button) -> void:
	if index != _memory.quiz.correct_index:
		option.disabled = true
		_feedback.text = "Hmm... não foi bem assim. Tente de novo."
		return
	_quiz_passed = true
	_feedback.text = "Isso mesmo!"
	for child in _options.get_children():
		(child as Button).disabled = child != option
	_continue_button.disabled = false
	_continue_button.grab_focus()


func _close() -> void:
	_continue_button.disabled = true
	var fade := create_tween()
	fade.tween_property(_root, "modulate:a", 0.0, FADE_DURATION)
	await fade.finished
	visible = false
	get_window().content_scale_mode = _previous_scale_mode
	GameManager.set_ui_open(false)
	finished.emit(_memory)
