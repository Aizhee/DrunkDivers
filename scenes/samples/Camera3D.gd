extends Camera3D

# Movement settings
@export var move_speed : float = 10.0
@export var acceleration : float = 5.0
@export var deceleration : float = 8.0
@export var min_height_above_terrain : float = 0.0  # Minimum distance above terrain
@export var slope_stop_threshold : float = 0.7  # Cosine of maximum slope angle (around 45 degrees)

# Random starting position range
@export var random_x_range : Vector2 = Vector2(-10.0, 10.0)  # Min/Max X coordinate
@export var random_y_range : Vector2 = Vector2(1.0, 5.0)     # Min/Max Y coordinate (height)
@export var random_z_range : Vector2 = Vector2(-10.0, 10.0)  # Min/Max Z coordinate

var collected_items : Array = []
var played_bad : bool = false 
var was_at_border : bool = false
var border_sound_timer : float = 0.0  # Timer to prevent spam
var border_sound_cooldown : float = 1.0  # Cooldown in seconds
var previous_global_coordinates : Vector3 = Vector3.ZERO  # Track Global.coordinates changes

# Array of item names that correspond to frame indices
var item_names : Array = [
	"Leg",
	"Eyes",
	"Arm",
	"Abdomen",
	"Rusty Compass",
	"Broken Lantern",
	"Harpoon Shaft",
	"Greek Bust",
	"Diver's Helmet",
	"Broken Figurehead"
]

var item_sanity_effects : Dictionary = {
	"Eyes": -3.36,
	"Leg": -8.74,
	"Arm": -8.25,
	"Abdomen": -15.51,
	"Rusty Compass": 3.56,
	"Broken Lantern": 8.21,
	"Harpoon Shaft": 2.98,
	"Greek Bust": 4.26,
	"Diver's Helmet": 3.68,
	"Broken Figurehead": 10.25
}

@onready var omni_light_3d : SpotLight3D = $SpotLight3D
@onready var terrain : Node3D = $"../Terrain"
@onready var collision_shape_3d : CollisionShape3D = $"../Terrain/Area3D/CollisionShape3D" #Bounding box
@onready var minimap_camera_3d : Camera3D = $"../RadarCamera"

@onready var image_gen_button : TextureButton = $"../../../../../../ui/image_screen/ImageScreenBg/GenerateImageBtn"

#display
@onready var count_collected_text : Label = $"../../../../../../ui/image_screen/ImageScreenBg/CollectedCountText"
@onready var item_found_text : Label = $"../../../../../../ui/image_screen/ImageScreenBg/IndentifiedTest"
@onready var helm_status_text : Label = $"../../../../../../ui/helm_screen/ColorRect/HelmStatus"

@onready var detection_area : Area3D = $Area3D
@onready var detection_shape : CollisionShape3D = $Area3D/CollisionShape3D

@onready var ping_sfx : AudioStreamPlayer2D = $"../../../../../../Audio/SFX/PingSFX"
@onready var bad_find_sfx : AudioStreamPlayer = $"../../../../../../Audio/SFX/BadFind"

@onready var highlight_image : Light2D = $"../../../../../../Lights/HighlightCam"
@onready var sahur = $Sahur

var found_items : Dictionary = {}
var total_unique_items_found : int = 0
var total_items_to_find : int = 10  # Total number of unique items

var collision_shape : SphereShape3D = SphereShape3D.new()
var shape_radius : float = 0.002  # Adjust based on your camera size
var detected_items : Array = []

var velocity : Vector3 = Vector3.ZERO
var previous_position : Vector3 = Vector3.ZERO  # Store previous position for collision recovery
var bounding_box_extents : Vector3 = Vector3.ZERO  # Store the bounding box extents
var bounding_box_position : Vector3 = Vector3.ZERO  # Store the bounding box position
var last_safe_position : Vector3 = Vector3.ZERO  # Last position where no collision occurred

var is_collided : bool = false
var current_collided_item = null  # Store the currently collided item

var cam_opened : bool = false
var sahur_shown : bool = false

func _ready():
	total_items_to_find = Global.total_item_count
	helm_status_text.text = ""
	sahur.hide()
	# Configure the detection area
	detection_area.area_entered.connect(_on_area_entered)
	detection_area.area_exited.connect(_on_area_exited)
	
	image_gen_button.pressed.connect(check_collision)
	
	# Get bounding box information first
	if collision_shape_3d and collision_shape_3d.shape:
		if collision_shape_3d.shape is BoxShape3D:
			bounding_box_extents = collision_shape_3d.shape.extents
			bounding_box_position = collision_shape_3d.global_position
		else:
			push_error("The collision shape is not a BoxShape3D. Bounding will not work correctly.")
	
	# Set up collision shape
	collision_shape.radius = shape_radius
	
	# Randomize starting position within bounds
	randomize_starting_position()
	
	# Randomize starting rotation
	randomize_starting_rotation()
	
	# Store initial positions after randomization
	previous_position = global_position
	last_safe_position = global_position
	previous_global_coordinates = Global.coordinates
	
	# Update Global coordinates to match our random starting position
	Global.coordinates = global_position
	highlight_image.hide()

