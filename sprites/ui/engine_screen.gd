extends Control

signal close_requested

# touch contols
@onready var touch_controlls : CanvasLayer = $"../../touch_controlls"

# buttons
@onready var check_button : CheckButton = $ImageScreenBg/CheckButton
@onready var add_speed : TextureButton = $ImageScreenBg/AddSpeed
@onready var minus_speed : TextureButton = $ImageScreenBg/MinusSpeed
@onready var close_btn : TextureButton = $CloseBtn

# output displays
@onready var engine_status_toggled : Label = $EngineStatus
@onready var engine_status_max_speed : Label = $EngineStatus2

# highlight
@onready var highlight_poster : PointLight2D = $"../../Lights/HighlightPoster"
@onready var highlight_engine : PointLight2D = $"../../Lights/HighlightEngine"
@onready var highlight_helm : PointLight2D = $"../../Lights/HighlightHelm"

# SFX
@onready var ambience_1 : AudioStreamPlayer2D = $"../../Audio/SFX/Ambience1"
@onready var lever_up_sfx : AudioStreamPlayer2D = $lever_up_sfx
@onready var click_sfx : AudioStreamPlayer2D = $"../../Audio/SFX/ClickSFX"
@onready var lever_down_sfx : AudioStreamPlayer2D = $lever_down_sfx

# lever animation
@onready var lever :AnimatedSprite2D = $ImageScreenBg/Lever

var helm_opened : bool = false 

func _ready():
	lever.play("toggle_off")
	hide()
	Global.ship_state_changed.connect(_on_ship_state_changed)
	check_button.toggled.connect(_on_engine_toggled)
	add_speed.pressed.connect(_on_add_speed)
	minus_speed.pressed.connect(_on_minus_speed)
	close_btn.pressed.connect(close)  
	
	set_process_input(false)
	
	# Initialize UI state
	_update_display()
	check_button.button_pressed = Global.engine_on
	visibility_changed.connect(show_highlight)
	highlight_helm.hide()
	
func show_highlight():
	if visible:
		highlight_poster.hide()
		if Global.engine_on:
			highlight_engine.hide()

func _on_ship_state_changed(what_changed, new_value):
	match what_changed:
		"max_speed":
			engine_status_max_speed.text = ("%d" % new_value) + " km/h"
		"engine_on":
			check_button.button_pressed = new_value
			engine_status_toggled.text = ("ON" if new_value else "OFF")
			_update_button_states()
		"current_speed":
			_update_current_speed_display(new_value)  

func _update_current_speed_display(new_speed):
	# Example: you can show it somewhere
	engine_status_max_speed.text = ("%0.1f" % new_speed) + " km/h"

func _update_button_states():
	add_speed.disabled = !Global.engine_on
	minus_speed.disabled = !Global.engine_on

func _on_engine_toggled(button_pressed):
	Global.engine_on = button_pressed
	
	if button_pressed:
		# Engine turned ON → animate from frame 0 to 4
		lever.play("toggle_on")
		lever_down_sfx.stop()
		lever_up_sfx.play()
		fade_audio_in(ambience_1)
		highlight_engine.hide()
		if not helm_opened:
			highlight_helm.show()
			helm_opened = true

	else:
		# Engine turned OFF → animate from frame 4 to 0
		lever.play("toggle_off")
		lever_up_sfx.stop()
		lever_down_sfx.play()
		fade_audio_out(ambience_1)
		
# Fade in audio over time
func fade_audio_in(audio_stream: AudioStreamPlayer2D):
	# Store the original volume for reference
	var original_volume_db = audio_stream.volume_db
	
	# Start at very low volume
	audio_stream.volume_db = -80.0
	audio_stream.play()
	
	# Create a tween for the fade in
	var tween = create_tween()
	tween.tween_property(audio_stream, "volume_db", original_volume_db, 2.0)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)

# Fade out audio over time and stop when complete
func fade_audio_out(audio_stream: AudioStreamPlayer2D):
	# Store the current volume
	var start_volume_db = audio_stream.volume_db
	
	# Create a tween for the fade out
	var tween = create_tween()
	tween.tween_property(audio_stream, "volume_db", -80.0, 2.0)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	
	# Connect to tween finished signal to stop audio
	tween.finished.connect(func():
		audio_stream.stop()
		# Reset the volume for next time
		audio_stream.volume_db = start_volume_db
	)
func _on_add_speed():
	click_sfx.play()
	if Global.engine_on:
		Global.max_speed = min(Global.max_speed + 5.0, 56.0)
		Global.target_speed = Global.max_speed  # Immediately ramp to new max

func _on_minus_speed():
	click_sfx.play()
	if Global.engine_on:
		Global.max_speed = max(Global.max_speed - 5.0, 10.0)
		Global.target_speed = min(Global.target_speed, Global.max_speed)

func _update_display():
	# Update engine status text
	if engine_status_toggled:
		engine_status_toggled.text = ("ON" if Global.engine_on else "OFF")
	
	# Update max speed display
	if engine_status_max_speed:
		engine_status_max_speed.text = ("%d" % Global.max_speed) + " km/h"
	
	# Disable speed buttons when engine is off
	if add_speed:
		add_speed.disabled = !Global.engine_on
	if minus_speed:
		minus_speed.disabled = !Global.engine_on

func _input(event: InputEvent):
	
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_requested.emit()
	
	if event.is_action_pressed("increase_throttle"):
		Global.set_throttle(min(Global.target_speed/Global.max_speed * 100 + 10, 100))
	elif event.is_action_pressed("decrease_throttle"):
		Global.set_throttle(max(Global.target_speed/Global.max_speed * 100 - 10, 0))

func close():
	close_requested.emit()
