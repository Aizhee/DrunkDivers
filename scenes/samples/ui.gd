extends CanvasLayer

# Called when the node enters the scene tree for the first time.
func _ready():
	# Get references to both SubViewports
	var main_viewport = $image_screen/ImageScreenBg/SubViewport
	var helm_viewport = $helm_screen/ColorRect/SubViewportContainer/RadarSubViewport
	
	# Share the same World3D between both SubViewports
	helm_viewport.world_3d = main_viewport.world_3d
	
	# Access the radar camera from the main 3D scene
	var radar_cam = main_viewport.get_node("Terrain3D/RadarCamera")
	
	radar_cam.get_parent().remove_child(radar_cam)
	helm_viewport.add_child(radar_cam)
	radar_cam.current = true

