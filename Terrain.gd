@tool
extends MeshInstance3D

var item_node = preload("res://scenes/item.tscn")

const size : int = 80
const MAX_UNIQUE_ITEMS : int = 10  # Matches the 10 frames (0-9)
# Internal properties
var resolution : int = 100
var height : float = 20.0
var noise : FastNoiseLite = FastNoiseLite.new()
var item_positions : Array = []  # Store positions of spawned items
var min_item_distance : float = 10.0  # Minimum distance between items

const COLOR_DARK : Color = Color("11380d")  # Dark green
const COLOR_BRIGHT : Color = Color("11380d")  # Bright green

# Exported properties
@export var world_seed: int = 0
@export var frequency: float = 0.005
@export var noise_type: FastNoiseLite.NoiseType = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
@export var update_in_editor: bool = true
@export_range(1, MAX_UNIQUE_ITEMS) var item_count: int = 10:
	set(value):
		item_count = clampi(value, 1, MAX_UNIQUE_ITEMS)
@export_group("Lighting")
@export var ambient_light_factor: float = 0.3
@export var normal_strength: float = 1.0

@onready var total_item_count_text = get_node("/root/main_game/ui/image_screen/ImageScreenBg/TotalCollectedCountText")

func _ready() -> void:
	if not Engine.is_editor_hint():
		# Apply min_distance setting from exported variable
		item_count = Global.total_item_count
		total_item_count_text.text = str(item_count)
		
		world_seed = randi_range(1,100)
		generate_terrain(world_seed, resolution, height)
		call_deferred("spawn_items")  # Defer call to ensure terrain is generated first

func _process(_delta):
	if Engine.is_editor_hint() and update_in_editor:
		generate_terrain(world_seed, resolution, height)
		
func spawn_items():
	# Clear existing items and positions
	item_positions.clear()
	for child in get_children():
		if child.is_in_group("items"):
			child.queue_free()

	var rng = RandomNumberGenerator.new()
	rng.seed = hash(world_seed)
	
	# Create array of all possible frames
	var available_frames = []
	for i in range(MAX_UNIQUE_ITEMS):
		available_frames.append(i)
	available_frames.shuffle()
	
	# Ensure we don't request more items than available unique frames
	var items_to_spawn = min(item_count, MAX_UNIQUE_ITEMS)
	
	print("Spawning " + str(items_to_spawn) + " items with minimum distance of " + str(min_item_distance))
	
	# Try to spawn each item
	var items_spawned = 0
	var max_attempts_per_item = 150
	var total_attempts = 0
	var max_total_attempts = items_to_spawn * max_attempts_per_item * 2
	
	while items_spawned < items_to_spawn and total_attempts < max_total_attempts:
		var item = item_node.instantiate()
		add_child(item)
		
		# Assign unique frame
		var frame = available_frames[items_spawned % available_frames.size()]
		var sprite = item.get_node("AnimatedSprite3D")
		if sprite:
			sprite.frame = frame
		else:
			push_warning("Could not find AnimatedSprite3D in item")
		
		# Find valid position
		var item_attempts = 0
		var valid_position = false
		var candidate_position = Vector3.ZERO
		
		while not valid_position and item_attempts < max_attempts_per_item:
			var x = rng.randf_range(-size/2.0 + min_item_distance, size/2.0 - min_item_distance)
			var z = rng.randf_range(-size/2.0 + min_item_distance, size/2.0 - min_item_distance)
			var terrain_height = get_height(x, z)
			
			candidate_position = Vector3(x, terrain_height + 0.5, z)
			
			# Check distance to all existing items
			var too_close = false
			for pos in item_positions:
				var distance = candidate_position.distance_to(pos)
				if distance < min_item_distance:
					too_close = true
					break
			
			if not too_close and terrain_height > -10:
				valid_position = true
				
			item_attempts += 1
			total_attempts += 1

		if valid_position:
			item.position = candidate_position
			item_positions.append(candidate_position)
			item.set_visibility(false)  # Start hiddden
			item.add_to_group("items")
			print("Item " + str(items_spawned+1) + " spawned at: " + str(item.position))
			items_spawned += 1
		else:
			item.queue_free()
	
	if items_spawned < items_to_spawn:
		push_warning("Could only spawn " + str(items_spawned) + " of " + str(items_to_spawn) + 
					  " items with minimum distance " + str(min_item_distance))


func generate_terrain(new_seed: int = 0, new_resolution: int = 32, new_height: float = 64.0) -> void:
	"""Rebuild terrain with specified parameters"""
	# Update properties
	world_seed = new_seed #important to update
	resolution = new_resolution
	height = new_height

	# Configure noise
	noise.seed = world_seed
	noise.frequency = frequency
	noise.noise_type = noise_type # Use the exported noise type

	# Update material if exists
	if material_override:
		material_override.set_shader_parameter("height", height * 2.0)

	# Trigger mesh regeneration
	update_mesh()

func get_height(x: float, z: float) -> float:
	"""Sample noise and remap to height range"""
	return (noise.get_noise_2d(x, z) + 1.0) * 0.5 * height

