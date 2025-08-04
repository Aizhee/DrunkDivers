extends Node2D

@onready var ship_light_mid : PointLight2D = $ShipLightMid
@onready var ship_light_right : PointLight2D = $ShipLightRight
@onready var ship_light_left : PointLight2D = $ShipLightLeft
@onready var flicker_1 : AudioStreamPlayer2D = $"../Audio/SFX/Flicker1"
@onready var flicker_2 : AudioStreamPlayer2D = $"../Audio/SFX/Flicker2"
@onready var flicker_3 : AudioStreamPlayer2D = $"../Audio/SFX/Flicker3"

var flicker_lights : float = 0.0 #how often lights flicker
var flicker_timer : float = 0.0
var sanity_level : float = 100.0
var default_energy : Dictionary = {}
var rng = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready():
	# Store the default energy levels for each light
	default_energy[ship_light_mid] = ship_light_mid.energy
	default_energy[ship_light_right] = ship_light_right.energy
	default_energy[ship_light_left] = ship_light_left.energy
	
	# Set flicker rate based on difficulty and sanity
	# Only flicker when anxiety is low (sanity is low)
	if Global.difficulty == Global.DifficultyState.BlAckedOut:
			sanity_level = 40.0
			flicker_lights = 6.0
	elif Global.difficulty == Global.DifficultyState.WastEd:
			flicker_lights = 2.5
			sanity_level = 30.0
	elif Global.difficulty == Global.DifficultyState.TipSy:
			sanity_level = 20.0
			flicker_lights = 1.0
	elif Global.difficulty == Global.DifficultyState.Sober:
			sanity_level = 10.0
			flicker_lights = 0.25
		
func flicker_lights_():
	# Choose which lights to flicker
	var num_lights_to_flicker = rng.randi_range(1, 3)
	var lights = [ship_light_mid, ship_light_right, ship_light_left]
	lights.shuffle()
	
	# Play a random flicker sound
	var sound_choice = rng.randi_range(1, 3)
	match sound_choice:
		1: flicker_1.play()
		2: flicker_2.play()
		3: flicker_3.play()
	
	# Create the flicker effect for selected lights
	for i in range(num_lights_to_flicker):
		if i < lights.size():
			var light = lights[i]
			var tween = create_tween()
			
			# Multi-step flicker animation
			var intensity = rng.randf_range(0.3, 0.7) * default_energy[light]
			var duration = rng.randf_range(0.05, 0.2)
			
			tween.tween_property(light, "energy", intensity, duration)
			tween.tween_property(light, "energy", default_energy[light], duration)
			
			# Sometimes add a second flicker
			if rng.randf() > 0.6:
				intensity = rng.randf_range(0.4, 0.8) * default_energy[light]
				duration = rng.randf_range(0.05, 0.15)
				tween.tween_property(light, "energy", intensity, duration)
				tween.tween_property(light, "energy", default_energy[light], duration)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	
	# Only process flicker if it's enabled
	if Global.sanity < sanity_level:
		flicker_timer += delta
		
		# If it's time to flicker, reset timer and flicker
		if flicker_timer >= flicker_lights:
			flicker_timer = 0
			flicker_lights_()
