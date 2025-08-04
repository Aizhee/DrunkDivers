extends Control

signal close_requested

@onready var touch_controlls : CanvasLayer = $"../../touch_controlls"
@onready var highlight_poster : PointLight2D = $"../../Lights/HighlightPoster"
@onready var highlight_engine : PointLight2D = $"../../Lights/HighlightEngine"
@onready var close_btn : TextureButton = $CloseBtn

var engine_toggled : bool = false 

func _ready():
	hide()  # Start hidden
	set_process_input(false)
	highlight_engine.hide()
	close_btn.pressed.connect(close)
	visibility_changed.connect(show_highlight)

func show_highlight():
	if visible:
		highlight_poster.hide()
		if not Global.engine_on and not engine_toggled:
			highlight_engine.show()
			engine_toggled = true

func _input(event: InputEvent):
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_requested.emit()

func close():
	# Public method to close the screen
	close_requested.emit()
