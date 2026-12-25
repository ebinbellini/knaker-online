extends Control


@onready var input: LineEdit = get_node("NicknameInput")
@onready var net = get_node("/root/net")
@onready var start = get_node("/root/start/ColorRect")


func _ready():
	if net.username != "":
		input.text = net.username
	input.grab_focus()
	input.select_all()


func choose_name(_unused = null):
	var nickname: String = input.text.strip_edges()
	if nickname.is_empty():
		input.grab_focus()
		return
	net.call_deferred("set_username", nickname)
	start.load_and_set_scene("res://scenes/matchmaking/matchmaking.tscn")
