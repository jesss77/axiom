extends CharacterBody2D

# =================================================
# MOVEMENT CONSTANTS
# =================================================
const SPEED := 450.0
const ACCELERATION := 1000.0
const FRICTION := 1500.0
const JUMP_VELOCITY := -670.0

# Dash
const DASH_SPEED := 600.0
const DASH_DURATION := 0.20

# Glide (TIMED)
@export var max_glide_time: float = 1.4   # seconds of glide
@export var glide_gravity: float = 250.0
@export var normal_gravity: float = 1000.0
@export var glide_fall_speed: float = 140.0

var glide_time_left: float = 0.0
var is_gliding: bool = false
var was_gliding: bool = false

# Jump feel
const JUMP_BUFFER_TIME := 0.10
const JUMP_CUT_MULTIPLIER := 0.5

# =================================================
# STATE
# =================================================
var jump_buffer_timer := 0.0

var is_dashing := false
var dash_timer := 0.0
var dash_direction := 1

var is_flipped := false
var last_direction := 1

var is_dead := false

# =================================================
# REFERENCES
# =================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer

# Drag these in Inspector
@export var world_pivot_path: NodePath
@export var borders_path: NodePath

@onready var world_pivot: Node2D = get_node_or_null(world_pivot_path)
@onready var borders: Node2D = get_node_or_null(borders_path)


func _ready() -> void:
	if not has_node("/root/Global"):
		push_error("Global autoload not found! Add global.gd as autoload named 'Global'")

	glide_time_left = max_glide_time

	if world_pivot == null:
		push_warning("world_pivot_path not set. Drag WorldPivot into it in the Inspector.")
	if borders == null:
		push_warning("borders_path not set. Drag Borders into it in the Inspector.")

	# Make sure floor detection matches current flip state
	up_direction = Vector2.DOWN if is_flipped else Vector2.UP
	sprite.scale.y = -1 if is_flipped else 1


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Reset level
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
		return

	# -------------------------
	# LANDING: refresh glide timer
	# (works even when flipped because up_direction changes)
	# -------------------------
	if is_on_floor():
		glide_time_left = max_glide_time
		is_gliding = false
		was_gliding = false

	# -------------------------
	# JUMP BUFFER TIMER
	# -------------------------
	if jump_buffer_timer > 0.0:
		jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

	# Buffer jump input (works in air too)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	# -------------------------
	# DASH UPDATE
	# -------------------------
	if is_dashing:
		_process_dash(delta)
		move_and_slide()
		_update_facing_from_velocity()
		_update_animation()
		return

	# -------------------------
	# GLIDE STATE (decide before gravity)
	# -------------------------
	was_gliding = is_gliding
	is_gliding = _should_glide()

	# -------------------------
	# GRAVITY
	# -------------------------
	_apply_gravity(delta)

	# -------------------------
	# TRY BUFFERED JUMP (AIR JUMPS USING CHARGES)
	# -------------------------
	if jump_buffer_timer > 0.0 and Global.masks[0] > 0:
		if Global.consume_mask(0, 1):
			# Make air jumps feel snappy while falling (in gravity direction)
			if _is_falling_in_gravity_dir():
				velocity.y = 0.0

			velocity.y = _jump_impulse()
			jump_buffer_timer = 0.0

	# Jump cut (short hop) - only while moving against gravity
	if Input.is_action_just_released("jump") and _is_moving_against_gravity():
		velocity.y *= JUMP_CUT_MULTIPLIER

	# -------------------------
	# HORIZONTAL
	# -------------------------
	_handle_horizontal(delta)

	# -------------------------
	# ABILITIES
	# -------------------------
	_try_start_dash()
	_try_flip()

	move_and_slide()

	_update_facing_from_input()
	_update_animation()


# =================================================
# HELPERS: GRAVITY DIRECTION
# =================================================
func _grav_sign() -> float:
	# +1 = normal gravity (down)
	# -1 = flipped gravity (up)
	return -1.0 if is_flipped else 1.0


func _is_falling_in_gravity_dir() -> bool:
	# Falling means moving in the same direction gravity pulls.
	# Normal: velocity.y > 0
	# Flipped: velocity.y < 0
	return velocity.y * _grav_sign() > 0.0


func _is_moving_against_gravity() -> bool:
	# Moving against gravity (jumping)
	return velocity.y * _grav_sign() < 0.0


func _jump_impulse() -> float:
	# Jump always goes against gravity:
	# Normal: negative
	# Flipped: positive
	return -JUMP_VELOCITY if is_flipped else JUMP_VELOCITY


