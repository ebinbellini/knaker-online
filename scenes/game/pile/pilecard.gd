extends Node2D

# What card is this
@export var value: int = 0
@export var color: int = 0

# Related nodes
@onready var container: Control = get_node("Control")
@onready var front: TextureRect = get_node("Control/front")
var tween: Tween = null

const y_pos: int = 21


func set_x_position(x_pos: int):
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween()
	tween.tween_property(self, "position",
		Vector2(x_pos, y_pos), 0.15).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)


func set_card_type(new_value: int, new_color: int, image: Texture2D):
	value = new_value
	color = new_color
	call_deferred("set_texture", image)


func set_texture(image: Texture2D):
	front.texture = image
