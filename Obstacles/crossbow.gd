extends CharacterBody2D

enum ShootDirection { RIGHT, LEFT }

@export var arrow_scene: PackedScene
@export var shots_per_second: float = 1.0
@export var shoot_direction: ShootDirection = ShootDirection.RIGHT
@export var spawn_push: float = 16.0

@onready var muzzle: Marker2D = $Muzzle
@onready var shoot_timer: Timer = $ShootTimer

func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	move_and_slide()

func _get_dir() -> Vector2:
	if shoot_direction == ShootDirection.LEFT:
		return Vector2.LEFT
	return Vector2.RIGHT

func _shoot() -> void:
	if arrow_scene == null:
		return

	var arrow := arrow_scene.instantiate()
	get_parent().add_child(arrow)

	var dir := _get_dir()

	# Spawn slightly in front so it doesn't overlap anything
	arrow.global_position = muzzle.global_position + dir * spawn_push

	if arrow.has_method("set_direction"):
		arrow.call("set_direction", dir)
	$AnimationPlayer.play("idle")


func _on_timer_timeout() -> void:
	$AnimationPlayer.play("arrow")
