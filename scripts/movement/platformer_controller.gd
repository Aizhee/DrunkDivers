class_name FloatingController
extends CharacterBody2D

@onready var footstep_audio : AudioStreamPlayer2D = $FootstepAudio
@onready var drink_audio : AudioStreamPlayer2D = $DrinkAudio

@export var move_speed: float = clampf(50.0 * (Global.sensitivity/50.0), 30.0, 50.0)
@export var acceleration: float = 1000.0
@export var deceleration: float = 1000.0
@export var hit_box: HitBox
@export var mobile_controls: CanvasLayer  # Reference to your mobile controls

var _can_move : bool = true
var _idle_timer : float = 0.0
var _current_idle_state : int = 0
var input_vector :  Vector2 = Vector2.ZERO
var _last_valid_direction : Vector2 = Vector2.RIGHT
var collapse_played : bool = false
var is_obstructed : bool = false  # New variable to track wall collisions

const IDLE_DURATIONS : Array = [15.0, 2.0]

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var collapse_sfx : AudioStreamPlayer = $CollapseSFX

signal on_move()

func _ready():
	if hit_box:
		hit_box.on_killed.connect(func(): _can_move = false)
	if !mobile_controls:
		mobile_controls = get_tree().get_first_node_in_group("mobile_controls")
	
	sprite.frame_changed.connect(_on_frame_changed)

func _on_frame_changed():
	if sprite.animation == "walk" or sprite.animation == "walk_sober" or sprite.animation == "walk_tipsy" or sprite.animation == "walk_wasted" or sprite.animation == "walk_black_out":
		if sprite.frame == 0 or sprite.frame == 4:
			if footstep_audio:
				# Randomize pitch slightly between 0.95x and 1.05x
				footstep_audio.pitch_scale = randf_range(0.95, 1.05)
				footstep_audio.play()
	elif sprite.animation == "idle_2":
		if sprite.frame == 3:
			if drink_audio:
				drink_audio.pitch_scale = randf_range(0.95, 1.05)
				drink_audio.play()

func _get_input():
	if not _can_move:
		footstep_audio.stop()
		return

	# Get keyboard input
	var keyboard_input = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	).normalized()
	
	# Combine inputs (mobile takes priority)
	input_vector = keyboard_input

func _physics_process(delta):
	_get_input()
	
	var previous_position = global_position
	
	_apply_movement(delta)
	move_and_slide()

	var moved_distance : float = global_position.distance_to(previous_position)
	_update_animation(delta, moved_distance)

func _set_physics_process(enable: bool):
	super.set_physics_process(enable)
	if not enable:
		sprite.stop()
		velocity = Vector2.ZERO
		input_vector = Vector2.ZERO

func _set_process_input(enable: bool):
	super.set_process_input(enable)
	if not enable:
		sprite.stop()
		input_vector = Vector2.ZERO
		
# Add this new function
var blocked_directions = {
	x = false,
	y = false
}

func _update_blocked_directions():
	blocked_directions.x = false
	blocked_directions.y = false
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var normal = collision.get_normal()
		
		# Check if collision is primarily horizontal or vertical
		if abs(normal.x) > abs(normal.y):
			blocked_directions.x = true
		else:
			blocked_directions.y = true

# New function to check if we're colliding with a wall in our movement direction
func _check_wall_collision():
	is_obstructed = false
	
	if input_vector == Vector2.ZERO:
		return
		
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var normal = collision.get_normal()
		
		# Only mark as obstructed if the character is pushing against the wall but not moving
		if normal.dot(-input_vector.normalized()) > 0.5:
			is_obstructed = true
			break

			