func randomize_starting_position():
	# Generate random position within defined ranges
	var random_x = randf_range(random_x_range.x, random_x_range.y)
	var random_y = randf_range(random_y_range.x, random_y_range.y)
	var random_z = randf_range(random_z_range.x, random_z_range.y)
	
	var random_position = Vector3(random_x, random_y, random_z)
	
	# Ensure the position is within terrain bounds if defined
	if bounding_box_extents != Vector3.ZERO:
		# Clamp to stay within bounding box
		random_position = clamp_to_bounds(random_position)
	
	# Adjust for terrain height if needed
	if terrain and terrain.has_method("get_height"):
		var terrain_height = terrain.get_height(random_position.x, random_position.z)
		random_position.y = max(random_position.y, terrain_height + min_height_above_terrain)
	
	# Apply position
	global_position = random_position
	
	print("Randomized starting position: ", random_position)

func randomize_starting_rotation():
	# Generate random rotation (only on Y axis for first-person/submarine style camera)
	var random_y_rotation = randf_range(0, 2 * PI)  # Random angle in radians
	
	# Apply rotation
	rotation.y = random_y_rotation
	
	# Update Global rotation (converting from radians to degrees)
	Global.current_rotation = rad_to_deg(random_y_rotation)
	
	print("Randomized starting rotation: ", Global.current_rotation, " degrees")

func _on_area_entered(area: Area3D):
	var potential_item = area.get_parent()
	var marker = null
	
	if potential_item.is_in_group("items"):
		var item_name = get_item_name(potential_item)
		print("Item detected: ", item_name)
		current_collided_item = potential_item
		marker = current_collided_item.get_node("AnimatedSprite3D2")
		if not collected_items.has(item_name):
				ping_sfx.play()
				marker.play()
				helm_status_text.text = "Item Detected"
		is_collided = true
		
		#highlight
		if not cam_opened:
			highlight_image.show()
			cam_opened = true

func _on_area_exited(area: Area3D):
	var potential_item = area.get_parent()
	var marker
	
	if potential_item.is_in_group("items"):
		if potential_item == current_collided_item:
			var item_name = get_item_name(potential_item)
			print("Item lost: ", item_name)
			marker = current_collided_item.get_node("AnimatedSprite3D2")
			if not collected_items.has(item_name):
				marker.stop()
				ping_sfx.stop()
				helm_status_text.text = ""
				marker.frame = 0
			else:
				marker.stop()
				ping_sfx.stop()
				marker.frame = 1
				helm_status_text.text = ""
			current_collided_item = null
			is_collided = false

func check_collision():
	# This function is connected to the image_gen_button.pressed signal
	# We only check and mark items as visible when the button is pressed
	
	if Global.difficulty == Global.DifficultyState.BlAckedOut:
		sahur.hide()
		_show_sahur()
	
	if is_collided and current_collided_item != null:
		var sprite = current_collided_item.get_node("AnimatedSprite3D")

		if sprite:
			var frame = sprite.frame
			var item_name = get_item_name(current_collided_item)
			
			# Check if this specific frame (item type) was already found
			if not found_items.has(frame):
				found_items[frame] = true
				total_unique_items_found += 1
				print("NEW ITEM DISCOVERED: " + item_name)
				print("Progress: " + str(total_unique_items_found) + "/" + str(total_items_to_find) + " unique items found")
				
				var marker = current_collided_item.get_node("AnimatedSprite3D2")
				marker.stop()
				ping_sfx.stop()
				helm_status_text.text = ""
				marker.frame = 1
				
				highlight_image.hide()

				# Apply sanity effect based on the discovered item
				if item_name in item_sanity_effects:
					var sanity_change = item_sanity_effects[item_name]
					Global.sanity += sanity_change
					# Print sanity effect info
					if sanity_change > 0:
						print("SANITY INCREASED by " + str(sanity_change) + ". Current sanity: " + str(Global.sanity))
					elif sanity_change < 0:
						print("SANITY DECREASED by " + str(abs(sanity_change)) + ". Current sanity: " + str(Global.sanity))
						if not played_bad:
							bad_find_sfx.play()
							played_bad = true
					else:
						print("No sanity effect. Current sanity: " + str(Global.sanity))
				
				# Check if all items have been found
				if total_unique_items_found >= total_items_to_find:
					Global.win_status = 1
					print("CONGRATULATIONS! All " + str(total_items_to_find) + " unique items have been found!")
			else:
				print("Item already discovered: " + item_name)
				
			# Make the item visible regardless if it's a duplicate or not
			current_collided_item.set_visibility(true)
			
			# 🕒 Add 1-second delay before updating text
			await get_tree().create_timer(1.0).timeout
			item_found_text.text = item_name
			count_collected_text.text = str(total_unique_items_found)
			
			# Add to detected items list if not already present
			if not current_collided_item in detected_items:
				detected_items.append(current_collided_item)
			
			# Print the current list of all found unique items
			print("Current unique items found:")
			var found_item_names = []
			for item_frame in found_items.keys():
				found_item_names.append(item_names[item_frame])
			collected_items = found_item_names
			print(found_item_names)
	else:
		print("No item detected at this location")
		item_found_text.text = "???"

