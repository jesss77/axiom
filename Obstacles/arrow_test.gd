extends Area2D

@export var speed: float = 700.0
@export var life_time: float = 3.0

const PLAYER_HURTBOX_LAYER: int = 2

var dir: Vector2

func set_direction(new_dir: Vector2) -> void:
	dir = new_dir.normalized()
	rotation = dir.angle()

func _ready() -> void:
	# Connect ONLY in code (don't also connect in editor)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)

	get_tree().create_timer(life_time).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	if dir==Vector2.RIGHT:
		$Sprite2D.flip_h=true
	global_position += dir * speed * delta

func _on_area_entered(area: Area2D) -> void:
	get_tree().call_deferred("reload_current_scene")
