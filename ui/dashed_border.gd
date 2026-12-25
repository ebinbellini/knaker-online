@tool
extends Control

## A dashed rectangular outline, used to frame the room-code field.

@export var line_color: Color = Color("487e3c"):
	set(value):
		line_color = value
		queue_redraw()
@export var thickness: float = 3.4:
	set(value):
		thickness = value
		queue_redraw()
@export var dash_length: float = 3.4:
	set(value):
		dash_length = value
		queue_redraw()
@export var gap_length: float = 10.2:
	set(value):
		gap_length = value
		queue_redraw()


func _draw() -> void:
	var inset := thickness * 0.5
	var corners := [
		Vector2(inset, inset),
		Vector2(size.x - inset, inset),
		Vector2(size.x - inset, size.y - inset),
		Vector2(inset, size.y - inset),
	]
	for i in 4:
		_draw_dashed_edge(corners[i], corners[(i + 1) % 4])


func _draw_dashed_edge(from: Vector2, to: Vector2) -> void:
	var length := from.distance_to(to)
	if length <= 0.0:
		return
	var direction := (to - from) / length
	var cursor := 0.0
	while cursor < length:
		var end := minf(cursor + dash_length, length)
		var a := from + direction * cursor
		var b := from + direction * end
		draw_line(a, b, line_color, thickness, true)
		draw_circle(a, thickness * 0.5, line_color)
		draw_circle(b, thickness * 0.5, line_color)
		cursor += dash_length + gap_length
