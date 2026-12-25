extends Control


@onready var net = get_node("/root/net")
@onready var lobby_code: Label = get_node("LobbyCode")
@onready var players_grid: GridContainer = get_node("PlayersGrid")
@onready var start_button: Button = get_node("StartButton")

var player_entry: Resource = preload("res://scenes/waitingroom/player_name.tscn")


func _ready():
	lobby_code.text = str(net.room_code)
	_fit_lobby_code()
	net.connect("player_names_changed", Callable(self, "player_names_changed"))
	player_names_changed(net.get_player_names())
	start_button.pressed.connect(start_game)


func player_names_changed(names: Array):
	for player in players_grid.get_children():
		player.queue_free()

	for i in range(names.size()):
		var entry = player_entry.instantiate()
		players_grid.add_child(entry)
		entry.set_player(str(names[i]), i == 0)

	var can_start: bool = net.is_room_owner() and names.size() > 1
	start_button.disabled = not can_start
	start_button.queue_redraw()
	start_button.get_node("Label").modulate.a = 0.42 if start_button.disabled else 1.0


func _fit_lobby_code():
	var length := lobby_code.text.length()
	if length > 14:
		lobby_code.add_theme_font_size_override("font_size", 25)
	elif length > 8:
		lobby_code.add_theme_font_size_override("font_size", 34)
	else:
		lobby_code.add_theme_font_size_override("font_size", 43)


func start_game():
	if start_button.disabled:
		return
	net.request_start_game()
