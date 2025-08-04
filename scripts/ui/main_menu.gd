extends Control

enum Menu { MAIN_MENU, SETTINGS_MENU, ABOUT_MENU, DIFFICULTY_MENU }

@export var start_button: Button
@export var settings_button: Button
@export var about_button: Button
@export var exit_button: Button
@onready var music = $"../../../../Music"

@export var main_menu_container: Control
@export var settings_menu_container: Control
@export var about_menu_container: Control
@export var difficulty_menu_container: Control

@export var panel: Control

var current_menu: Menu = Menu.MAIN_MENU
var screen_width : int = 0 
var screen_height : int = 0 

func _ready():
	@warning_ignore("narrowing_conversion")
	screen_width = get_viewport_rect().size.x
	@warning_ignore("narrowing_conversion")
	screen_height = get_viewport_rect().size.y
	music.play()
	_connect_buttons()

func _connect_buttons():
	start_button.pressed.connect(_on_start_button_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	about_button.pressed.connect(_on_about_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func _on_start_button_pressed():
	change_menu(Menu.DIFFICULTY_MENU)

func _on_exit_pressed():
	get_tree().quit()

func _on_settings_pressed():
	change_menu(Menu.SETTINGS_MENU)

func _on_about_pressed():
	change_menu(Menu.ABOUT_MENU)

func _on_return_main_menu_button_pressed():
	change_menu(Menu.MAIN_MENU)

func change_menu(new_menu: Menu):
	current_menu = new_menu
	var target_position := Vector2.ZERO
	
	match new_menu:
		Menu.MAIN_MENU:
			target_position = Vector2(0, 0)
		Menu.SETTINGS_MENU:
			target_position = Vector2(-screen_width, 0)
		Menu.ABOUT_MENU:
			target_position = Vector2(screen_width, 0)
		Menu.DIFFICULTY_MENU:
			target_position = Vector2(0, -screen_height)
	
	var tween := create_tween()
	tween.tween_property(panel, "position", target_position, 0.4)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