func _apply_movement(delta):
	var modified_input = Vector2.ZERO
	
	# Check if we can move at all before proceeding
	if not _can_move:
		velocity = Vector2.ZERO  # Already present - keep this
		input_vector = Vector2.ZERO  # Add explicit input reset
		return
	
	# Only process input if the player is actively pressing movement keys
	if input_vector != Vector2.ZERO:
		var original_input = input_vector.normalized()
		modified_input = original_input
		
		# Check if there's a collision in the direction the player wants to move
		# We'll use this to prevent the drunk effect from moving in directions blocked by walls
		var space_state = get_world_2d().direct_space_state
		var collision_point = global_position + (original_input * 5)  # Check 5 pixels ahead
		var query = PhysicsRayQueryParameters2D.create(global_position, collision_point)
		query.exclude = [self]
		var collision = space_state.intersect_ray(query)
		
		# Only apply drunk effects if not colliding with a wall in that direction
		if collision.is_empty():
			var time_factor = Time.get_ticks_msec() / 1000.0
			match Global.difficulty:
				Global.DifficultyState.BlAckedOut:
					var wobble_strength = 0.6
					var direction_shift = sin(time_factor * 1.5) * wobble_strength
					var speed_reduction = 0.6
					var drift = Vector2(
						sin(time_factor * 0.7) * 0.4,
						cos(time_factor * 0.9) * 0.4
					)
					modified_input = original_input.rotated(direction_shift) + drift
					modified_input = modified_input.normalized() * speed_reduction
				Global.DifficultyState.WastEd:
					var wobble_strength = 0.4
					var direction_shift = sin(time_factor * 1.2) * wobble_strength
					var speed_reduction = 0.8
					var drift = Vector2(
						sin(time_factor * 0.5) * 0.2,
						cos(time_factor * 0.6) * 0.2
					)
					modified_input = original_input.rotated(direction_shift) + drift
					modified_input = modified_input.normalized() * speed_reduction
				Global.DifficultyState.TipSy:
					var wobble_strength = 0.2
					var direction_shift = sin(time_factor * 1.0) * wobble_strength
					var drift = Vector2(
						sin(time_factor * 0.3) * 0.1,
						cos(time_factor * 0.4) * 0.1
					)
					modified_input = original_input.rotated(direction_shift) + drift
					modified_input = modified_input.normalized() * 0.95
				Global.DifficultyState.Sober:
					modified_input = original_input
		else:
			# If there's a collision, use just the original input without drunk effects
			# This allows the player to slide along walls rather than getting stuck
			modified_input = original_input
			# Optionally, remove the component of movement in the collision direction
			var normal = collision.normal
			if normal != Vector2.ZERO:
				# Project the movement onto the wall's surface to allow sliding
				var dot_product = modified_input.dot(normal)
				if dot_product < 0:
					modified_input = modified_input - normal * dot_product
			
	else:
		modified_input = Vector2.ZERO
	
	var target_velocity = modified_input * move_speed
	var is_trying_to_move = modified_input != Vector2.ZERO
	
	if is_trying_to_move:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
		if input_vector.x != 0:
			_last_valid_direction.x = input_vector.x
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)

func _update_animation(delta, moved_distance):
	var wants_to_move = input_vector != Vector2.ZERO
	var should_walk =  moved_distance > 0.05 and wants_to_move
	
	if not _can_move:
		if Global.difficulty == Global.DifficultyState.Sober:
			sprite.play("idle_sober")
		elif Global.difficulty == Global.DifficultyState.WastEd:
			sprite.play("idle_wasted")
		elif Global.difficulty == Global.DifficultyState.BlAckedOut:
			sprite.play("idle_black_out")
		else:
			sprite.play("idle")
			
		if footstep_audio.playing:
			footstep_audio.stop()
		return
	
	if not should_walk:
		_handle_idle_animation(delta)
		if footstep_audio.playing:
			footstep_audio.stop()
	else:
		if Global.difficulty == Global.DifficultyState.Sober:
			sprite.play("walk_sober")
		elif Global.difficulty == Global.DifficultyState.WastEd:
			sprite.play("walk_wasted")
		elif Global.difficulty == Global.DifficultyState.BlAckedOut:
			sprite.play("walk_black_out")
		else:
			sprite.play("walk_tipsy")
		
		if input_vector.x != 0:
			sprite.flip_h = input_vector.x < 0
			_last_valid_direction.x = input_vector.x
		_idle_timer = 0.0
		_current_idle_state = 0
		on_move.emit()

		# Play footsteps if not already playing
		if not footstep_audio.playing:
			footstep_audio.play()

func _handle_idle_animation(delta):
	_idle_timer += delta

	if _idle_timer >= IDLE_DURATIONS[_current_idle_state]:
		_idle_timer = 0.0
		_current_idle_state = (_current_idle_state + 1) % IDLE_DURATIONS.size()
		
	var idle_animation
	
	# Only play "idle_2" if not in Sober mode and not on the first state
	if Global.difficulty == Global.DifficultyState.Sober or _current_idle_state == 0:
		if Global.difficulty == Global.DifficultyState.Sober:
			idle_animation = "idle_sober"
		else:
			if Global.difficulty == Global.DifficultyState.WastEd:
				idle_animation = "idle_wasted"
			elif Global.difficulty == Global.DifficultyState.BlAckedOut:
				idle_animation = "idle_black_out"
			else:
				idle_animation = "idle"
	else:
		idle_animation = "idle_2"
		
	if Global.win_status < 0:
		idle_animation = "death"
		if not collapse_played:
			collapse_sfx.play()
			collapse_played = true
	
	if sprite.animation != idle_animation:
		sprite.play(idle_animation)
