extends Control

@onready var ship_interactible : Area2D = $"ShipInteractible"
@onready var helm_interactible : Area2D = $"HelmInteractible"
@onready var camera_interactible : Area2D = $"CameraInteractible"
@onready var poster_interactible : Area2D = $"PosterInteractible"

@onready var helm_screen : Control = $"../ui/helm_screen"
@onready var image_screen : Control = $"../ui/image_screen"
@onready var engine_screen : Control = $"../ui/engine_screen"
@onready var end_screen : Control = $"../ui/end_screen"
@onready var tutorial_poster : Control = $"../ui/tutorial_poster"

@onready var touch_controlls : CanvasLayer = $"../touch_controlls"
@onready var player : FloatingController = $"../platformer_character"
@onready var footstep : AudioStreamPlayer2D = $"../platformer_character/FootstepAudio"

@onready var platformer_character : AnimatedSprite2D = $"../platformer_character/AnimatedSprite2D"

signal screen_opened
signal screen_closed

var current_screen : Control = null

func _ready():
	# Initialize all screens as hidden
	helm_screen.hide()
	image_screen.hide()
	engine_screen.hide()
	end_screen.hide() 
	tutorial_poster.hide()
	
	# Connect interaction callbacks
	ship_interactible.interact = _on_interact_engine
	helm_interactible.interact = _on_interact_helm
	camera_interactible.interact = _on_interact_image
	poster_interactible.interact = _on_interact_poster
	
	# Connect to each screen's close signal
	helm_screen.close_requested.connect(_on_screen_closed.bind(helm_screen))
	image_screen.close_requested.connect(_on_screen_closed.bind(image_screen))
	engine_screen.close_requested.connect(_on_screen_closed.bind(engine_screen))
	tutorial_poster.close_requested.connect(_on_screen_closed.bind(tutorial_poster))

func _on_interact_helm():
	show_screen(helm_screen)

func _on_interact_image():
	show_screen(image_screen)

func _on_interact_engine():
	show_screen(engine_screen)

func _on_interact_poster():
	show_screen(tutorial_poster)
	
func show_screen(screen: Control):
	# Hide current screen if one is open
	if current_screen:
		current_screen.hide()
	
	# Show new screen
	screen.show()
	current_screen = screen
	
	# Disable player movement
	if player:
		footstep.stop()
		player._set_physics_process(false)
		player._set_process_input(false)
	
	# Hide touch controls
	touch_controlls.hide()
	
	emit_signal("screen_opened")

func _on_screen_closed(screen: Control):
	if current_screen == screen:
		screen.hide()
		current_screen = null
		
		# Re-enable player movement
		if player:
			player._set_process_input(true)
			player._set_physics_process(true)
		
		# Show touch controls
		touch_controlls.show()
		
		emit_signal("screen_closed")
		
	if Global.win_status > 0:
		touch_controlls.hide()
		end_screen.show()
	

func _unhandled_input(event):
	# Allow closing screens with ESC key
	if event.is_action_pressed("ui_cancel"):
		if current_screen:
			current_screen.hide()
			_on_screen_closed(current_screen)

func _process(_delta):
	if Global.win_status < 0:
		if current_screen:
			current_screen.hide()
			_on_screen_closed(current_screen)
		touch_controlls.hide()
		end_screen.show()
