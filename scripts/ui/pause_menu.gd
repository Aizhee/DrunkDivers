class_name PauseMenu extends Control

@onready var helm_screen = $"../../ui/helm_screen"
@onready var image_screen = $"../../ui/image_screen"
@onready var engine_screen = $"../../ui/engine_screen"
@onready var tutorial_poster = $"../../ui/tutorial_poster"

@onready var touch_controls = $"../../touch_controlls"
@export var is_paused: BoolReference

# Declare the variable to track if the function is in progress
var is_function_in_progress : bool = false

func _ready():
	# Enable back button processing here
	hide()
	set_process_input(true)

	# Connect buttons with a method call instead of using standalone lambdas
	$AspectRatioContainer/MarginContainer/VBoxContainer/back_button.pressed.connect(_on_back_button_pressed)
	$AspectRatioContainer/MarginContainer/VBoxContainer/main_menu_button.pressed.connect(_on_main_menu_button_pressed)

func _on_back_button_pressed():
	is_paused.value = false

func _on_main_menu_button_pressed():
	is_paused.value = false

func _input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		# Only handle back button press if no other screens are visible
		if not helm_screen.visible and not image_screen.visible and not engine_screen.visible:
			is_paused.value = !is_paused.value
			get_viewport().set_input_as_handled()

	# Allow back button processing for the PauseMenu
	if is_paused.value:
		get_viewport().set_input_as_handled()

func _enter_tree():
	is_paused.on_value_changed.connect(_on_pause_changed)

func _exit_tree():
	is_paused.on_value_changed.disconnect(_on_pause_changed)


func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_go_back_requested()

# Handles Android back button and PC ESC key
func _on_go_back_requested():
	is_paused.value = !is_paused.value
	get_viewport().set_input_as_handled()
	_call_later()

# Helper function to wait briefly and then reset the flag
func _call_later() -> void:
	# Create a delay before enabling the function again (await one frame)
	# We use an async function here instead of a yield
	await get_tree().idle_frame  # Wait for one frame
	is_function_in_progress = false

func _on_pause_changed(_old_value: bool, value: bool):
	if value:
		pause()
	else:
		resume()

func pause():
	$"../../touch_controlls".hide()
	get_tree().paused = true
	visible = true

func resume():
	if not helm_screen.visible and not image_screen.visible and not engine_screen.visible and not tutorial_poster.visible:
		touch_controls.show()
	get_tree().paused = false
	visible = false

