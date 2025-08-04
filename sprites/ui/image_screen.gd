extends Control

signal close_requested

@onready var touch_controlls : CanvasLayer = $"../../touch_controlls"
@onready var close_btn : TextureButton = $CloseBtn
@onready var display_image : TextureRect = $ImageScreenBg/Image  # Renamed to avoid confusion with Image class
@onready var sub_viewport : SubViewport = $ImageScreenBg/SubViewport
@onready var generate_image_btn : TextureButton = $ImageScreenBg/GenerateImageBtn

@onready var take_picture_sound : AudioStreamPlayer = $ImageScreenBg/TakePictureSound
@onready var click_sfx :  AudioStreamPlayer2D = $"../../Audio/SFX/ClickSFX"

var is_generating : bool = false  # Flag to prevent multiple generation requests

func _ready():
	hide()  # Start hidden
	set_process_input(false)
	close_btn.pressed.connect(close)
	generate_image_btn.pressed.connect(generate_image)

func _input(event: InputEvent):
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_requested.emit()

func generate_image():
	if is_generating:
		return  # Prevent multiple generations
		
	is_generating = true
	
	# Disable the generate button while processing
	generate_image_btn.disabled = true
	
	click_sfx.play()
	take_picture_sound.play()
	
	# Create and start a timer for delay
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 1  # Half-second delay for capture (adjust as needed)
	timer.one_shot = true
	timer.timeout.connect(func():
		# This runs after the delay
		freeze_viewport()
		
		# Create another short delay before re-enabling button
		var cleanup_timer = Timer.new()
		add_child(cleanup_timer)
		cleanup_timer.wait_time = 0.5
		cleanup_timer.one_shot = true
		cleanup_timer.timeout.connect(func():
			# Hide any loading indicator
			# $LoadingSpinner.hide()
			
			# Re-enable the generate button
			generate_image_btn.disabled = false
			is_generating = false
			
			# Remove the cleanup timer
			cleanup_timer.queue_free()
		)
		cleanup_timer.start()
		
		# Remove the timer
		timer.queue_free()
	)
	timer.start()

func freeze_viewport():
	var texture = sub_viewport.get_texture()
	var img = texture.get_image()
	
	var frozen_texture = ImageTexture.create_from_image(img)
	display_image.texture = frozen_texture

func close():
	# Public method to close the screen
	close_requested.emit()
