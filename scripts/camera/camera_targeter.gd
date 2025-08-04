class_name CameraTargeter extends Node
## Affected camera. Will attempt to find a camera if none is provided
@export var camera : Camera2D
## Camera zoom lerp speed
@export_range(0.0, 1.0, 0.01) var zoom_speed = 0.25  
## Camera position lerp speed
@export_range(0.0, 1.0, 0.01) var position_smoothing_speed = 0.1
## Camera won't zoom farther than this
@export var min_zoom : float = 0.5
## Camera won't zoom closer than this
@export var max_zoom : float = 1.0
## Include some buffer area around targets
@export var margin = Vector2(100, 100)  
## Enable drunk camera effects (connects to Global.difficulty)
@export var enable_drunk_effects : bool = true
@export var targets : Array[NodePath] = []


var _screen_size : Vector2
## Tracking variables for drunk camera effects
var _drunk_time_offset : float = 0.0
var _base_rotation : float = 0.0  # Store original camera rotation
var _base_zoom : Vector2 = Vector2.ONE  # Store base zoom level

func _ready():
	if not camera:
		camera = ScriptUtilities.find_child(get_tree().root, "Camera2D") if Engine.is_editor_hint() else get_viewport().get_camera_2d()
	camera.position_smoothing_enabled = false
	_screen_size = camera.get_viewport_rect().size
	
	# Store original camera settings
	if camera:
		_base_rotation = camera.rotation
		_base_zoom = camera.zoom
		
	# Add some randomness to the drunk effect timing
	_drunk_time_offset = randf() * 10.0

func _physics_process(delta):
	if targets != null and !len(targets):
		return
	
	# Keep the camera centered between the targets
	var target := get_target_point()
	var target_dir := target - camera.position
	
	# Apply drunk position offset if enabled
	if enable_drunk_effects and camera:
		apply_drunk_position_offset(target_dir)
	else:
		camera.position = Tween.interpolate_value(
			camera.position, 
			target_dir, 
			position_smoothing_speed, 
			1.0, 
			Tween.TRANS_LINEAR, 
			Tween.EASE_IN_OUT)
	
	# Update zoom and apply drunk effects
	update_camera_zoom()
	
	# Apply drunk rotation if enabled
	if enable_drunk_effects and camera:
		apply_drunk_rotation(delta)

func apply_drunk_position_offset(target_dir):
	# Get current time for wobble effect
	var time_factor = (Time.get_ticks_msec() / 1000.0) + _drunk_time_offset
	var drunk_offset = Vector2.ZERO
	var effective_smoothing = position_smoothing_speed
	
	# Apply effects based on Global.difficulty
	match Global.difficulty:
		Global.DifficultyState.BlAckedOut:
			# Strong wobble and reduced responsiveness
			drunk_offset.x = sin(time_factor * 1.8) * 5.0 + cos(time_factor * 0.9) * 5.0
			drunk_offset.y = cos(time_factor * 1.5) * 5.0 + sin(time_factor * 0.7) * 5.0
			effective_smoothing *= 0.4  # Much slower response
			
		Global.DifficultyState.WastEd:
			# Moderate wobble
			drunk_offset.x = sin(time_factor * 1.5) * 2.0 + cos(time_factor * 0.7) * 2.0
			drunk_offset.y = cos(time_factor * 1.2) * 2.0 + sin(time_factor * 0.5) * 2.0
			effective_smoothing *= 0.6  # Slower response
			
		Global.DifficultyState.TipSy:
			# Slight wobble
			drunk_offset.x = sin(time_factor * 1.2) * 1.0 + cos(time_factor * 0.5) * 1.0
			drunk_offset.y = cos(time_factor * 1.0) * 1.0 + sin(time_factor * 0.3) * 1.0
			effective_smoothing *= 0.8  # Slightly slower response
			
		Global.DifficultyState.Sober:
			# No wobble
			pass
	
	# Apply the drunk offset to the target direction
	var modified_target_dir = target_dir + drunk_offset
	
	# Apply smoothed movement with adjusted smoothing speed
	camera.position = Tween.interpolate_value(
		camera.position, 
		modified_target_dir, 
		effective_smoothing, 
		1.0, 
		Tween.TRANS_LINEAR, 
		Tween.EASE_IN_OUT)

