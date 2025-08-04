extends Node2D

@onready var music_players = [
	$Music1,
	$Music2,
	$Music3,
	$Music4,
	$Music5
]

@onready var ship_ambi = $ShipAmbi

var rng = RandomNumberGenerator.new()
var playlist = []
var current_index = 0
var wait_timer = 0.0
var waiting = false
var delay_before_next = 0.0

func _ready():
	ship_ambi.play()
	rng.randomize()
	shuffle_playlist()
	play_current_track()

func _process(delta):
	if !music_players[current_index].playing and !waiting:
		# Track finished, start delay
		waiting = true
		delay_before_next = rng.randf_range(5.0, 10.0)  # Delay between tracks
		wait_timer = 0.0
	elif waiting:
		wait_timer += delta
		if wait_timer >= delay_before_next:
			next_track()

func shuffle_playlist():
	playlist = music_players.duplicate()
	playlist.shuffle()
	current_index = 0

func play_current_track():
	playlist[current_index].play()

func next_track():
	waiting = false
	current_index += 1
	if current_index >= playlist.size():
		shuffle_playlist()  # Loop and reshuffle
	play_current_track()
