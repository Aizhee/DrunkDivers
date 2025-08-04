@tool
@icon("res://addons/touch_joystick/joystick.png")
extends Node2D

signal direction

@export_group("Base Params")
@export var base_color : Color:
	set(value):
		queue_redraw()
		base_color = value

@export var size: float = 32:
	set(value):
		size = value
		queue_redraw()

@export_range(2,6,0.1) var knob_ratio: float = 4:
	set(value):
		knob_ratio = value
		queue_redraw()

@export_group("Input Actions")
@export var left: StringName = ""
@export var right: StringName = ""
@export var up: StringName = ""
@export var down: StringName = ""

@onready var animated_sprite_2d = $"../AnimatedSprite2D"

var _active_touch_index: int = -1  # Track the active touch index
var knob_position: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		var is_within_joystick := ((touch.position - position) / size).length() < 1
		
		if touch.pressed and is_within_joystick:
			# Start tracking this touch index
			_active_touch_index = touch.index
			_process_input(event, touch.position)
		elif _active_touch_index == touch.index and not touch.pressed:
			# Release the tracked touch
			_process_input(event, touch.position)
			_active_touch_index = -1  # Reset active touch

	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _active_touch_index:
			_process_input(event, drag.position)

func _ready() -> void:
	animated_sprite_2d.frame = 0
	direction.connect(_on_direction)

func _process_input(event: InputEvent, pos: Vector2) -> void:
	if _active_touch_index == -1:
		return  # No active touch to process

	var knob_pos = pos - position
	if event is InputEventScreenTouch and not event.pressed:
		# Handle touch release
		knob_position = Vector2.ZERO
		direction.emit(Vector2.ZERO)
		queue_redraw()
		return

	var _direction_vector := (knob_pos / size).clamp(Vector2(-1, -1), Vector2(1, 1))
	knob_position = knob_pos.limit_length(size)
	direction.emit(_direction_vector)
	queue_redraw()

# Rest of the code (_on_direction, _draw) remains the same as original
func _on_direction(dir: Vector2) -> void:
	# Horizontal movement
	if dir.x < 0:
		Input.action_press(left, abs(dir.x))
		Input.action_release(right)
	elif dir.x > 0:
		Input.action_press(right, abs(dir.x))
		Input.action_release(left)
	else:
		Input.action_release(left)
		Input.action_release(right)

	# Vertical movement
	if dir.y < 0:
		Input.action_press(up, abs(dir.y))
		Input.action_release(down)
	elif dir.y > 0:
		Input.action_press(down, abs(dir.y))
		Input.action_release(up)
	else:
		Input.action_release(up)
		Input.action_release(down)

	# Update AnimatedSprite2D frame based on direction
	if dir == Vector2.ZERO:
		animated_sprite_2d.frame = 0
	else:
		var angle_rad = dir.angle()
		var angle_deg = rad_to_deg(angle_rad)
		if angle_deg < 0:
			angle_deg += 360
		var sector = int((angle_deg + 22.5) / 45) % 8
		var frame_mapping = [3, 4, 5, 6, 7, 8, 1, 2]
		animated_sprite_2d.frame = frame_mapping[sector]

func _draw() -> void:
	var center: Vector2 = Vector2(0,0)
	var radius:float = size
	var color: Color = Color(base_color, 0.0)
	draw_circle(center, radius, color)
	draw_circle(center, radius, color)
	draw_circle(knob_position, radius/knob_ratio, color)
