extends CharacterBody2D

# ───────────────────────────────────────────────────────────────────────────────
#                               T U N I N G
# ───────────────────────────────────────────────────────────────────────────────
@export var speed: float = 300.0
@export var base_jump_force: float = -1100.0
@export var gravity: float = 980.0

@export var sfx_correct: AudioStreamPlayer2D   # World/SFXCorrect
@export var sfx_wrong:   AudioStreamPlayer2D   # World/SFXWrong
@export var sfx_death:   AudioStreamPlayer2D   # World/SFXDeath





# Respawn
@export var respawn_point: Node2D

# Bottom/Top kill lines
@export var kill_bottom_y: float = 652.0
@export var use_top_kill: bool = false
@export var kill_top_y: float = -211.0

# Prevent instant re-trigger after respawn
@export var respawn_lock_time: float = 0.40
var _respawn_lock: float = 0.0

# Ask a quiz every N distinct *platform* landings
@export var ask_every_landings: int = 10
var _since_last_question: int = 0

# ───────────────────────────────────────────────────────────────────────────────
#                               V I S U A L S
# ───────────────────────────────────────────────────────────────────────────────
@onready var sprite: Sprite2D = $Sprite2D
var tex_idle:  Texture2D = preload("res://Asset/Sprites/player0.png")
var tex_right: Texture2D = preload("res://Asset/Sprites/player0right.png")
var tex_left:  Texture2D = preload("res://Asset/Sprites/player0left.png")

# ───────────────────────────────────────────────────────────────────────────────
#                       C O M B O   /   J U M P   S T A T E
# ───────────────────────────────────────────────────────────────────────────────
var land_streak: int = 0
var last_floor_rid: RID = RID()
var jump_multiplier: float = 1.0
const PAIR_BONUS: float = 1.10  # every 2 *distinct* landings → ×1.10

# ───────────────────────────────────────────────────────────────────────────────
#                    Q U I Z  /  C H E C K P O I N T   S Y S T E M
# ───────────────────────────────────────────────────────────────────────────────

# Stack of quiz-created checkpoints (we append on correct, step back on wrong)
var _checkpoints: Array[Vector2] = []

# Reference to your QuizUI (CanvasLayer/Control). The world calls set_quiz_ui().
var _quiz_ui: Node = null
var _quiz_open: bool = false
var _quiz_connected: bool = false

# Fallback spawn if respawn_point isn’t assigned
var _fallback_spawn: Vector2 = Vector2.ZERO


# ───────────────────────────────────────────────────────────────────────────────
#                                  L I F E C Y C L E
# ───────────────────────────────────────────────────────────────────────────────
func _ready() -> void:
	add_to_group("player")
	_fallback_spawn = global_position
	_checkpoints.clear()
	_checkpoints.append(global_position)  # always have at least one safe spot


# Call this once from the world after instancing/ready:
#   $CharacterBody2D.set_quiz_ui($QuizUI)
func set_quiz_ui(ui: Node) -> void:
	_quiz_ui = ui
	if _quiz_ui == null:
		return
	if not _quiz_connected and _quiz_ui.has_signal("answered"):
		# The QuizUI must emit: answered(correct: bool, chosen_idx: int, correct_idx: int, data: Dictionary)
		_quiz_ui.connect("answered", Callable(self, "_on_quiz_answered"))
		_quiz_connected = true


# ───────────────────────────────────────────────────────────────────────────────
#                               G A M E   L O O P
# ───────────────────────────────────────────────────────────────────────────────


