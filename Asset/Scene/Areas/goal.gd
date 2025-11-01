# GoalArea.gd (Godot 4)
extends Area2D

@export_file("*.tscn") var next_scene: String = "res://Asset/Scene/Areas/winner.tscn"
@export var player_group: String = "player"  

func _ready() -> void:
	# make sure the signal is wired
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group(player_group):
		return
	# ensure the game isn't paused (e.g., if a quiz had just shown)
	get_tree().paused = false
	get_tree().change_scene_to_file(next_scene)
