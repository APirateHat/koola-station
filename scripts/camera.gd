extends Camera2D

var shake_amount : float
var shake : bool

#signal camera_shake(duration, strength)

func _process(delta: float) -> void:
	if shake == true:
		_shake_camera()
		get_parent().canvas_shake(shake_amount)
		

func _shake_camera():
		offset.x = randf_range(-1.0, 1.0) * shake_amount
		offset.y = randf_range(-1.0, 1.0) * shake_amount


func set_shake(duration, strength):
	shake_amount = strength
	shake = true
	$ShakeTimer.start(duration)
	

func rumble(random_value, strength):
	offset = random_value * strength


func _on_shake_timer_timeout() -> void:
	shake = false
	offset = Vector2(0, 0)
