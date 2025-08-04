extends Control
#helm.gd
signal close_requested

#ui
@onready var touch_controlls : CanvasLayer = $"../../touch_controlls"
@onready var main_helm_ui : AnimatedSprite2D = $ColorRect/MainHelmUI
@onready var close_btn : TextureButton = $CloseBtn

#Animated Sprites
@onready var radar_animation : AnimatedSprite2D = $ColorRect/RadarAnimation #this is already good
@onready var sanity : AnimatedSprite2D = $ColorRect/Sanity #has 4 frames from 0-full to 3-empty
@onready var idle_char : AnimatedSprite2D = $ColorRect/IdleChar #has 5 animations store it in global.gd (spook, anxious, sober, drunk, default)
@onready var oxygen : AnimatedSprite2D = $ColorRect/Oxygen # has 5 frames 0-being full, 4-empty
@onready var compass : AnimatedSprite2D = $ColorRect/Compass #has 12 frames moving clockwise 0-north, 3-east, 6-south, 9-west

#Numerical Values
@onready var rotation_ship : Label = $ColorRect/Rotation #value in degrees 2 decimal places ex:90.34
@onready var x_ship : Label = $ColorRect/X #x coordinates in 2 decimal places
@onready var y_ship : Label = $ColorRect/Y #y coordinates in 2 decimal places
@onready var z_ship : Label = $ColorRect/Z #depth or z coordinate in whole number max 3 digits (999)
@onready var helm_status = $ColorRect/HelmStatus

#buttons
@onready var rotate_left : TextureButton = $ColorRect/RotateLeft
@onready var rotate_right : TextureButton = $ColorRect/RotateRight
@onready var move_up_depth : TextureButton = $ColorRect/MoveUpDepth
@onready var move_down_depth : TextureButton = $ColorRect/MoveDownDepth
@onready var move_forward : TextureButton = $ColorRect/MoveForward
@onready var move_backward : TextureButton = $ColorRect/MoveBackward

# Radar Screen
@onready var sub_viewport_container : SubViewportContainer = $ColorRect/SubViewportContainer

#highlights
@onready var highlight_helm : PointLight2D = $"../../Lights/HighlightHelm"

#SFX
@onready var click_sfx : AudioStreamPlayer2D = $"../../Audio/SFX/ClickSFX"
@onready var border_reached_sfx : AudioStreamPlayer2D = $"../../Audio/SFX/BorderReached"
@onready var ship_mov : AudioStreamPlayer2D = $ShipMov

var rotating_left : bool = false
var rotating_right : bool = false
var moving_up : bool = false
var moving_down : bool = false
var moving_forward : bool = false
var moving_backward : bool = false

var was_at_border : bool = false

func _ready():
	Global.ship_state_changed.connect(_on_ship_state_changed)
	Global.navigation_changed.connect(_on_navigation_changed)
	Global.crew_status_changed.connect(_on_crew_status_changed)
	close_btn.pressed.connect(close) 
	
	# Connect buttons
	rotate_left.button_down.connect(_on_rotate_left_pressed)
	rotate_right.button_down.connect(_on_rotate_right_pressed)
	move_up_depth.button_down.connect(_on_move_up_pressed)
	move_down_depth.button_down.connect(_on_move_down_pressed)
	move_forward.button_down.connect(_on_move_forward_pressed)
	move_backward.button_down.connect(_on_move_backward_pressed)
	
	rotate_left.button_up.connect(_on_rotate_left_released)
	rotate_right.button_up.connect(_on_rotate_right_released)
	move_up_depth.button_up.connect(_on_move_up_released)
	move_down_depth.button_up.connect(_on_move_down_released)
	move_forward.button_up.connect(_on_move_forward_released)
	move_backward.button_up.connect(_on_move_backward_released)
	
	_update_character_animation(Global.character_state)
	# Set the initial UI based on the current engine state
	_update_ui_based_on_engine()
	set_process_input(false)
	hide()
	
	visibility_changed.connect(show_highlight)

func show_highlight():
	if visible:
		highlight_helm.hide()

func _input(event: InputEvent):
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_requested.emit()
		# Note: Don't handle visibility here - let the main controller manage it

func close():
	# Public method to close the screen
	close_requested.emit()
	
func _hide_ui_screen_elements():
	radar_animation.hide()
	sanity.hide()
	idle_char.hide()
	oxygen.hide()
	compass.hide()
	rotation_ship.hide()
	x_ship.hide()
	y_ship.hide()
	z_ship.hide()
	sub_viewport_container.hide()
	
