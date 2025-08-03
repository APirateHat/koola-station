extends Node2D

@export var station : Area2D
var station_speeds = [2, 5, 8, 12]
var station_ui_speed = [25, 50, 75, 100]
var speed = 0
var station_speed_index = 0

var acceleration_speed = 2

var ambience_pitches = [1.0, 1.2, 1.4, 1.6]

@export var space : Node3D
@export var ship : PackedScene#Area2D
var current_ship : Area2D

var credits = 3

var audio_manager = AudioManager.new()

func _ready() -> void:
	pass
	#_number_tween()
	add_child(audio_manager)
	display_credits(0)

func _process(delta: float) -> void:
	if speed < station_speeds[station_speed_index]:
		speed += acceleration_speed * delta
	if speed > station_speeds[station_speed_index]:
		speed -= acceleration_speed * delta
	station.rotation_degrees += speed * delta
	space.camera_rotation = station.rotation_degrees
	if station.rotation_degrees >= 360:
		station.rotation_degrees = 0
	
	#ship.position.y += 15 * delta
	_canvas_rumble(0.1 * station_speed_index * 2)

func set_port(space_ship):
	var id = randi_range(1, 6)
	space_ship.port_id = id
	station.set_station_point(id)
	print(id)

func spawn_ship():
	var s = ship.instantiate()
	$Ships.add_child.call_deferred(s)
	s.docked.connect(_ship_docked)
	s.failed_docking.connect(_wrong_port)
	set_port(s)
	current_ship = s
	audio_manager.play_audio(load("res://audio/sfx/moneyGet2.wav"))
	%IncomingShipLabel.show()
	%AnimationPlayer.play("blink")
	 
func _ship_docked(index):
	display_credits(1)
	$Camera2D.set_shake(0.5, 5)
	%IncomingShipLabel.hide()
	%AnimationPlayer.stop()
	audio_manager.play_audio(load("res://audio/sfx/moneyGet3.wav"))
	audio_manager.play_audio(load("res://audio/sfx/ship_docking.ogg"))
	print("Ship docked" , index)
	#$Camera2D.set_shake(2, 2)
	station.hide_station_point(index)
	await get_tree().create_timer(randf_range(1, 10)).timeout
	spawn_ship()

func _wrong_port(index):
	display_credits(-1)
	var label = Label.new()
	label.text = "docking failed"
	label.label_settings = load("res://theme/label_setting.tres")
	$CanvasLayerUnder/MarginContainer/VBoxContainer.add_child(label)
	%IncomingShipLabel.hide()
	%AnimationPlayer.stop()
	station.hide_station_point(index)
	await get_tree().create_timer(randf_range(1, 10)).timeout
	label.queue_free()
	spawn_ship()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		spawn_ship()


func _on_button_up_pressed() -> void:
	if station_speed_index < station_speeds.size() -1:
		_number_tween_up(station_ui_speed[station_speed_index], station_ui_speed[station_speed_index + 1])
		station_speed_index += 1
		print(station_speed_index)
		change_pitch($Ambience, ambience_pitches[station_speed_index])


func _on_button_down_pressed() -> void:
	if station_speed_index > 0:
		_number_tween_down(station_ui_speed[station_speed_index], station_ui_speed[station_speed_index - 1])
		station_speed_index -= 1
		print(station_speed_index)
		change_pitch($Ambience, ambience_pitches[station_speed_index])

func _canvas_rumble(strength):
	var rumble = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	$CanvasLayerUnder.offset = rumble * strength
	$CanvasLayer.offset = rumble * strength
	$Camera2D.rumble(rumble, strength)

func canvas_shake(strength):
	var rumble = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	$CanvasLayerUnder.offset = rumble * strength
	$CanvasLayer.offset = rumble * strength

func _number_tween_up(from:int, to:int):
	var current_number = from
	var next_number = to
	while current_number < next_number:
		await get_tree().create_timer(0.05).timeout
		current_number += 1
		#print(current_number)
		%SpinLabel.text = str(current_number) + "%"

func _number_tween_down(from:int, to:int):
	var current_number = from
	var next_number = to
	print("from ", current_number)
	print("to ", next_number)
	while current_number > next_number:
		await get_tree().create_timer(0.05).timeout
		current_number -= 1
		#print(current_number)
		%SpinLabel.text = str(current_number) + "%"
	
func display_credits(value:int):
	credits += value
	%CreditsLabel.text = str(credits)
	if credits < 0:
		print("Game Over")
		%PanelGameOver.show()

func _on_ui_start_game() -> void:
	#pass # Replace with function body.
	await get_tree().create_timer(2).timeout
	spawn_ship()

func change_pitch(audio_player: AudioStreamPlayer, pitch:float):
	var tween = get_tree().create_tween()
	tween.tween_property(audio_player, "pitch_scale", pitch, 0.5)

func add_msg(msg:String):
	var label = Label.new()
	label.text = msg
	label.label_settings = load("res://theme/label_setting.tres")
	$CanvasLayerUnder/MarginContainer/VBoxContainer.add_child(label)
	await get_tree().create_timer(1.0).timeout
	label.queue_free()

func port_request(old_id, space_ship):
	print("old ", old_id)
	while true:
		var id = randi_range(1, 6)
		if id == old_id:
			print("same id")
			id = randi_range(1, 6)
		else:
			space_ship.port_id = id
			station.set_station_point(id)
			print("new ",id)
			break

func _on_button_port_pressed() -> void:
	if credits > 0:
		if current_ship != null:
			display_credits(-1)
			station.hide_station_point(current_ship.port_id - 1)
			await add_msg("request port")
			#set_port(current_ship)
			port_request(current_ship.port_id, current_ship)


func _on_retry_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_space.tscn")