func get_normal(x: float, z: float) -> Vector3:
	@warning_ignore("integer_division")
	var epsilon : int = size / resolution
	var hL = get_height(x - epsilon, z)
	var hR = get_height(x + epsilon, z)
	var hD = get_height(x, z - epsilon)
	var hU = get_height(x, z + epsilon)

	# Calculate gradient with proper scaling for normal strength
	var dx = (hR - hL) / (2.0 * epsilon) * normal_strength
	var dz = (hU - hD) / (2.0 * epsilon) * normal_strength

	# Create normal vector with flipped orientation - fixing lighting direction
	var normal = Vector3(dx, 1.0, dz).normalized()

	return normal

func calculate_vertex_normals(vertices: PackedVector3Array, indices: PackedInt32Array) -> PackedVector3Array:
	"""Calculate proper vertex normals by averaging face normals for each vertex"""
	var normals = PackedVector3Array()
	normals.resize(vertices.size())
	
	# Initialize normals array
	for i in range(normals.size()):
		normals[i] = Vector3.ZERO
	
	# Calculate face normals and accumulate to vertex normals
	var triangle_count = indices.size() / 3.0
	
	for t in range(triangle_count):
		var idx1 = indices[t * 3]
		var idx2 = indices[t * 3 + 1]
		var idx3 = indices[t * 3 + 2]
		
		var v1 = vertices[idx1]
		var v2 = vertices[idx2]
		var v3 = vertices[idx3]
		
		# Calculate face normal using cross product with correct winding order
		var normal = (v3 - v1).cross(v2 - v1).normalized()
		
		# Add to all vertices in this triangle
		normals[idx1] += normal
		normals[idx2] += normal
		normals[idx3] += normal
	
	# Normalize all normals
	for i in range(normals.size()):
		if normals[i].length_squared() > 0.0001:  # Avoid normalizing zero vectors
			normals[i] = normals[i].normalized()
		else:
			normals[i] = Vector3(0, 1, 0)  # Default normal if undefined
	
	return normals

func update_mesh() -> void:
	"""Regenerate terrain mesh"""
	if not is_inside_tree():
		return

	var plane := PlaneMesh.new()
	plane.size = Vector2(size, size)
	plane.subdivide_depth = resolution
	plane.subdivide_width = resolution

	var mesh_arrays := plane.get_mesh_arrays()
	var vertices: PackedVector3Array = mesh_arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = mesh_arrays[Mesh.ARRAY_INDEX]
	
	# Convert to world coordinates and apply height
	for i in vertices.size():
		var vertex := vertices[i]
		var world_x := vertex.x
		var world_z := vertex.z

		vertex = Vector3(
			world_x,
			get_height(world_x, world_z),
			world_z
		)
		vertices[i] = vertex

	# Calculate proper vertex normals using face normal averaging
	var normals = calculate_vertex_normals(vertices, indices)
	
	# Generate tangents based on new normals
	var tangents = PackedFloat32Array()
	tangents.resize(vertices.size() * 4)
	
	for i in vertices.size():
		var normal = normals[i]
		var tangent = normal.cross(Vector3.UP).normalized()
		if tangent.length_squared() < 0.0001:  # If tangent is near-zero
			tangent = Vector3(1, 0, 0)  # Use X axis as fallback
		
		var idx := i * 4
		tangents[idx] = tangent.x
		tangents[idx + 1] = tangent.y
		tangents[idx + 2] = tangent.z
		tangents[idx + 3] = 1.0  # Handedness

	# Add color array generation
	var color_array := PackedColorArray()
	var min_height := 0.0
	var max_height := height
	
	# Find actual height range
	for vertex in vertices:
		if vertex.y < min_height: min_height = vertex.y
		if vertex.y > max_height: max_height = vertex.y
	
	# Create color gradient
	for vertex in vertices:
		var height_ratio = inverse_lerp(min_height, max_height, vertex.y)
		color_array.append(COLOR_DARK.lerp(COLOR_BRIGHT, height_ratio))
	
	# Add color array to mesh
	mesh_arrays[Mesh.ARRAY_COLOR] = color_array
	mesh_arrays[Mesh.ARRAY_VERTEX] = vertices
	mesh_arrays[Mesh.ARRAY_NORMAL] = normals
	mesh_arrays[Mesh.ARRAY_TANGENT] = tangents
	
	# Create and assign new mesh
	var new_mesh := ArrayMesh.new()
	new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_arrays)
	
	# Create improved material
	create_improved_material(new_mesh)
	
	mesh = new_mesh

func create_improved_material(mesh_instance: ArrayMesh) -> void:
	# Create material with better lighting response
	var material := StandardMaterial3D.new()
	
	# Basic material properties
	material.vertex_color_use_as_albedo = true
	material.shading_mode = StandardMaterial3D.SHADING_MODE_PER_PIXEL
	material.metallic = 0.0  # No metallic for terrain
	material.roughness = 0.9  # High roughness for diffuse terrain
	
	# Ensure material responds to light from all directions
	material.backlight = Color(1, 1, 1, 1) * ambient_light_factor
	material.cull_mode = StandardMaterial3D.CULL_BACK  # Ensure proper face culling
	material.normal_scale = 1.0  # Ensure normals are properly applied
	
	# Set the material
	mesh_instance.surface_set_material(0, material)
