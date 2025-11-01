extends CanvasLayer

signal resume_pressed
signal last_safe_pressed
signal main_menu_pressed
signal exit_pressed

@onready var resume_btn    : Button = $Control/ResumeBtn
@onready var last_safe_btn : Button = $Control/LastSafeBtn
@onready var main_menu_btn : Button = $Control/MainMenuBtn
@onready var exit_btn      : Button = $Control/ExitBtn

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED  # << FIXED FOR GODOT 4 UI DURING PAUSE

	resume_btn.pressed.connect(_on_resume)
	last_safe_btn.pressed.connect(_on_last_safe)
	main_menu_btn.pressed.connect(_on_main_menu)
	exit_btn.pressed.connect(_on_exit)



func open() -> void:
	get_tree().paused = true
	visible = true

func close() -> void:
	visible = false
	get_tree().paused = false

func toggle() -> void:
	if visible: close()
	else: open()

func _on_resume() -> void:
	emit_signal("resume_pressed")

func _on_last_safe() -> void:
	emit_signal("last_safe_pressed")

func _on_main_menu() -> void:
	emit_signal("main_menu_pressed")

func _on_exit() -> void:
	emit_signal("exit_pressed")
