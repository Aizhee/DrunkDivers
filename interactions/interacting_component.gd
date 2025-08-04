extends Node2D

@onready var interact_label = $InteractLabel
@onready var interact_btn: TouchScreenButton = get_node("/root/main_game/touch_controlls/InteractBtn")

var current_interactions := []
var can_interact := true
var is_mobile := OS.has_feature("mobile") or OS.has_feature("web_mobile")

func _ready():
	interact_label.hide()
	interact_btn.hide()
	interact_btn.pressed.connect(_on_interact_btn_pressed)

func _input(event):
	if event.is_action_pressed("interact") and can_interact:
		if current_interactions:
			start_interaction()
			
func _on_interact_btn_pressed():
	if can_interact and current_interactions:
		start_interaction()
		
func start_interaction():
	can_interact = false
	hide_ui()
	
	await current_interactions[0].interact.call()
	
	can_interact = true
	update_ui_visibility()  # Make sure UI reappears after interaction

func _process(_delta):
	update_ui_visibility()

func update_ui_visibility():
	if current_interactions.is_empty() or not can_interact:
		hide_ui()
		return
	
	current_interactions.sort_custom(_sort_by_nearest)
	var nearest = current_interactions[0]
	
	if nearest.is_interactable:
		interact_label.text = nearest.interact_name
		interact_label.show()
		interact_btn.show()
	else:
		hide_ui()

func hide_ui():
	interact_label.hide()
	interact_btn.hide()

func _sort_by_nearest(a, b):
	var a_dist = global_position.distance_squared_to(a.global_position)
	var b_dist = global_position.distance_squared_to(b.global_position)
	return a_dist < b_dist

func _on_interact_range_area_entered(area):
	if not current_interactions.has(area):
		current_interactions.append(area)

func _on_interact_range_area_exited(area):
	current_interactions.erase(area)
