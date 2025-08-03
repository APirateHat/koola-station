extends Node2D

@export var id = 0

func show_icon(value:bool):
	$Polygon2D.visible = value
