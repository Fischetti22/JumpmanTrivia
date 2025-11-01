extends Node2D

@export_file("*.tscn")
var main_menu_scene: String = "res://Asset/Scene/Areas/mainmenu.tscn"

@onready var pause_menu: CanvasLayer = $PauseMenu          # CanvasLayer with PauseMenu.gd
@onready var player: Node = $CharacterBody2D               # your player node
@onready var quiz_ui: CanvasLayer = $QuizUI                # CanvasLayer with QuizUI.gd
@onready var music: AudioStreamPlayer = $Music

func _ready() -> void:
	# Give the player a handle to the quiz UI (the player will trigger questions)
	if is_instance_valid(player) and player.has_method("set_quiz_ui"):
		player.set_quiz_ui(quiz_ui)
	

	# Pause menu signals
	if is_instance_valid(pause_menu):
		if pause_menu.has_signal("resume_pressed"):
			pause_menu.resume_pressed.connect(_on_resume)
		if pause_menu.has_signal("last_safe_pressed"):
			pause_menu.last_safe_pressed.connect(_on_last_safe)
		if pause_menu.has_signal("main_menu_pressed"):
			pause_menu.main_menu_pressed.connect(_on_main_menu)
		if pause_menu.has_signal("exit_pressed"):
			pause_menu.exit_pressed.connect(_on_exit_game)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # ESC
		if is_instance_valid(pause_menu) and pause_menu.has_method("toggle"):
			pause_menu.toggle()
		get_viewport().set_input_as_handled()

# --- Pause actions ---
func _on_resume() -> void:
	if is_instance_valid(pause_menu) and pause_menu.has_method("close"):
		pause_menu.close()

func _on_last_safe() -> void:
	if is_instance_valid(player):
		if player.has_method("respawn_to_checkpoint"):
			player.respawn_to_checkpoint()
		elif player.has_method("die"):
			player.die()
	if is_instance_valid(pause_menu) and pause_menu.has_method("close"):
		pause_menu.close()

func _on_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

func _on_exit_game() -> void:
	get_tree().quit()
