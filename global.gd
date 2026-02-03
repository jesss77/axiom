extends Node

# [0]=Jump, [1]=Dash, [2]=Glide, [3]=Flip
var masks := [0, 0, 0, 0]

func reset_masks() -> void:
	masks = [0, 0, 0, 0]

func add_mask(mask_id: int, amount: int = 1) -> void:
	if mask_id < 0 or mask_id >= masks.size():
		return
	masks[mask_id] += amount

func consume_mask(mask_id: int, amount: int = 1) -> bool:
	# Returns true if consumed, false if not enough
	if mask_id < 0 or mask_id >= masks.size():
		return false
	if masks[mask_id] < amount:
		return false
	masks[mask_id] -= amount
	return true
