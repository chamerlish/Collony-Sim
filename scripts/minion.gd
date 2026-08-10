extends CharacterBody2D

class_name Minion

enum CharacterState{
	IDLE,
	WALKING,
	INTERACTING,
}

# this is to compare it with the interactable objects available field of actions enum
var interaction_action_index: int 

const MAX_SPEED: float = 200
const SPEED_DIVIDER: float = 2
const STARTING_SPEED: float = 20

const DEFAULT_SPRITE_SIZE = Vector2.ONE

const SIZE_SUM = DEFAULT_SPRITE_SIZE.x + DEFAULT_SPRITE_SIZE.y
const BOUNCE_PARAM = 0.1

var current_state: CharacterState: 
	set(new_state):
		if current_state == CharacterState.INTERACTING:
			current_interacting_object.exit(self)
			current_interacting_object = null
		current_state = new_state
var target_position: Vector2
var target_speed: float
var current_speed: float
var current_interacting_object: InteractableObjects

var selected: bool = false:
	set(new_selected):
		
		if selected != new_selected:
			_bounce()
		if new_selected:
			target_speed = MAX_SPEED / SPEED_DIVIDER
			selection_outline.show()
			Cursor.current_state = Cursor.MouseState.HOVER
		else: 
			target_speed = MAX_SPEED
			selection_outline.hide()
			Cursor.current_state = Cursor.MouseState.IDLE
		selected = new_selected
		
@onready var sprite: Sprite2D = $SpriteBundle/Sprite2D
@onready var selection_outline: Sprite2D = $SpriteBundle/SelectionOutline
@onready var sprite_bundle: Node2D = $SpriteBundle

@onready var squish_sfx: AudioStreamPlayer2D = $SquishSFX

func _play_squish_sfx():
	squish_sfx.pitch_scale = randf_range(0.8, 1.2)
	squish_sfx.volume_db = randf_range(-1, 1)
	squish_sfx.play()

func _bounce():
	var x_scale = randf_range(BOUNCE_PARAM, SIZE_SUM - BOUNCE_PARAM)
	sprite_bundle.scale = Vector2(x_scale, SIZE_SUM - x_scale)
	_play_squish_sfx()
	

func _handle_idle():
	current_speed = STARTING_SPEED

func _handle_walking():
	var distance = global_position.distance_to(target_position)
	var direction = global_position.direction_to(target_position)
	
	if distance < 5:
		velocity = Vector2.ZERO
		current_state = CharacterState.IDLE
	else:
		var desired_speed = target_speed
		if distance < 100:
			desired_speed = target_speed * (distance / 100)
			desired_speed = max(STARTING_SPEED, desired_speed)
			
		current_speed = lerp(current_speed, desired_speed, 0.1)
		velocity = direction * current_speed
		
		sprite.flip_h = bool(clamp(velocity.x, 0, 1))
		
		
		selection_outline.flip_h = bool(clamp(velocity.x, 0, 1))
		for i in get_slide_collision_count():
			var interactable_colider = get_slide_collision(i).get_collider() as InteractableObjects
			if interactable_colider and interactable_colider != current_interacting_object:
				current_interacting_object = interactable_colider
				interactable_colider.interact(interaction_action_index, self)
				current_state = CharacterState.INTERACTING

func state_machine() -> void:
	match current_state:
		CharacterState.IDLE:
			_handle_idle()
		CharacterState.WALKING:
			_handle_walking()
				
			queue_redraw()
			
func _draw() -> void:
	if current_state != CharacterState.WALKING:
		return
	draw_line(Vector2.ZERO, to_local(target_position), Color.WHITE, 3.0)

func _process(delta: float) -> void:
	state_machine()
	move_and_slide()
	reset_sprite_size(delta)
	
func reset_sprite_size(delta: float):
	sprite_bundle.scale = sprite_bundle.scale.lerp(DEFAULT_SPRITE_SIZE, delta * 10)

func is_in_selection_box(top_left: Vector2, bottom_right: Vector2) -> bool:
	return (global_position.x > top_left.x and global_position.y > top_left.y) and (global_position.x < bottom_right.x and global_position.y < bottom_right.y)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var mouse_position = get_global_mouse_position()
			
				if mouse_position.distance_to(global_position) < 25:
					selected = !selected
					return
					
				if selected:
					target_position = mouse_position
					current_state = CharacterState.WALKING
					selected = false
