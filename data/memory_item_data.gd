class_name MemoryItemData
extends Resource

@export var title: String = ""
## Free text, e.g. "12 de junho de 2019".
@export var date_text: String = ""
@export_multiline var pages: PackedStringArray = []
@export var photo: Texture2D
@export var is_required: bool = true
## Optional. When set, it must be answered before the memory counts as completed.
@export var quiz: QuizData
