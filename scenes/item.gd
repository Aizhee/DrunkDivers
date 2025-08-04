extends Node3D
@onready var collision_shape = $Area3D/CollisionShape3D
@onready var mesh = $AnimatedSprite3D
@onready var marker = $AnimatedSprite3D2
var is_visible := false
var glitch_timer := 0.0
var original_marker_position := Vector3.ZERO
var original_marker_scale := Vector3.ONE
var glitch_intensity := 1.5  # Higher value means more extreme glitching

func _ready():
	# Add this item to the "items" group
	marker.frame = 0 #not found yet
	add_to_group("items")
	set_visibility(false)
	
	# Store original marker properties
	original_marker_position = marker.position
	original_marker_scale = marker.scale
	
	if Global.difficulty == Global.DifficultyState.BlAckedOut:
		randomize_marker_position()
	
	if Global.difficulty == Global.DifficultyState.BlAckedOut or Global.difficulty == Global.DifficultyState.WastEd:
		resize_marker()

func _process(delta):
	# Only apply glitching effect when in BlAckedOut difficulty
	if Global.difficulty == Global.DifficultyState.BlAckedOut:
		glitch_timer += delta
		glitch_intensity = 1.5
		# Create random glitching intervals
		if randf() < 0.07:  # ~7% chance per frame to trigger a glitch
			apply_glitch_effect()
			
		# Extra random chance for visibility toggle
		if randf() < 0.04:  # ~4% chance per frame to toggle visibility
			marker.visible = !marker.visible
	
	if Global.difficulty == Global.DifficultyState.WastEd:
		glitch_timer += delta
		glitch_intensity = 0.5
		# Create random glitching intervals
		if randf() < 0.04:  # ~7% chance per frame to trigger a glitch
			apply_glitch_effect()
			
		# Extra random chance for visibility toggle
		if randf() < 0.07:  # ~4% chance per frame to toggle visibility
			marker.visible = !marker.visible

func apply_glitch_effect():
	# Random visibility
	marker.visible = randf() > 0.3  # 30% chance to be visible during a glitch
	# Random position jitter
	var jitter = Vector3(
		randf_range(-0.3, 0.3) * glitch_intensity,
		randf_range(-0.3, 0.3) * glitch_intensity,
		0.0
	)
	
	# Random scale distortion
	var scale_distortion = Vector3(
		1.0 + randf_range(-0.2, 0.2) * glitch_intensity,
		1.0 + randf_range(-0.2, 0.2) * glitch_intensity,
		1.0
	)
	
	# Apply effects
	marker.position = original_marker_position + jitter
	marker.scale = original_marker_scale * scale_distortion
	

func randomize_marker_position():
	# Define the range for X and Y axes only
	var marker_range = 0.5
	# Generate a random offset (Z remains unchanged)
	var random_offset = Vector3(
		randf_range(-marker_range, marker_range),  # X axis
		randf_range(-marker_range, marker_range),  # Y axis
		0.0                          # Z axis fixed
	)
	# Apply the offset
	original_marker_position += random_offset
	marker.position = original_marker_position
	
func resize_marker():
	# Reduce the X and Y scale by half; keep Z scale the same
	original_marker_scale = Vector3(original_marker_scale.x * 0.6, original_marker_scale.y * 0.6, original_marker_scale.z)
	marker.scale = original_marker_scale
	
func set_visibility(visible_state: bool):
	is_visible = visible_state
	mesh.visible = visible_state
	
	if is_visible: 
		marker.frame = 1 #found
		
		# For non-BlAckedOut difficulty, show marker normally
		if Global.difficulty != Global.DifficultyState.BlAckedOut:
			marker.visible = true
			marker.position = original_marker_position
			marker.scale = original_marker_scale
			marker.modulate = Color(1, 1, 1, 1)
