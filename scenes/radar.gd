# Radar.gd
extends Node2D

@onready var map = $Map
@onready var camera_2d = $Player/CameraRadar

const SHIP_SPEED = 200
const CAMERA_ZOOM = 1
const SCAN_COLOR = Color(0, 1, 0, 0.8)
const DETECTION_DISTANCE = 500
const DETECTION_ANGLE_TOLERANCE = 5.0
const FADE_RATE = 1
const SWEEP_SPEED = 180  # Degrees per second

var ship_position: Vector2
var ship_rotation: float = 0.0
var sweep_angle: float = 0.0
var detected_points = []

func _ready():
	camera_2d.make_current()

