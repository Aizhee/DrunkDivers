# Global.gd (Autoload Singleton)
extends Node

var last_delta: float = 0.0

# Add this to enable processing
func _init():
	set_process(true)
	
enum CharacterState {
	DEFAULT,
	SOBER,
	DRUNK,
	ANXIOUS,
	SPOOK
}

enum DifficultyState {
	Sober,
	TipSy,
	WastEd,
	BlAckedOut
}

# Difficulty variable that uses the enum
var difficulty: DifficultyState = DifficultyState.TipSy:
	set(value):
		# Only update if the value actually changed
		if difficulty != value:
			difficulty = value
			
			if difficulty == DifficultyState.Sober:
				character_state = CharacterState.SOBER
				total_item_count = 3
			elif difficulty == DifficultyState.TipSy:
				character_state = CharacterState.DEFAULT
				total_item_count = 5
			elif difficulty == DifficultyState.WastEd:
				character_state = CharacterState.DRUNK
				total_item_count = 6
			else:
				character_state = CharacterState.DRUNK
				total_item_count = 8
			difficulty_changed.emit(difficulty)
			
# Sober – Easy Mode (You're in full control... for now.)
# Tipsy – Normal Mode (Steady... kind of.)
# Buzzed – Hard Mode (Things are getting wobbly.)
# Wasted – Very Hard Mode (You’re seeing double, good luck!)
# Blacked Out – Nightmare Mode (You have no idea where you are, and neither does your sonar.)
var total_item_count : int = 5:
	set(value):
		total_item_count = value
		
#the win status
var win_status : int = 0:
	set(value):
		win_status = value
		
#the rate oxygen levels degrade
var oxygen_rate : float = 0.0:
	set(value):
		oxygen_rate = value
		
#the rate sanity levels degrade
var sanity_rate : float = 0.0:
	set(value):
		sanity_rate = value

# Ship State
var max_speed : float = 0.0:
	set(value):
		var old_max = max_speed
		max_speed = max(value, 10.0)  # Minimum speed of 10 when engine is on
		if engine_on:
			# Maintain throttle position when max speed changes
			var throttle_position = target_speed / old_max if old_max > 0 else 0.0
			target_speed = throttle_position * max_speed
		ship_state_changed.emit("max_speed", max_speed)

var current_speed : float = 0.0:
	set(value):
		current_speed = clamp(value, 0.0, max_speed) 
		ship_state_changed.emit("current_speed", current_speed)

var target_speed : float = 0.0:
	set(value):
		var new_target = clamp(value, 0.0, max_speed)
		if new_target != target_speed:
			target_speed = new_target
			ship_state_changed.emit("target_speed", target_speed)

var speed_change_rate : float = 15.0  # Faster acceleration

var engine_on : bool = false:
	set(value):
		if engine_on == value:
			return
		engine_on = value
		if engine_on:
			# When turning on, set initial values
			if max_speed < 10.0:
				max_speed = 20.0  # Default starting speed
			target_speed = max_speed  # Start ramping to max speed
		else:
			# When turning off, immediately stop
			target_speed = 0.0
		ship_state_changed.emit("engine_on", engine_on)
		
var character_state: CharacterState = CharacterState.DEFAULT:
	set(value):
		character_state = value
		crew_status_changed.emit("character_state", value)
		
var current_rotation : float = 0.0:
	set(value):
		current_rotation = fposmod(value, 360.0)  # fposmod ensures positive 0-360 wraparound
		navigation_changed.emit("current_rotation", current_rotation)

# Navigation
var coordinates : Vector3 = Vector3(0, 0, 0):
	set(value):
		coordinates = value
		navigation_changed.emit("coordinates", coordinates)

# Crew Status
var sanity : float = 100.0:
	set(value):
		sanity = clamp(value, 0.0, 100.0)
		crew_status_changed.emit("sanity", sanity)
		if sanity < 60 and character_state != CharacterState.ANXIOUS:
			character_state = CharacterState.SPOOK
			if sanity < 40:
				character_state = CharacterState.ANXIOUS
		if sanity == 0 and oxygen !=0:
			win_status = -1

