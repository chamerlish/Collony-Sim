extends Camera2D

var is_dragging: bool

var zoom_level: float = 1

var zoom_speed = 0.1

var min_zoom: float = 0.5
var max_zoom: float = 2.0

# to make it go back to the previous state whatever that was hovering or idle before moving
var pre_drag_state: Cursor.MouseState

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and is_dragging:
		global_position -= event.relative * 1/zoom_level
	
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_RIGHT:
				if event.is_pressed():
					pre_drag_state = Cursor.current_state
					Cursor.current_state = Cursor.MouseState.DRAGGING
					is_dragging = true
				else: 
					Cursor.current_state = pre_drag_state
					is_dragging = false

			MOUSE_BUTTON_WHEEL_UP:
				zoom_level += zoom_speed
				zoom_level = clamp(zoom_level, min_zoom, max_zoom)

			MOUSE_BUTTON_WHEEL_DOWN:
				zoom_level -= zoom_speed
				zoom_level = clamp(zoom_level, min_zoom, max_zoom)
			
		zoom = zoom_level * Vector2.ONE 
