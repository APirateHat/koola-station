extends Area2D

var port_id : int
var speed = 10
var ready_to_dock = true

signal docked(index)
signal failed_docking(index)

func _ready() -> void:
	speed = randf_range(5, 25)
	$Timer.start(randf_range(0.5, 1))

func _process(delta: float) -> void:
	position.y += speed * delta

func _on_area_entered(area: Area2D) -> void:
	if ready_to_dock:
		if area.is_in_group("Port"):
			if area.id == port_id:
				print("Correct port")
				docked.emit(port_id - 1)
				queue_free()
			else:
				print("Wrong port")
				failed_docking.emit(port_id - 1)
				port_id = 0
				ready_to_dock = false
		if area.is_in_group("Station"):
			failed_docking.emit(port_id - 1)
			port_id = 0
			ready_to_dock = false


func _on_timer_timeout() -> void:
	pass # Replace with function body.
	$Timer.start(randf_range(0.5, 1))
	speed = randf_range(5, 10)
