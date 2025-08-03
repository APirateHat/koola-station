extends Area2D

@export var points : Array[Node2D]

func set_station_point(number:int):
	var point = points[number-1]#.pick_random()
	point.show_icon(true)

func hide_station_point(index: int):
	points[index].show_icon(false)
