extends Node2D


func _on_area_2d_3_area_entered(area: Area2D) -> void:
	$Door.visible=true