func _physics_process(delta: float) -> void:
	# Do not move while a quiz is onscreen
	if _quiz_open:
		velocity.x = 0.0
		move_and_slide()
		return

	_respawn_lock = max(0.0, _respawn_lock - delta)

	# gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# horizontal input
	var dir: float = Input.get_axis("ui_left", "ui_right")
	velocity.x = dir * speed

	# sprite facing
	if Input.is_action_pressed("ui_right"):
		sprite.texture = tex_right
	elif Input.is_action_pressed("ui_left"):
		sprite.texture = tex_left
	else:
		sprite.texture = tex_idle

	# physics move
	move_and_slide()

	# detect a *new* floor contact via slide collisions
	var landed: bool = false
	var this_floor_rid: RID = RID()
	for i in range(get_slide_collision_count()):
		var c := get_slide_collision(i)
		if c.get_normal().y < -0.6: # floor-like
			landed = true
			this_floor_rid = c.get_collider_rid()
			break

	if landed and this_floor_rid != last_floor_rid:
		land_streak += 1
		_since_last_question += 1
		last_floor_rid = this_floor_rid

		# every 2 distinct landings → ×1.25, cumulative
		var pairs: int = int(floor(land_streak / 2.0))
		jump_multiplier = pow(PAIR_BONUS, float(pairs))

		# ask periodically
		if _since_last_question >= ask_every_landings:
			_since_last_question = 0
			_trigger_quiz()

	# jump (tap or hold) while grounded
	if is_on_floor() and (Input.is_action_pressed("jump") or Input.is_action_just_pressed("jump")):
		_do_jump()

	# releasing jump cancels the combo
	if Input.is_action_just_released("jump"):
		_reset_combo()

	# kill lines (respect lock)
	if _respawn_lock <= 0.0:
		if global_position.y > kill_bottom_y:
			respawn_to_checkpoint()
		elif use_top_kill and global_position.y < kill_top_y:
			respawn_to_checkpoint()


# ───────────────────────────────────────────────────────────────────────────────
#                           Q U I Z   H E L P E R S
# ───────────────────────────────────────────────────────────────────────────────
func _trigger_quiz() -> void:
	# No UI attached? Just create a checkpoint so the flow never blocks.
	if _quiz_ui == null:
		_checkpoints.append(global_position)
		return

	# ask a question based on height (QuestionManager is an Autoload)
	var tier: String = QuestionManager.tier_for_y(global_position.y)  # "easy".."very_hard"
	var q: Dictionary = QuestionManager.get_question(tier)

	if typeof(q) != TYPE_DICTIONARY:
		_checkpoints.append(global_position)
		return

	_quiz_open = true
	get_tree().paused = true          # freeze world while answering
	_quiz_ui.visible = true
	# QuizUI must implement show_question(data: Dictionary)
	_quiz_ui.call("show_question", q)


func _on_quiz_answered(correct: bool, _chosen_idx: int, _correct_idx: int, _data: Dictionary) -> void:
	_quiz_open = false
	if is_instance_valid(_quiz_ui):
		_quiz_ui.visible = false
	get_tree().paused = false

	if correct:
		if is_instance_valid(sfx_correct):
			sfx_correct.play()
		# Keep multiplier; add a new safe spot here
		_checkpoints.append(global_position)
	else:
		if is_instance_valid(sfx_wrong):
			sfx_wrong.play()
		# Wrong answer: end the multiplier / combo immediately
		_reset_combo()

		# Step back to previous checkpoint (or first if only one)
		if _checkpoints.size() > 0:
			var dest_index: int = max(0, _checkpoints.size() - 2)
			global_position = _checkpoints[dest_index]
			velocity = Vector2.ZERO
			# Clear last_floor_rid so the next landing is counted as a NEW floor
			last_floor_rid = RID()



# ───────────────────────────────────────────────────────────────────────────────
#                         M O V E M E N T   H E L P E R S
# ───────────────────────────────────────────────────────────────────────────────
func _do_jump() -> void:
	velocity.y = base_jump_force * jump_multiplier

func _reset_combo() -> void:
	land_streak = 0
	jump_multiplier = 1.0
	last_floor_rid = RID()


# Public method the world/pause menu can call
func respawn_to_checkpoint() -> void:
	if is_instance_valid(sfx_death):
		sfx_death.play()

	_reset_combo()
	var target_position: Vector2 = _fallback_spawn
	if _checkpoints.size() > 0:
		target_position = _checkpoints.back()
	elif is_instance_valid(respawn_point):
		target_position = respawn_point.global_position

	global_position = target_position
	velocity = Vector2.ZERO
	_respawn_lock = respawn_lock_time



# Optional fallback if some code calls die()
func die() -> void:
	respawn_to_checkpoint()
