extends Control

# Difficulty buttons
@onready var blacked_out = $"../../VBoxContainer/blacked_out"
@onready var wasted = $"../../VBoxContainer/wasted"
@onready var tipsy = $"../../VBoxContainer/tipsy"
@onready var sober = $"../../VBoxContainer/sober"

# Navigation elements
@onready var continue_btn = $"../../ContinueBtn"
@onready var title_difficulty = $"../../TitleDifficulty"
@onready var desc_difficulty = $"../../DescDifficulty"
@onready var pointer_sprite = $"../../PointerSprite"

# Scene transition
@export var start_scene_path: PackedScene
@export var transition_path: PackedScene

# Difficulty descriptions
const DIFFICULTY_DATA = {
	Global.DifficultyState.Sober: {
		"title": "Sober",
		"description": "Easy Mode (You're in full control... for now.)"
	},
	Global.DifficultyState.TipSy: {
		"title": "TipSy",
		"description": "Normal Mode (Steady... kind of.)"
	},
	Global.DifficultyState.WastEd: {
		"title": "WastEd",
		"description": "Hard Mode (You're seeing double, good luck!)"
	},
	Global.DifficultyState.BlAckedOut: {
		"title": "BlAcked Out",
		"description": "Nightmare Mode (You have no idea where you are, and neither does your sonar.)"
	}
}

var current_difficulty: Global.DifficultyState = Global.DifficultyState.TipSy

func _ready():
	# Connect button signals
	sober.pressed.connect(_on_difficulty_selected.bind(Global.DifficultyState.Sober))
	tipsy.pressed.connect(_on_difficulty_selected.bind(Global.DifficultyState.TipSy))
	wasted.pressed.connect(_on_difficulty_selected.bind(Global.DifficultyState.WastEd))
	blacked_out.pressed.connect(_on_difficulty_selected.bind(Global.DifficultyState.BlAckedOut))
	continue_btn.pressed.connect(_on_continue_pressed)
	
	# Initialize UI
	# Wait until next frame to ensure all nodes are positioned
	await get_tree().process_frame
	_update_difficulty_display()
	
	# Disable button hover effects
	for btn in [sober, tipsy, wasted, blacked_out]:
		btn.focus_mode = Control.FOCUS_NONE

func _on_difficulty_selected(difficulty: Global.DifficultyState):
	current_difficulty = difficulty
	Global.difficulty = difficulty
	_update_difficulty_display()

func _update_difficulty_display():
	# Update text displays
	title_difficulty.text = DIFFICULTY_DATA[current_difficulty]["title"]
	desc_difficulty.text = DIFFICULTY_DATA[current_difficulty]["description"]
	
	# Move pointer to selected button
	var target_button: Button
	match current_difficulty:
		Global.DifficultyState.Sober:
			target_button = sober
		Global.DifficultyState.TipSy:
			target_button = tipsy
		Global.DifficultyState.WastEd:
			target_button = wasted
		Global.DifficultyState.BlAckedOut:
			target_button = blacked_out
	
	if target_button:
		# Get button position and size
		var button_rect = target_button.get_global_rect()
		
		# Get sprite texture size (only if texture exists)
		var pointer_size = Vector2.ZERO
		if pointer_sprite.texture:
			pointer_size = pointer_sprite.texture.get_size() * pointer_sprite.scale
		
		# Calculate position (centered horizontally, above button)
		var target_position = Vector2(
			button_rect.position.x - 20,
			button_rect.position.y - pointer_size.y + 33
		)
		
		# Update pointer position
		pointer_sprite.global_position = target_position
	
	# Visual feedback
	for btn in [sober, tipsy, wasted, blacked_out]:
		btn.modulate = Color(0.7, 0.7, 0.7)
		btn.set("theme_override_colors/font_color", Color.WHITE)
		btn.set("theme_override_colors/font_hover_color", Color.WHITE)
	if target_button:
		target_button.modulate = Color.WHITE
		target_button.set("theme_override_colors/font_color", Color.WHITE)

func _on_continue_pressed():
	if start_scene_path and transition_path:
		Global.difficulty = current_difficulty
		SceneTransitionManager.change_scene_with_transition(
			start_scene_path,
			transition_path
		)
	else:
		push_warning("Scene paths not set in DifficultyControl")
