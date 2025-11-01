extends CanvasLayer

@export_file("*.tscn") var world_scene_path: String = "res://Asset/Scene/Areas/world.tscn"

@onready var start_btn: Button    = $Control/Playagain
@onready var quit_btn: Button     = $Control/ExitBtn
@onready var music: AudioStreamPlayer2D = $Music



func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(world_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
