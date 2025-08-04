extends Control

@onready var end_state : Label = $AspectRatioContainer/MarginContainer/VBoxContainer/end_state
@onready var description : Label = $AspectRatioContainer/MarginContainer/VBoxContainer/description

func _ready():
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed():
	if visible:
		if Global.win_status == 1:
			end_state.text = "YOU WIN"
			description.text = "You found the weird junk. Time to stumble back to the bar."

		elif Global.win_status == -1:
			end_state.text = "SCARED OVER"
			description.text = "You panicked so hard, you forgot how to breathe. Classic."

		elif Global.win_status == -2:
			end_state.text = "NO AIR, NO CARE"
			description.text = "You ran out of O2... again. Should've packed less rum, more tanks."
