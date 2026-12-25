@tool
extends Control

## A straight dotted rule. Used for the nickname underline and the
## vertical divider on the create/join screen.

@export var line_color: Color = Color("487e3c"):
	set(value):
		line_color = value
		queue_redraw()
@export var thickness: float = 2.3:
	set(value):
		thickness = value
		queue_redraw()
@export var dash_length: float = 2.3:
	set(value):
		dash_length = value
		queue_redraw()
@export var gap_length: float = 6.8:
	set(value):
		gap_length = value
		queue_redraw()
@export var vertical: bool = false:
	set(value):
		vertical = value
		queue_redraw()


func _draw() -> void:
	var total := size.y if vertical else size.x
	var cursor := 0.0
	while cursor < total:
		var end := minf(cursor + dash_length, total)
		var a: Vector2
		var b: Vector2
		if vertical:
			a = Vector2(size.x * 0.5, cursor)
			b = Vector2(size.x * 0.5, end)
		else:
			a = Vector2(cursor, size.y * 0.5)
			b = Vector2(end, size.y * 0.5)
		draw_line(a, b, line_color, thickness, true)
		# Round caps make the design's dotted strokes sit softly on the fabric.
		draw_circle(a, thickness * 0.5, line_color)
		draw_circle(b, thickness * 0.5, line_color)
		cursor += dash_length + gap_length