func _show_sahur():
	var check_rand : int = randi_range(1,5)
	if not sahur_shown and check_rand == 3:
		bad_find_sfx.play()
		sahur.show()
		sahur_shown = true

func get_item_name(item_node):
	# Get the frame number from the AnimatedSprite3D
	var sprite = item_node.get_node("AnimatedSprite3D")
	if sprite:
		var frame = sprite.frame
		if frame >= 0 and frame < item_names.size():
			return item_names[frame]
	
	# Fallback if unable to determine the name
	return item_node.name

func _physics_process(delta):
	# Update border sound timer
	if border_sound_timer > 0.0:
		border_sound_timer -= delta
	
	# Update camera rotation based on Global rotation
	update_rotation_from_global(delta)
	
	# Update camera position based on Global coordinates
	update_position_from_global(delta)
	
	# Check for terrain height requirements and adjust position if needed
	check_terrain_height()
	
	# Update light and minimap positions
	update_light_position()
	update_minimap_position()

func update_rotation_from_global(delta):
	# Convert Global's rotation (degrees) to radians for the camera
	var target_rotation_y = deg_to_rad(Global.current_rotation)
	
	# Apply drunk rotation effect based on difficulty
	var time_factor = Time.get_ticks_msec() / 1000.0
	var drunk_rotation_offset = 0.0
	
	match Global.difficulty:
		Global.DifficultyState.BlAckedOut:
			# Strong camera sway for severe impairment
			drunk_rotation_offset = sin(time_factor * 0.65) * 0.15 + cos(time_factor * 0.42) * 0.09
			# Also add some roll (tilt) to the camera for extra drunk effect
			
		Global.DifficultyState.WastEd:
			# Medium camera sway
			drunk_rotation_offset = sin(time_factor * 0.51) * 0.12 + cos(time_factor * 0.36) * 0.08
			
		Global.DifficultyState.TipSy:
			# Slight camera sway
			drunk_rotation_offset = sin(time_factor * 0.41) * 0.05 + cos(time_factor * 0.32) * 0.03
			
		Global.DifficultyState.Sober:
			pass
	
	# Apply the drunk rotation offset to the target rotation
	target_rotation_y += drunk_rotation_offset
	
	# Smoothly interpolate to target rotation, slower when drunk for a disorienting effect
	var interpolation_speed = 10.0
	if Global.difficulty != Global.DifficultyState.Sober:
		interpolation_speed = 8.0 - (Global.difficulty * 2.0)  # Slower camera response when drunk
		
	rotation.y = lerp_angle(rotation.y, target_rotation_y, interpolation_speed * delta)

