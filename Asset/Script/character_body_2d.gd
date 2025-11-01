extends CharacterBody2D

@export var speed := 200.0
@export var jump_force := -400.0
@export var gravity := 980.0

func _physics_process(delta: float) -> void:
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Horizontal input
	var dir := Input.get_axis("ui_left", "ui_right")
	velocity.x = dir * speed

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force

	move_and_slide()