var oxygen : float = 100.0:
	set(value):
		oxygen = clamp(value, 0.0, 100.0)
		crew_status_changed.emit("oxygen", oxygen)
		if oxygen < 20:
			character_state = CharacterState.ANXIOUS
		if oxygen == 0 and sanity != 0:
			win_status = -2
			

# Systems
var sensitivity : float = 100:
	set(value):
		sensitivity = clamp(value, 0, 100)
		systems_changed.emit("sensitivity", sensitivity)

# Signals
signal ship_state_changed(property, value)
signal navigation_changed(property, value)
signal crew_status_changed(property, value)
signal systems_changed(property, value)
signal difficulty_changed(new_difficulty: DifficultyState)

# Save/Load System
func save_game():
	var save_data = {
		"max_speed": max_speed,
		"engine_on": engine_on,
		"coordinates": {"x": coordinates.x, "y": coordinates.y, "z": coordinates.z},
		"sanity": sanity,
		"oxygen": oxygen,
		"sensitivity": sensitivity,
	}
	return save_data

func load_game(save_data: Dictionary):
	max_speed = save_data.get("max_speed", 0)
	engine_on = save_data.get("engine_on", false)
	var coords = save_data.get("coordinates", {"x": 0, "y": 0})
	coordinates = Vector3(coords.x, coords.y, coords.z)
	sanity = save_data.get("sanity", 100.0)
	oxygen = save_data.get("oxygen", 100.0)
	sensitivity = save_data.get("sensitivity", 100)

# Helper Functions
static func increase_speed(amount: float = 1.0):
	if Global.engine_on:
		Global.target_speed = min(Global.target_speed + amount, Global.max_speed)

static func decrease_speed(amount: float = 1.0):
	if Global.engine_on:
		Global.target_speed = max(Global.target_speed - amount, 0.0)

static func toggle_engine():
	Global.engine_on = !Global.engine_on

func adjust_rotation(amount: float):
	@warning_ignore("integer_division")
	Global.current_rotation += amount * (Global.max_speed/100) * (clamp(Global.sensitivity/50, 50, 100)/50)

static func adjust_speed(amount: float):
	if Global.engine_on:
		Global.target_speed = clamp(Global.target_speed + amount, 0.0, Global.max_speed)

static func adjust_throttle(percentage: float):
	if Global.engine_on:
		Global.target_speed = Global.max_speed * percentage
		
func move_direction(local_direction: Vector3):
	# Calculate rotation around Y axis (yaw)
	var yaw = deg_to_rad(Global.current_rotation)
	
	# Create proper 3D basis vectors
	var forward = Vector3(
		sin(yaw),  # X component
		0,         # Y component (submarine typically stays level)
		cos(yaw)   # Z component
	).normalized()
	
	var right = Vector3(
		forward.z,  # Perpendicular to forward in XZ plane
		0,
		-forward.x
	).normalized()
	
	var up = Vector3.UP  # Submarine depth control
	
	# Combine movement components
	var world_movement = Vector3.ZERO
	world_movement += right * local_direction.x    # Left/Right
	world_movement += forward * local_direction.y  # Forward/Backward
	world_movement += up * local_direction.z       # Up/Down
	
	# Apply movement
	if world_movement.length() > 0:
		# Scale by speed and frame time
		@warning_ignore("integer_division")
		world_movement = world_movement.normalized() * ((Global.current_speed/5) * (clamp(Global.sensitivity/50, 50, 100)/50)) * Global.last_delta
		Global.coordinates += Vector3(world_movement.x, world_movement.y, world_movement.z)

func _process(delta):
	last_delta = delta
	current_speed = move_toward(current_speed, target_speed, speed_change_rate * delta)

# Reset Game State
func reset():
	difficulty = DifficultyState.TipSy
	max_speed = 0.0
	current_speed = 0.0
	target_speed = 0.0
	engine_on = false
	current_rotation = 0.0
	coordinates = Vector3(0, 0, 0)
	sanity = 100.0
	oxygen = 100.0
	character_state = CharacterState.DEFAULT
	oxygen_rate = 0.0
	sanity_rate = 0.0
	win_status = 0
