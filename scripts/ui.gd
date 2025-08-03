extends Control

var audio_manager = AudioManager.new()

var click_audio = [load("res://audio/sfx/buttonPress1.wav"), load("res://audio/sfx/buttonPress2.wav"), 
load("res://audio/sfx/buttonPress3.wav"), load("res://audio/sfx/buttonPress4.wav"), load("res://audio/sfx/buttonPress5.wav")]

signal start_game

func _ready() -> void:
	%Panel.visible = true
	add_child(audio_manager)
	for button in %Buttons.get_children():
		if button is Button:
			button.mouse_entered.connect(_mouse_entered_button.bind(button))
			button.mouse_exited.connect(_mouse_exited_button.bind(button))
			button.pressed.connect(_on_button_pressed.bind(button))

func _mouse_entered_button(button:Button) -> void:
	button.modulate = Color(0.405, 0.405, 0.405)
	_button_animate(button, 0.02)

func _mouse_exited_button(button:Button):
	button.modulate = Color.WHITE

func _button_animate(button:Button, scale_amount: float = -0.05):
	button.pivot_offset.x = button.size.x
	#var original_scale = button.scale
	var tween = get_tree().create_tween()
	tween.tween_property(button, "scale", Vector2(1, 1) + Vector2(scale_amount, scale_amount), 0.1)
	tween.tween_property(button, "scale", Vector2(1, 1), 0.1)

func _on_button_pressed(button:Button):
	_button_animate(button)
	if button.get_index() == 0:
		audio_manager.play_audio(click_audio[0], 0.0, false)
	if button.get_index() == 1:
		audio_manager.play_audio(click_audio[2], 0.0, false)
	if button.get_index() == 2:
		audio_manager.play_audio(click_audio[3], 0.0, false)

func tween_tutorial():
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(%Panel, "position", Vector2(%Panel.position.x, 200), 0.2)
	tween.tween_property(%Panel, "position", Vector2(%Panel.position.x, -500), 0.2)
	tween.tween_callback(%Panel.hide)
	tween.tween_callback(tween.kill)

func _on_ok_button_pressed() -> void:
	pass # Replace with function body.
	tween_tutorial()
	start_game.emit()
	
