extends Button

@export var pause_menu: PauseMenu

func _ready():
	pressed.connect(_on_pressed)

func _on_pressed():
	if pause_menu:
		pause_menu.is_paused.value = true
