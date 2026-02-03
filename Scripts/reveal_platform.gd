extends StaticBody2D

func set_active(active: bool) -> void:
	visible = active
	$CollisionShape2D.disabled = not active
