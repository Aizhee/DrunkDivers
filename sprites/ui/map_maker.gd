extends TileMap

const CHUNK_SIZE = 16
const SCAN_DISTANCE = 64
const SCAN_ANGLE = 45  # degrees
var noise = FastNoiseLite.new()
var generated_chunks = {}

@onready var player = $"../Player"

func _ready():
	noise.seed = randi()
	noise.frequency = 0.05

func _process(_delta):
	var player_tile = local_to_map(player.position)
	var forward_dir = Vector2.RIGHT.rotated(player.rotation)
	var right_dir = Vector2.UP.rotated(player.rotation)  # Perpendicular
	
	for d in range(SCAN_DISTANCE):
		var cone_width = int(remap(d, 0, SCAN_DISTANCE, 1, CHUNK_SIZE))
		for offset in range(-int(cone_width / 2), int(cone_width / 2) + 1):
			var scan_pos = Vector2(player_tile) + forward_dir * d + right_dir * offset
			generate_chunk(scan_pos.floor())  # Make sure scan_pos is integer tile

func generate_chunk(center: Vector2i):
	var chunk_key = Vector2i(center.x / CHUNK_SIZE, center.y / CHUNK_SIZE)
	
	if generated_chunks.has(chunk_key):
		return
	
	generated_chunks[chunk_key] = true
	
	for x in range(CHUNK_SIZE):
		for y in range(CHUNK_SIZE):
			var world_x = chunk_key.x * CHUNK_SIZE + x
			var world_y = chunk_key.y * CHUNK_SIZE + y
			var world_pos = Vector2(world_x, world_y)
			
			var alt = noise.get_noise_2d(world_pos.x, world_pos.y) * 10
			var temp = noise.get_noise_2d(world_pos.x + 1000, world_pos.y + 1000) * 10
			
			var alt_index = clamp(round(alt + 5), 0, 9)
			var temp_index = clamp(round(temp + 5), 0, 9)
			
			# Fade based on distance
			var dist = map_to_local(Vector2i(world_x, world_y)).distance_to(player.position)
			if dist > SCAN_DISTANCE:
				continue  # Skip setting tiles too far
			
			set_cell(0, Vector2i(world_x, world_y), 0, Vector2i(alt_index, temp_index))
	
	# Optionally, add sweep effect at chunk center
	var sweep_pos = map_to_local(center * CHUNK_SIZE + Vector2i(CHUNK_SIZE/2, CHUNK_SIZE/2))
	var sweep_tile = local_to_map(sweep_pos)
	set_cell(0, sweep_tile, 0, Vector2i(9, 9))  # Bright flash at chunk center
