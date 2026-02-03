extends Area2D

func _ready() -> void:
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.has_method("die"):
		body.die()
	else:
		get_tree().reload_current_scene()