# =================================================
# MOVEMENT HELPERS
# =================================================
func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return

	var g := _grav_sign()

	if is_gliding and _is_falling_in_gravity_dir():
		# timed glide drain
		glide_time_left -= delta
		if glide_time_left <= 0.0:
			glide_time_left = 0.0
			is_gliding = false

		if is_gliding:
			velocity.y += glide_gravity * delta * g

			# Clamp max fall speed in gravity direction
			var max_fall := glide_fall_speed * g
			if g > 0.0:
				if velocity.y > max_fall:
					velocity.y = max_fall
			else:
				if velocity.y < max_fall:
					velocity.y = max_fall
			return

	# normal gravity
	velocity.y += normal_gravity * delta * g


func _handle_horizontal(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")

	# Your puzzle mechanic: flipped inverts controls
	if is_flipped:
		direction *= -1.0

	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
		last_direction = int(sign(direction))
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


# =================================================
# DASH
# =================================================
func _try_start_dash() -> void:
	if Input.is_action_just_pressed("dash") and not is_dashing and Global.masks[1] > 0:
		if not Global.consume_mask(1, 1):
			return

		is_dashing = true
		dash_timer = DASH_DURATION

		dash_direction = last_direction
		if dash_direction == 0:
			dash_direction = 1

		velocity.x = dash_direction * DASH_SPEED


func _process_dash(delta: float) -> void:
	dash_timer -= delta
	if dash_timer <= 0.0:
		is_dashing = false
		return

	velocity.x = dash_direction * DASH_SPEED


# =================================================
# GLIDE
# =================================================
func _should_glide() -> bool:
	if Global.masks[2] <= 0:
		return false
	if is_on_floor():
		return false
	# only while falling in gravity direction
	if not _is_falling_in_gravity_dir():
		return false
	if glide_time_left <= 0.0:
		return false
	if not Input.is_action_pressed("glide"):
		return false
	return true


# =================================================
# FLIP (PLAYER + GRAVITY + MAP)
# =================================================
func _try_flip() -> void:
	if Input.is_action_just_pressed("flip") and Global.masks[3] > 0:
		if not Global.consume_mask(3, 1):
			return

		is_flipped = not is_flipped
		_apply_flip_physics_visuals_and_map()


func _get_flip_axis_y() -> float:
	if borders == null:
		return world_pivot.global_position.y

	var up := borders.get_node_or_null("Border_up") as Node2D
	var down := borders.get_node_or_null("Border_down") as Node2D
	if up == null or down == null:
		return world_pivot.global_position.y

	return (up.global_position.y + down.global_position.y) * 0.5


func _apply_flip_physics_visuals_and_map() -> void:
	if world_pivot == null:
		push_warning("world_pivot_path not set. Assign WorldPivot in Inspector.")
		return

	# 1) Flip player visually
	sprite.scale.y = -1 if is_flipped else 1

	# 2) Flip floor detection so is_on_floor() still works
	up_direction = Vector2.DOWN if is_flipped else Vector2.UP

	# 3) Flip around center axis (prevents gray screen / teleport)
	var axis_y := _get_flip_axis_y()

	# Flip the entire map
	world_pivot.scale.y = -1 if is_flipped else 1

	# Mirror pivot + player around the same axis so the level stays in place
	world_pivot.global_position.y = axis_y * 2.0 - world_pivot.global_position.y
	global_position.y = axis_y * 2.0 - global_position.y

	# Keep vertical motion consistent
	velocity.y = -velocity.y


# =================================================
# ANIMATION + FACING
# =================================================
func _play_anim(name: String) -> void:
	if anim.current_animation == name:
		return
	anim.play(name)


func _update_animation() -> void:
	if is_dead:
		_play_anim("death")
		return

	if not is_on_floor():
		_play_anim("jump")
		return

	if abs(velocity.x) > 10.0:
		_play_anim("run")
	else:
		_play_anim("idle")


func _update_facing_from_input() -> void:
	var raw_dir := Input.get_axis("move_left", "move_right")
	if raw_dir > 0.0:
		sprite.flip_h = false
	elif raw_dir < 0.0:
		sprite.flip_h = true


func _update_facing_from_velocity() -> void:
	if velocity.x > 0.0:
		sprite.flip_h = false
	elif velocity.x < 0.0:
		sprite.flip_h = true


# =================================================
# DEATH
# =================================================
func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	_play_anim("death")
	get_tree().create_timer(0.9).timeout.connect(_reload_level)


func _reload_level() -> void:
	Global.reset_masks()
	get_tree().reload_current_scene()
