extends Button

# Black Gradient
# When hovered the gradient slides to the right and becomes red on the left end

var primary: Color = primary1
var secondary: Color = secondary1

const primary1: Color = Color(0, 0, 0)
const primary2: Color = Color(0.4, 0.02, 0.02)
const secondary1: Color = Color(0.2, 0.2, 0.2)
const secondary2: Color = Color(0.2, 0, 0)

var is_hovered: bool = false
var is_pressed: bool = false

const sections: float = 48.0
const transition_time: float = 0.2

var tween: Tween = null
@onready var anim: AnimationPlayer = get_node("anim")
@onready var label: Label = get_node("Label")


func _ready():
	connect("mouse_entered", Callable(self, "move_gradient"))
	connect("mouse_exited", Callable(self, "reset_gradient"))
	connect("button_down", Callable(self, "pressed"))
	connect("button_up", Callable(self, "released"))


func _process(_delta: float):
	queue_redraw()


func pressed():
	if not is_pressed:
		is_pressed = true
		anim.speed_scale = 1.0
		anim.play("pressed")


func released():
	if is_pressed:
		is_pressed = false
		anim.play_backwards("pressed")


func move_gradient():
	if not is_hovered:
		is_hovered = true
		start_gradient_tween(primary2, secondary2)


func reset_gradient():
	if is_hovered:
		is_hovered = false
		start_gradient_tween(primary1, secondary1)


func start_gradient_tween(target_primary: Color, target_secondary: Color):
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween().set_parallel(true)
	tween.tween_property(self, "primary", target_primary, transition_time).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "secondary", target_secondary, transition_time).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.finished.connect(tween_done)
	set_process(true)


func _draw():
	
	# Divide gradient into 32 rectangles
	for i in range(sections):
		secondary.a = i / sections
		var color: Color = primary.blend(secondary)
		var rect: Rect2 = Rect2(Vector2(i * size.x / sections, 0), Vector2(size.x / sections,  size.y))
		draw_rect(rect, color)
		

func tween_done():
	set_process(false)
	queue_redraw()


func update_text(text: String):
	label.set_text(text)
