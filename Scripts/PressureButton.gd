extends Area2D

@export var level_manager_path: NodePath
var pressed := false

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if pressed:
		return

	# dumb check: the box trigger must be named exactly "BoxArea"
	if area.name != "BoxArea":
		return

	pressed = true
	get_node(level_manager_path).on_button_pressed()
