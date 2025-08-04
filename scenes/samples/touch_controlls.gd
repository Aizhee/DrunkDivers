extends CanvasLayer


func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		$"../ui/pause_menu".toggle_pause() 
		get_viewport().set_input_as_handled()  
