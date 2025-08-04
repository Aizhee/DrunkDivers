extends Button


func _pressed():
	Global.reset()
	get_tree().change_scene_to_file("res://scenes/samples/main_menu.tscn")
