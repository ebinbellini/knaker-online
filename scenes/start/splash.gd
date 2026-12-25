extends Control

var start = preload("res://scenes/start/start.tscn")


func go_to_start():
	get_tree().get_root().add_child(start.instantiate())
	queue_free()
