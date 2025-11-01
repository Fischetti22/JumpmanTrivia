extends CanvasLayer

signal answered(correct: bool, chosen_idx: int, correct_idx: int, data: Dictionary)


@onready var _question_label: Label = $Panel/MarginContainer/VBoxContainer/QuestionLabel1
@onready var _choices: Array[Button] = [
	$Panel/MarginContainer/VBoxContainer/Choice0,
	$Panel/MarginContainer/VBoxContainer/Choice1,
	$Panel/MarginContainer/VBoxContainer/Choice2,
	$Panel/MarginContainer/VBoxContainer/Choice3,
]

var _current: Dictionary = {}
var _correct_idx: int = -1
var _can_click := false

func _ready() -> void:
	visible = false
	# allow this UI to work while the game is paused
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	for i in _choices.size():
		_choices[i].pressed.connect(func(): _on_choice_pressed(i))

func show_question(data: Dictionary) -> void:
	# Expected keys: "text": String, "choices": Array[String], "correct_idx": int
	_current = data
	_question_label.text = data.get("text", "???")
	_correct_idx = int(data.get("correct_idx", -1))

	# Fill buttons (pad missing text; hide extra if needed)
	var answers: Array = data.get("choices", [])
	for i in _choices.size():
		if i < answers.size():
			_choices[i].text = str(answers[i])
			_choices[i].visible = true
			_choices[i].disabled = false
		else:
			_choices[i].visible = false

	# open
	visible = true
	_can_click = true
	get_tree().paused = true
	# focus first visible button for keyboard/joypad
	for b in _choices:
		if b.visible:
			b.grab_focus()
			break

func _on_choice_pressed(idx: int) -> void:
	if not _can_click:
		return
	_can_click = false
	var is_correct := (idx == _correct_idx)

	# quick visual feedback (optional)
	for i in _choices.size():
		_choices[i].disabled = true
		if i == _correct_idx:
			_choices[i].add_theme_color_override("font_color", Color(0.3, 1.0, 0.3)) # green
		elif i == idx:
			_choices[i].add_theme_color_override("font_color", Color(1.0, 0.4, 0.4)) # red

	# emit result so World (or whoever) can react
	answered.emit(is_correct, idx, _correct_idx, _current)

func close() -> void:
	# clear per-question overrides
	for b in _choices:
		b.remove_theme_color_override("font_color")
		b.disabled = false
	visible = false
	get_tree().paused = false