func update_position_from_global(delta):
	# Check if Global.coordinates changed (player is trying to move)
	
	# Update position based on Global coordinates
	var target_position = Vector3(
		Global.coordinates.x,
		Global.coordinates.y,
		Global.coordinates.z
	)
	
	# Apply drunk positional swaying effect
	var time_factor = Time.get_ticks_msec() / 1000.0
	var drunk_offset = Vector3.ZERO
	var interpolation_speed = 10.0
	
	match Global.difficulty:
		Global.DifficultyState.BlAckedOut:
			drunk_offset.x = sin(time_factor * 1.2) * 0.015
			drunk_offset.y = cos(time_factor * 1.7) * 0.01
			drunk_offset.z = 0
			interpolation_speed = 9.0
			
		Global.DifficultyState.WastEd:
			drunk_offset.x = sin(time_factor * 0.9) * 0.01
			drunk_offset.y = cos(time_factor * 0.7) * 0.007
			drunk_offset.z = 0
			interpolation_speed = 9.5
			
		Global.DifficultyState.TipSy:
			drunk_offset.x = sin(time_factor * 1.0) * 0.005
			drunk_offset.y = cos(time_factor * 1.5) * 0.003
			drunk_offset.z = 0
			interpolation_speed = 10.0
			
		Global.DifficultyState.Sober:
			pass
	
	target_position += drunk_offset
	
	# Check if new position is valid
	if is_position_in_bounds(target_position) and not is_colliding(target_position):
		# Valid position - can move
		global_position = global_position.lerp(target_position, interpolation_speed * delta)
		last_safe_position = global_position
		
	else:
		# Try partial movement on valid axes
		var current_pos = global_position
		var test_x = Vector3(target_position.x, current_pos.y, current_pos.z)
		var test_y = Vector3(current_pos.x, target_position.y, current_pos.z)
		var test_z = Vector3(current_pos.x, current_pos.y, target_position.z)
		
		if is_position_in_bounds(test_x) and not is_colliding(test_x):
			global_position.x = lerp(global_position.x, test_x.x, interpolation_speed * delta)
		if is_position_in_bounds(test_y) and not is_colliding(test_y):
			global_position.y = lerp(global_position.y, test_y.y, interpolation_speed * delta)
		if is_position_in_bounds(test_z) and not is_colliding(test_z):
			global_position.z = lerp(global_position.z, test_z.z, interpolation_speed * delta)
	
	# Update tracking variables
	previous_global_coordinates = Global.coordinates
	Global.coordinates = global_position

func check_terrain_height():
	# Check for terrain height requirements and adjust if needed
	if terrain and terrain.has_method("get_height"):
		var terrain_height = terrain.get_height(global_position.x, global_position.z)
		if global_position.y < terrain_height + min_height_above_terrain:
			# Enforce minimum height above terrain
			global_position.y = terrain_height + min_height_above_terrain

func update_minimap_position():
	# Radar configuration - adjust these values as needed
	var radar_height = 5.0       # Height above terrain
	var radar_offset = 5.0       # How far behind the camera to position
	var camera_zoom = 10.0       #Zoom Value Lower the closer
	
	if Global.difficulty in [Global.DifficultyState.BlAckedOut, Global.DifficultyState.WastEd]:
		radar_offset = 3.0
		camera_zoom = 5
	# Get current camera forward direction (ignoring pitch)
	var flat_forward = -global_transform.basis.z
	flat_forward.y = 0
	flat_forward = flat_forward.normalized()
	
	# Calculate radar position (behind and above camera)
	var radar_pos = global_position + (flat_forward * radar_offset)
	radar_pos.y = radar_height
	
	# Smoothly move radar position
	minimap_camera_3d.global_position = minimap_camera_3d.global_position.lerp(radar_pos, 0.1)
	
	# Match camera's Y rotation but look straight down
	var target_rotation = Vector3(-90, rad_to_deg(rotation.y)+180, 0)
	minimap_camera_3d.global_rotation_degrees = minimap_camera_3d.global_rotation_degrees.lerp(target_rotation, 1)
	
	# Configure orthographic projection
	minimap_camera_3d.size = camera_zoom
	minimap_camera_3d.keep_aspect = Camera3D.KEEP_HEIGHT
	
func is_position_in_bounds(pos: Vector3) -> bool:
	if bounding_box_extents == Vector3.ZERO:
		return true  # If no bounding box is defined, allow movement anywhere
	
	# Transform position to bounding box's local space
	var box_transform = collision_shape_3d.global_transform
	var local_pos = box_transform.affine_inverse() * pos
	
	# Check if position is within box extents
	return (
		abs(local_pos.x) <= bounding_box_extents.x and
		abs(local_pos.y) <= bounding_box_extents.y and
		abs(local_pos.z) <= bounding_box_extents.z
	)

func clamp_to_bounds(pos: Vector3) -> Vector3:
	if bounding_box_extents == Vector3.ZERO:
		return pos  # If no bounding box is defined, return original position
	
	# Transform position to bounding box's local space
	var box_transform = collision_shape_3d.global_transform
	var local_pos = box_transform.affine_inverse() * pos
	
	# Clamp position to box extents
	local_pos.x = clamp(local_pos.x, -bounding_box_extents.x, bounding_box_extents.x)
	local_pos.y = clamp(local_pos.y, -bounding_box_extents.y, bounding_box_extents.y)
	local_pos.z = clamp(local_pos.z, -bounding_box_extents.z, bounding_box_extents.z)
	
	# Transform back to global space
	return box_transform * local_pos

func update_light_position():
	# Make light follow camera's position and rotation
	omni_light_3d.look_at(global_transform.origin + global_transform.basis.z, Vector3.UP)
	
func is_colliding(cur_position: Vector3) -> bool:
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	query.shape = collision_shape
	query.transform.origin = cur_position
	query.collision_mask = 1  # Same as terrain layer
	return space_state.intersect_shape(query).size() > 0
