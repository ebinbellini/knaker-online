extends Button

## The flat green button with light corner brackets from the design.
## It draws itself so the bracket size follows the button height.

@export var button_label: String = "SUBMIT":
	set(value):
		button_label = value
		if is_node_ready():
			_apply_label()
@export var button_color: Color = Color("487e3c")
@export var bracket_color: Color = Color("ebf6e4")
@export var label_font: Font


@onready var label: Label = get_node("Label")


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if label_font != null:
		label.add_theme_font_override("font", label_font)
	_apply_label()
	resized.connect(_update_label_size)
	mouse_entered.connect(_on_visual_state_changed)
	mouse_exited.connect(_on_visual_state_changed)
	button_down.connect(_on_visual_state_changed)
	button_up.connect(_on_visual_state_changed)
	_update_label_size()


func _apply_label() -> void:
	if is_instance_valid(label):
		label.text = button_label


func _update_label_size() -> void:
	if is_instance_valid(label):
		var height := maxf(size.y, 8.0)
		label.add_theme_font_size_override("font_size", int(round(height * 0.436)))
		label.add_theme_color_override("font_color", bracket_color)
	queue_redraw()


func _on_visual_state_changed() -> void:
	queue_redraw()


func _draw() -> void:
	var alpha := 0.42 if disabled else 1.0
	var fill := Color(button_color, alpha)
	draw_rect(Rect2(Vector2.ZERO, size), fill)
	if size.x < 2.0 or size.y < 2.0:
		return

	var line_width := clampf(size.y * 0.05, 1.4, 3.0)
	var arm := clampf(size.y * 0.2, 5.0, 12.0)
	var colour := Color(bracket_color, alpha)
	if not disabled and is_hovered():
		colour = Color(1.0, 1.0, 1.0, 1.0)
	elif not disabled and button_pressed:
		colour = Color(bracket_color.darkened(0.12), 1.0)

	var left := line_width * 0.5
	var top := line_width * 0.5
	var right := size.x - line_width * 0.5
	var bottom := size.y - line_width * 0.5
	var points: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(left, top + arm), Vector2(left, top), Vector2(left + arm, top)]),
		PackedVector2Array([Vector2(right - arm, top), Vector2(right, top), Vector2(right, top + arm)]),
		PackedVector2Array([Vector2(right, bottom - arm), Vector2(right, bottom), Vector2(right - arm, bottom)]),
		PackedVector2Array([Vector2(left + arm, bottom), Vector2(left, bottom), Vector2(left, bottom - arm)]),
	]
	for points_for_corner in points:
		draw_polyline(points_for_corner, colour, line_width, true)
