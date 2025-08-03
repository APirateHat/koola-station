extends Node3D

@export var camera : Camera3D
var camera_rotation = 0

func _process(delta: float) -> void:
	camera.rotation_degrees.z = camera_rotation#2 * delta
	$DirectionalLight3D.rotation_degrees.y += 1 * delta
