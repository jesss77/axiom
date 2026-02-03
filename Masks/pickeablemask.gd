extends Area2D

# 0 jump, 1 dash, 2 glide, 3 flip
@export var mask_id: int = 0
@export var pickup_amount: int = 1

func _ready() -> void:
	monitoring = true
	monitorable = true
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body is CharacterBody2D:
		Global.add_mask(mask_id, pickup_amount)
		print("Picked mask", mask_id, "x", pickup_amount, " -> ", Global.masks)
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	pass # Replace with function body.
