extends Control

# Controls stat decay logic for sanity, oxygen, and ship health

enum DifficultyState {
	Sober,
	TipSy,
	WastEd,
	BlAckedOut
}

var oxygen_rate = 0.0
var sanity_rate = 0.0
var oxygen_multiplier = 0.0
var engine_ever_activated := false

func _ready():
	match Global.difficulty:
		DifficultyState.Sober:
			oxygen_rate = -0.05
			sanity_rate = -0.05
		DifficultyState.TipSy:
			oxygen_rate = -0.121 
			sanity_rate = -0.062
		DifficultyState.WastEd:
			oxygen_rate = -0.149
			sanity_rate = -0.073
		DifficultyState.BlAckedOut:
			oxygen_rate = -0.152
			sanity_rate = -0.095

func _process(delta: float) -> void:
	# Mark engine as used at least once
	
	if Global.engine_on:
		engine_ever_activated = true
		oxygen_multiplier = Global.max_speed / 50

	# Gradually decrease stats if engine was ever turned on
	if engine_ever_activated:
		Global.oxygen += oxygen_rate * oxygen_multiplier * delta 
		Global.sanity += sanity_rate * delta 

