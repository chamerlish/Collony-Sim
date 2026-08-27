extends Control
class_name MinionSelector

var start_pos: Vector2
var end_pos: Vector2
var top_left: Vector2
var bottom_right: Vector2
var box_size: Vector2

var is_shift_selecting: bool

var is_holding: bool # this is for click hold
var is_selecting: bool # this will turn true only when u are holding and moving your mouse

var current_selection: Array[Minion]
var selectables: Array[Minion]

func get_group_selectable() -> void:
	selectables.clear()
	for selectable_node in get_tree().get_nodes_in_group("selectables"):
		if selectable_node is Minion:
			selectables.append(selectable_node)

func update_selection() -> void:
	for minion: Minion in selectables:
		if minion.is_in_selection_box(top_left, bottom_right):
			minion.selected = true
			if minion not in current_selection:
				current_selection.append(minion)
		else:
			if !is_shift_selecting and minion in current_selection:
				 # the lader condition is to not uncheck old selected
				current_selection.erase(minion)
				minion.selected = false

func _update_end_selection():
	end_pos = get_local_mouse_position()

	top_left = Vector2(
		min(start_pos.x, end_pos.x),
		min(start_pos.y, end_pos.y)
	)

	bottom_right = Vector2(
		max(end_pos.x, start_pos.x),
		max(end_pos.y, start_pos.y)
	)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_pos = get_local_mouse_position()
				if Input.is_action_pressed("shift_select"):
					is_shift_selecting = true
				is_holding = true
			else:
				if not is_selecting:
					for minion: Minion in selectables:
						if minion.selected:
							minion.set_target_start_walking(get_global_mouse_position())
				is_holding = false
				is_selecting = false
				is_shift_selecting = false
				queue_redraw()

		elif is_holding and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			is_selecting = true
			_update_end_selection()

			box_size = abs(end_pos - start_pos)
			update_selection()
			queue_redraw()

	elif event is InputEventMouseMotion and is_holding:
		_update_end_selection()

		if bottom_right.distance_to(top_left) > 25:
			is_selecting = true
			box_size = abs(end_pos - start_pos)
			update_selection()
			queue_redraw()
			
func _draw() -> void:
	if !is_selecting:
		return
		
	draw_rect(Rect2(top_left, box_size), Color(0.0, 0.0, 0.0, 0.19), true)
	draw_rect(Rect2(top_left, box_size), Color(Color.WHITE, 0.9), false, 2.0)

func _ready() -> void:
	get_group_selectable()