func _show_ui_screen_elements():
	radar_animation.show()
	radar_animation.play()
	sanity.show()
	idle_char.show()
	oxygen.show()
	compass.show()
	rotation_ship.show()
	x_ship.show()
	y_ship.show()
	z_ship.show()
	sub_viewport_container.show()

func _on_ship_state_changed(what_changed, _new_value):
	if what_changed == "engine_on":
		_update_ui_based_on_engine()

func _update_ui_based_on_engine():
	if Global.engine_on:
		main_helm_ui.frame = 1
		_show_ui_screen_elements()
	else:
		main_helm_ui.frame = 0
		_hide_ui_screen_elements()

# Button handlers
func _on_rotate_left_pressed():
	click_sfx.play()
	ship_mov_play()
	rotating_left = true

func _on_rotate_left_released():
	ship_mov.stop()
	rotating_left = false

func _on_rotate_right_pressed():
	click_sfx.play()
	ship_mov_play()
	rotating_right = true

func _on_rotate_right_released():
	ship_mov.stop()
	rotating_right = false

func _on_move_up_pressed():
	click_sfx.play()
	ship_mov_play()
	moving_up = true

func _on_move_up_released():
	ship_mov.stop()
	moving_up = false

func _on_move_down_pressed():
	click_sfx.play()
	ship_mov_play()
	moving_down = true

func _on_move_down_released():
	ship_mov.stop()
	moving_down = false

func _on_move_forward_pressed():
	click_sfx.play()
	ship_mov_play()
	moving_forward = true

func _on_move_forward_released():
	ship_mov.stop()
	moving_forward = false

func _on_move_backward_pressed():
	click_sfx.play()
	ship_mov_play()
	moving_backward = true

func _on_move_backward_released():
	ship_mov.stop()
	moving_backward = false
	
func ship_mov_play():
	if Global.engine_on:
		ship_mov.play()


func _on_navigation_changed(what_changed, new_value):
	match what_changed:
		"coordinates":
			x_ship.text = "%.2f" % (new_value.x)
			y_ship.text = "%.2f" % (new_value.z)
			z_ship.text = "%d" % clamp((124-(new_value.y * 10 + 15)), 0, 300)
			#add logic here
			if new_value.x < -39.1 or new_value.y < -11.5 or new_value.z < -39.1 or new_value.x > 39.1 or new_value.y > 10.0 or new_value.z > 39.1:
				if not was_at_border: 
					helm_status.text = "Border Reached!"
					was_at_border = true
			else:
				# Clear border state since we successfully moved:
				if was_at_border:
					helm_status.text = ""
					was_at_border = false
		"current_rotation":
			rotation_ship.text = "%.2f" % Global.current_rotation

func _on_crew_status_changed(what_changed, new_value):
	match what_changed:
		"sanity":
			sanity.frame = int((100 - new_value) / 25) # 0 to 4 frames, adjust if needed
		"oxygen":
			oxygen.frame = int((100 - new_value) / 20) # 0 to 5 frames, adjust if needed
		"character_state":
			_update_character_animation(new_value)
			
func _update_character_animation(state):
	idle_char.play(get_animation_name(state))

func get_animation_name(state):
	match state:
		Global.CharacterState.DEFAULT: return "default"
		Global.CharacterState.SOBER: return "sober"
		Global.CharacterState.DRUNK: return "drunk"
		Global.CharacterState.ANXIOUS: return "anxious"
		Global.CharacterState.SPOOK: return "spook"
		_: return "default"
			
			
func _process(delta):
	if visible and Global.engine_on:
		if rotating_left:
			Global.adjust_rotation(-30 * delta)  # Rotate left at 90 degrees per second
			
		if rotating_right:
			Global.adjust_rotation(30 * delta)   # Rotate right
			
		if moving_up:
			Global.move_direction(Vector3(0, 0, 1) * delta)    # Move up faster
			
		if moving_down:
			Global.move_direction(Vector3(0, 0, -1) * delta)
			
		if moving_forward:
			Global.move_direction(Vector3(0, 1, 0) * delta)
			
		if moving_backward:
			Global.move_direction(Vector3(0, -1, 0) * delta)
			
		# Compass expects 12 frames: 0=N, 3=E, 6=S, 9=W
		var angle = fmod(Global.current_rotation, 360.0)
		var frame = int((angle / 30.0) + 0.5) % 12
		compass.frame = frame
		
		if helm_status.text == "Border Reached!":
			if not border_reached_sfx.playing:
				border_reached_sfx.play()
		else:
			if border_reached_sfx.playing:
				border_reached_sfx.stop()

