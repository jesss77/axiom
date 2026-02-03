extends Control

func _physics_process(delta: float) -> void:
	$CanvasLayer/jump.text= str(Global.masks[0])
	$CanvasLayer/dash.text= str(Global.masks[1])
	$CanvasLayer/glide.text= str(Global.masks[2])
	$CanvasLayer/flip.text= str(Global.masks[3])
