extends Node2D

@onready var call_01 = $Call01
@onready var call_02 = $Call02
@onready var call_03 = $Call03
@onready var call_04 = $Call04
@onready var hatch_open_sfx = $HatchOpenSFX

var rng = RandomNumberGenerator.new()

var call_sequence = []
var current_call_index = 0
var time_elapsed = 0.0
var time_to_play = 0.0
var timer_active = false

func _ready():
	hatch_open_sfx.play()
	await hatch_open_sfx.finished
	rng.randomize()
	
	# Shuffle the call sequence [1, 2, 3]
	call_sequence = [1, 2, 3, 4]
	call_sequence.shuffle()
	
	# First delay is longer
	current_call_index = 0
	time_to_play = rng.randf_range(120.0, 300.0)  # 1–2 minutes for first call
	time_elapsed = 0.0
	timer_active = true

func _process(delta):
	if Global.engine_on and timer_active and current_call_index < call_sequence.size():
		time_elapsed += delta
		if time_elapsed >= time_to_play:
			play_next_call()

func play_next_call():
	if current_call_index >= call_sequence.size():
		timer_active = false
		return

	match call_sequence[current_call_index]:
		1:
			call_01.play()
		2:
			call_02.play()
		3:
			call_03.play()
		4:
			call_04.play()

	current_call_index += 1
	
	# Setup time to next call
	if current_call_index < call_sequence.size():
		time_to_play = rng.randf_range(15.0, 45.0)  # Shorter delay after first
		time_elapsed = 0.0
		timer_active = true
	else:
		timer_active = false  # All calls played