func apply_drunk_rotation(delta):
	# Get current time for rotation effect
	var time_factor = (Time.get_ticks_msec() / 1000.0) + _drunk_time_offset
	var target_rotation = _base_rotation
	var rotation_speed = 5.0 * delta
	
	# Apply rotation based on Global.difficulty
	match Global.difficulty:
		Global.DifficultyState.BlAckedOut:
			# Strong rotation
			target_rotation += sin(time_factor * 0.8) * 0.08 + cos(time_factor * 0.4) * 0.06
			rotation_speed = 3.0 * delta  # Slower rotation response
			
		Global.DifficultyState.WastEd:
			# Moderate rotation
			target_rotation += sin(time_factor * 0.6) * 0.05 + cos(time_factor * 0.3) * 0.04
			rotation_speed = 4.0 * delta
			
		Global.DifficultyState.TipSy:
			# Slight rotation
			target_rotation += sin(time_factor * 0.5) * 0.02 + cos(time_factor * 0.25) * 0.015
			rotation_speed = 4.5 * delta
			
		Global.DifficultyState.Sober:
			# No rotation, but smoothly return to base rotation if needed
			rotation_speed = 5.0 * delta
	
	# Smoothly interpolate to target rotation
	camera.rotation = lerp_angle(camera.rotation, target_rotation, rotation_speed)

func add_target(t):
	if not t in targets:
		targets.append(t)

func remove_target(t):
	if t in targets:
		targets.erase(t)

func get_target_point() -> Vector2:
	var p = Vector2.ZERO
	for target in targets:
		var t = get_node(target)
		if t == null:
			continue
		p += t.position
	p /= targets.size()
	return p

func update_camera_zoom():
	# Find the zoom that will contain all targets
	var r = Rect2(camera.position, Vector2.ONE)
	for target in targets:
		var t = get_node(target)
		if t == null:
			continue
		r = r.expand(t.position)
	r = r.grow_individual(margin.x, margin.y, margin.x, margin.y)
	
	var z
	var aspect_ratio = _screen_size.x / _screen_size.y
	if r.size.x > r.size.y * aspect_ratio:
		z = clamp(_screen_size.x / r.size.x, min_zoom, max_zoom)
	else:
		z = clamp(_screen_size.y / r.size.y, min_zoom, max_zoom)
	
	var target_zoom = Vector2.ONE * z
	
	# Apply drunk zoom effect if enabled
	if enable_drunk_effects:
		var time_factor = (Time.get_ticks_msec() / 1000.0) + _drunk_time_offset
		var zoom_factor = 1.0
		var effective_zoom_speed = zoom_speed
		
		match Global.difficulty:
			Global.DifficultyState.BlAckedOut:
				# Strong "focus" issues - pulsing zoom
				zoom_factor = 1.0 + sin(time_factor * 0.7) * 0.15
				effective_zoom_speed *= 0.5  # Slower zoom response
				
			Global.DifficultyState.WastEd:
				# Moderate focus issues
				zoom_factor = 1.0 + sin(time_factor * 0.5) * 0.1
				effective_zoom_speed *= 0.7
				
			Global.DifficultyState.TipSy:
				# Slight focus issues
				zoom_factor = 1.0 + sin(time_factor * 0.3) * 0.05
				effective_zoom_speed *= 0.9
				
			Global.DifficultyState.Sober:
				# No focus issues
				pass
		
		target_zoom *= zoom_factor
		zoom_speed = effective_zoom_speed
	
	# Apply the zoom
	camera.zoom = lerp(camera.zoom, target_zoom, zoom_speed)
