extends Area2D

@export var mask_id: int = 0
@export var clamp_to_one: bool = true
@export var pickup_amount: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	# Only react to the player body
	if body is CharacterBody2D:
		Global.add_mask(mask_id, pickup_amount, clamp_to_one)
		queue_free()
	
