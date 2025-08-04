extends Node

@onready var label = $AspectRatioContainer/MarginContainer/Label
@onready var continue_btnn = $AspectRatioContainer/MarginContainer/Label2/ContinueBtnn

# Scene transition
@export var start_scene_path: PackedScene
@export var transition_path: PackedScene

@onready var fax_sfx = $FaxMovingSFX
@onready var fax_stop_sfx = $FaxStopSFX

var full_text := """SUBPAR TECHNOLOGIES™ INTERNAL DOSSIER — DO NOT DISTRIBUTE

In the wake of the Resource Quieting and the total loss of all Above-Ocean Infrastructure, Subpar Technologies™ secured sole exploration rights to the Abyssal Anomaly Zones (AAZs) via emergency contract with the remaining Provisional Authority. Due to limited volunteer interest, Subpar implemented the Civic Repatriation Initiative — a humanitarian recruitment program offering one-way expeditionary employment to unregistered surface civilians.

Recruits, informally referred to as “divers,” are granted short-term habitation vouchers, biometric compliance stipends, and a standard-issue sub-nautical imaging craft. Each vessel is rated for pressure up to 9,000m and outfitted with an analog console suite to minimize magnetic interference. Missions are generally non-returnable.

All data collected contributes to humanity’s final archives and may be used to model post-collapse geology or identify residual mineral deposits for upper-tier clients.

Remember: Subpar Technologies™ — we go lower, so you don’t have to."""

var current_index := 0
var type_delay := 0.01
var timer := 0.0
var is_typing_done := false  # Flag to track completion

func _ready():
	# Ensure the fax sound loops (set in AudioStreamPlayer settings or here)
	fax_sfx.play()
	continue_btnn.pressed.connect(_on_continue_button_pressed)

func _on_continue_button_pressed():
	if start_scene_path and transition_path:
		SceneTransitionManager.change_scene_with_transition(
			start_scene_path,
			transition_path
		)

func _process(delta):
	if current_index < full_text.length():
		timer += delta
		if timer >= type_delay:
			label.text += full_text[current_index]
			current_index += 1
			timer = 0.0
	else:
		# Handle sound when typing completes
		if not is_typing_done:
			is_typing_done = true
			fax_sfx.stop()       # Stop continuous sound
			fax_stop_sfx.play()  # Play completion sound
