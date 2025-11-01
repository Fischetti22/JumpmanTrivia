extends Area2D


# Drag a Position2D/Marker2D from your scene into this export slot.
# That point becomes the safe respawn location.
@export var level_start_pos: Node2D
@export var respawn_point: NodePath


func _ready() -> void:
	# Make sure we’re monitoring so body_entered will fire.
	monitoring = true

# Connect Area2D -> "body_entered(body: Node)" to this method in the editor
func _on_LavaKill_body_entered(body: Node) -> void:
	if not body or not body.is_in_group("player"):
		return

	# 1) Tell the player to reset any jump combo
	if body.has_method("_reset_combo"):
		body._reset_combo()

	# 2) Move the player to the respawn point if provided
	if respawn_point != NodePath():
		var p := get_node_or_null(respawn_point)
		if p and p is Node2D:
			body.global_position = (p as Node2D).global_position

	# 3) Zero the velocity so they don’t keep falling after teleport
	if body.has_variable("velocity"):
		body.velocity = Vector2.ZERO

	# (Optional) If your player script exposes a die() method, call it too
	if body.has_method("die"):
		body.die()
