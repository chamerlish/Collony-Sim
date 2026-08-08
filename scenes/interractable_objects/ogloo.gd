extends InteractableObjects

var num_seals_inside: int = 0

func _init():
	callback_action_array = [_sleep]
	

func _sleep():
	num_seals_inside += 1
	if num_seals_inside >= 2:
		print("zzzzz")
