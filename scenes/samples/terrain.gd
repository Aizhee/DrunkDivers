extends Node3D

var item_node = preload("res://scenes/item.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	var instance = item_node.instantiate()
	add_child(instance)

