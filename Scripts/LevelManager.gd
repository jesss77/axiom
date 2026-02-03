extends Node

@export var starting_masks: Array[int] = [0, 0, 0, 0]
@export var platform_to_activate: NodePath

var _platform: Node = null
var _button_done := false

func _ready() -> void:
	while starting_masks.size() < 4:
		starting_masks.append(0)
	if starting_masks.size() > 4:
		starting_masks.resize(4)

	Global.masks[0] = starting_masks[0]
	Global.masks[1] = starting_masks[1]
	Global.masks[2] = starting_masks[2]
	Global.masks[3] = starting_masks[3]

	print("Level start masks:", Global.masks)

	# platform starts disabled
	if platform_to_activate != NodePath():
		_platform = get_node(platform_to_activate)
		_set_platform_active(false)

func button_pressed() -> void:
	if _button_done:
		return
	_button_done = true
	print("BUTTON PRESSED -> PLATFORM ON")
	_set_platform_active(true)

func _set_platform_active(active: bool) -> void:
	if _platform == null:
		return

	if _platform is CanvasItem:
		(_platform as CanvasItem).visible = active

	var col := _platform.get_node_or_null("CollisionShape2D")
	if col != null and col is CollisionShape2D:
		(col as CollisionShape2D).disabled = not active
