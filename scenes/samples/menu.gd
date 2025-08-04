extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	panel.position = Vector2(0, 0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


@export var panel: Control  # The "Panel" node that wraps Main Menu + Settings Menu

enum Menu {
	MAIN,
	SETTINGS
}

var current_menu: Menu = Menu.MAIN
var screen_width := get_viewport_rect().size.x


func change_menu(new_menu: Menu):
	current_menu = new_menu

	var target_x: int

	match new_menu:
		Menu.MAIN:
			target_x = 0
		Menu.SETTINGS:
			target_x = -screen_width

	var tween := create_tween()
	tween.tween_property(panel, "position:x", target_x, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_return_button_pressed():
	change_menu(Menu.MAIN)
