extends Control

@export var master_slider : Slider
@export var music_slider : Slider
@export var sfx_slider : Slider
@export var sensitivity_slider : Slider

@onready var master_bus = AudioServer.get_bus_index('Master')
@onready var music_bus = AudioServer.get_bus_index('Music')
@onready var sfx_bus = AudioServer.get_bus_index('SFX')

const CONFIG_FILE_PATH = "user://settings.cfg"
var config = ConfigFile.new()

func _enter_tree():
	master_slider.value_changed.connect(_on_master_audio_value_changed)
	music_slider.value_changed.connect(_on_music_audio_value_changed)
	sfx_slider.value_changed.connect(_on_sfx_audio_value_changed)
	sensitivity_slider.value_changed.connect(_on_sensitivity_value_changed)

func _exit_tree():
	master_slider.value_changed.disconnect(_on_master_audio_value_changed)
	music_slider.value_changed.disconnect(_on_music_audio_value_changed)
	sfx_slider.value_changed.disconnect(_on_sfx_audio_value_changed)
	sensitivity_slider.value_changed.disconnect(_on_sensitivity_value_changed)

func _ready():
	load_settings()
	
	# Apply loaded settings or use current values
	master_slider.value = db_to_linear(AudioServer.get_bus_volume_db(master_bus))
	music_slider.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus))
	sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus))
	
	sensitivity_slider.value = Global.sensitivity
	

func _on_sensitivity_value_changed(value):
	Global.sensitivity = value
	save_settings()
	
func _on_master_audio_value_changed(value):
	AudioServer.set_bus_volume_db(
		master_bus,
		linear_to_db(value)
	)
	save_settings()

func _on_sfx_audio_value_changed(value):
	AudioServer.set_bus_volume_db(
		sfx_bus,
		linear_to_db(value)
	)
	save_settings()

func _on_music_audio_value_changed(value):
	AudioServer.set_bus_volume_db(
		music_bus,
		linear_to_db(value)
	)
	save_settings()

func save_settings():
	# Audio settings
	config.set_value("audio", "master", master_slider.value)
	config.set_value("audio", "music", music_slider.value)
	config.set_value("audio", "sfx", sfx_slider.value)
	
	# Gameplay settings
	config.set_value("gameplay", "sensitivity", sensitivity_slider.value)
	
	# Save to file
	var error = config.save(CONFIG_FILE_PATH)
	if error != OK:
		print("Failed to save settings: ", error)

func load_settings():
	var error = config.load(CONFIG_FILE_PATH)
	
	if error != OK:
		print("No settings file found, using defaults")
		return
		
	# Audio settings (with defaults if not found)
	var master_value = config.get_value("audio", "master", 1.0)
	var music_value = config.get_value("audio", "music", 0.77)
	var sfx_value = config.get_value("audio", "sfx", 0.95)
	
	# Apply loaded audio settings
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(master_value))
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(music_value))
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(sfx_value))
	
	# Gameplay settings
	var sensitivity = config.get_value("gameplay", "sensitivity", 85)  # 
	Global.sensitivity = sensitivity
