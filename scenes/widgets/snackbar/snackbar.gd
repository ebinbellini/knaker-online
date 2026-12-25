extends Control


const color: Color = Color(0.08, 0.08, 0.08)

var tween: Tween = null
@onready var label = get_node("Label")

var is_ready: bool = false


func _ready():
	tween = create_tween()
	tween.tween_property(self, "position",
		Vector2(272, 500), .4).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.finished.connect(done_moving)
	set_process(true)

	is_ready = true


func _process(_delta):
	# Redraw while moving
	queue_redraw()


func done_moving():
	set_process(false)


func _draw():
	# Draw rounded corners
	draw_circle_arc_poly(Vector2(size.x - 10, 10), 10, 0, 90)
	draw_circle_arc_poly(Vector2(size.x - 10, size.y - 10), 10, 90, 180)
	draw_circle_arc_poly(Vector2(10, size.y - 10), 10, 180, 270)
	draw_circle_arc_poly(Vector2(10, 10), 10, 270, 360)

	# Draw the rest
	var rects = [
		Rect2(Vector2(10, 0), Vector2(size.x-20, 10)),
		Rect2(Vector2(0, 10), Vector2(size.x, size.y-20)),
		Rect2(Vector2(10, size.y-10), Vector2(size.x-20, 10))
	]
	for rect in rects:
		draw_rect(rect, color)


func draw_circle_arc_poly(center, radius, angle_from, angle_to):
	var nb_points = 48
	var points_arc = PackedVector2Array()
	points_arc.append(center)
	var colors = PackedColorArray([color])

	for i in range(nb_points + 1):
		var angle_point = deg_to_rad(angle_from + i * (angle_to - angle_from) / nb_points - 90)
		points_arc.append(center + Vector2(cos(angle_point), sin(angle_point)) * radius)
	draw_polygon(points_arc, colors)


func leave_scene():
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween()
	tween.tween_property(self, "position",
		Vector2(272, 605), .4).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	tween.finished.connect(queue_free)
	set_process(true)


func display_text(text):
	label.set_text(text)
