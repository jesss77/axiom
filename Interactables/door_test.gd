extends Area2D

@export_file("*.tscn") var next_scene_path: String
var player_inside := false

func _physics_process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact"):
		if next_scene_path != "":
			get_tree().change_scene_to_file(next_scene_path)
		else:
			push_warning("Door has no next_scene_path assigned!")

func _on_area_entered(_area: Area2D) -> void:
	player_inside = true

func _on_area_exited(_area: Area2D) -> void:
	player_inside = false
