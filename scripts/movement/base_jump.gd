class_name BaseJump
extends Resource  # or extends something else if needed

@export var jump_speed = 300.0

var controller : FloatingController

func register(floating_controller : FloatingController):
	controller = floating_controller
	controller.on_jump_start.connect(_start_jump)
	controller.on_jump_end.connect(_end_jump)

func unregister():
	controller.on_jump_start.disconnect(_start_jump)
	controller.on_jump_end.disconnect(_end_jump)

func _start_jump():
	controller.velocity.y = -jump_speed

func _end_jump():
	if controller.velocity.y <= 0:
		controller.velocity.y = 0
