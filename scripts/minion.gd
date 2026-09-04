class_name Minion extends Entity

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
		if current_state == CharacterState.INTERACTING and current_interacting_object:
			# TODO: trigger exit signal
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

func _play_squish_sfx() -> void:
	squish_sfx.pitch_scale = randf_range(0.8, 1.2)
	squish_sfx.volume_db = randf_range(-1, 1)
	squish_sfx.play()

func _bounce() -> void:
	var x_scale = randf_range(BOUNCE_PARAM, SIZE_SUM - BOUNCE_PARAM)
	sprite_bundle.scale = Vector2(x_scale, SIZE_SUM - x_scale)
	_play_squish_sfx()

func _handle_idle() -> void:
	current_speed = STARTING_SPEED

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"): 
		EventHandler.entity_hp_altered.emit(self, self, -2)
		print("he")


func _handle_walking() -> void:
	var distance: float = global_position.distance_to(navigation_agent.target_position)
	#var direction = global_position.direction_to(target_position)
	var next_path_position: Vector2 = navigation_agent.get_next_path_position()
	var direction: Vector2 = to_local(next_path_position).normalized()
	
	#if distance < 5:
	#	velocity = Vector2.ZERO
	#	current_state = CharacterState.IDLE
	if navigation_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		current_state = CharacterState.IDLE
		return
	else:
		var desired_speed = target_speed
		if distance < 100:
			desired_speed = target_speed * (distance / 100)
			desired_speed = max(STARTING_SPEED, desired_speed)
			
		current_speed = lerp(current_speed, desired_speed, 0.1)
		velocity = direction * current_speed
		
		var is_sprite_flipped: bool = velocity.x > 0
		sprite.flip_h = is_sprite_flipped
		selection_outline.flip_h = is_sprite_flipped
		
		for i in get_slide_collision_count():
			var interactable_colider = get_slide_collision(i).get_collider() as InteractableObjects
			if interactable_colider and interactable_colider != current_interacting_object:
				current_interacting_object = interactable_colider
				#interactable_colider.interact(interaction_action_index, self)
				current_state = CharacterState.INTERACTING

func state_machine() -> void:
	match current_state:
		CharacterState.IDLE:
			_handle_idle()
		CharacterState.WALKING:
			_handle_walking()
			
			#queue_redraw()

func _actor_setup(target: Vector2):
	navigation_agent.target_position = target
	trajectory_line.clear()

func _process(delta: float) -> void:
	state_machine()
	move_and_slide()
	reset_sprite_size(delta)
	trajectory_node.points = draw_nav_trajectory(navigation_agent)

@onready var trajectory_node: Line2D = get_node("NavigationLinePreset").duplicate()
var trajectory_line: PackedVector2Array


var mouse_hover: bool = false
@onready var interaction_zone: Area2D = $InteractionZone

func _ready() -> void:
	get_tree().current_scene.add_child.call_deferred(trajectory_node)
	interaction_zone.mouse_entered.connect(func(): mouse_hover = true)
	interaction_zone.mouse_exited.connect(func(): mouse_hover = false)
	_connect_signal()
	
func draw_nav_trajectory(nav_agent: NavigationAgent2D) -> PackedVector2Array:
	if trajectory_line.is_empty():
		trajectory_line = get_round_path(nav_agent.get_current_navigation_path())

	if trajectory_line.size() <= 1:
		return []
	
	
	if global_position.distance_to(trajectory_line[1]) <= 30.0:
		trajectory_line.remove_at(0)
	
	
	trajectory_line.set(0, global_position)
	return trajectory_line

func get_round_path(path: PackedVector2Array) -> PackedVector2Array:
	var return_path: PackedVector2Array 
	var round_distance: float = 20.0

	if path.size() <= 2:
		return path

	return_path.append(path[0])

	for i: int in range(1, path.size() - 1):
		var previous: Vector2 = path[i - 1]
		var current: Vector2 = path[i]
		var next: Vector2 = path[i + 1]

		var direction_to_corner: Vector2 = previous.direction_to(current)
		var direction_from_corner: Vector2 = current.direction_to(next)

		var before_corner: Vector2 = current - direction_to_corner * round_distance
		var after_corner: Vector2 = current + direction_from_corner * round_distance

		return_path.append(before_corner)
		return_path.append(after_corner)

	return_path.append(path[path.size() - 1])

	return return_path

func reset_sprite_size(delta: float) -> void:
	sprite_bundle.scale = sprite_bundle.scale.lerp(DEFAULT_SPRITE_SIZE, delta * 10)

func is_in_selection_box(top_left: Vector2, bottom_right: Vector2) -> bool:
	return (global_position.x > top_left.x and global_position.y > top_left.y) and (global_position.x < bottom_right.x and global_position.y < bottom_right.y)

@onready var minion_selector: MinionSelector = %MinionSelector

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if mouse_hover:
					selected = !selected
					return
			else:
				if selected or not minion_selector.is_selecting:
					return

func set_target_start_walking(assigned_position: Vector2):
	if mouse_hover:
		return
	target_position = assigned_position
	_actor_setup.call_deferred(assigned_position)
	current_state = CharacterState.WALKING
	selected = false

var target_interactable_object: InteractableObjects

func _on_interaction_zone_body_entered(body: Node2D) -> void:
	if body == target_interactable_object:
		current_interacting_object = body as InteractableObjects
		#interactable_colider.interact(interaction_action_index, self)
		current_state = CharacterState.INTERACTING
