extends StaticBody2D
class_name InteractableObjects

@export var object_name: StringName

@export var available_actions: Array[ObjectInteraction]

# for each available action it should have its callable on the list ordered
# e.g. available_actions and callable_action_array = [chop_wood_function, burn tree_function] 
var callback_action_array: Array[Callable]

# so this is the default action that triggers when u just walk in the object
# (-1 meaning it doesnt have no default action)
@export var default_interaction_index: int = -1

func interact(interation_index, iterator: Minion = null) -> void:
	var inter_func: Callable = callback_action_array[interation_index]
	if inter_func.get_argument_count() == 0:
		inter_func.call()
	else:
		inter_func.call(iterator)

func exit(iterator: Minion = null) -> void:
	return
