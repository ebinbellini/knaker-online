extends Control

@onready var anim: AnimationPlayer = get_node("anim")


func _ready():
	_fit_to_parent()
	var parent := get_parent()
	if parent is Control:
		parent.resized.connect(_fit_to_parent)


func _fit_to_parent():
	var parent := get_parent()
	if parent is Control:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		size = parent.size


func retry():
	var net = get_node("/root/net")
	net.connect_to_server()
	anim.play_backwards("display")
