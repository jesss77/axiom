extends Area2D

func _on_area_entered(area: Area2D) -> void:
	get_tree().call_deferred("reload_current_scene")
