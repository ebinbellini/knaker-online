# Copyright (C) 2021 Ebin Bellini ebinbellini@airmail.cc

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

extends Node

signal player_names_changed(new_names)
signal connected_to_server
signal connection_failed
signal server_disconnected

# Address of the Go server. The server exposes the WebSocket endpoint on /ws.
const SERVER_URL = "ws://127.0.0.1"
const PORT = 1841
const WS_PATH = "/ws"


class Player:
	var name: String
	var id: int
	var hand_count: int
	var down_count: int
	var up_cards: Array


class Card:
	var color: int
	var value: int


var my_hand: Array = []
var my_up: Array = []
var my_down_count: int = 3
var players: Array = []

var username = ""
var room_owner = false
var room_code = ""

var my_id: int = 0

var socket: WebSocketPeer = null
var connecting: bool = false
var connected: bool = false

var game: Control
var table: Control

@onready var start = get_node("/root/start/ColorRect")


func _ready():
	connect_to_server()


func _process(_delta):
	if socket == null:
		return

	socket.poll()
	var state = socket.get_ready_state()

	if state == WebSocketPeer.STATE_OPEN:
		if not connected:
			connected = true
			connecting = false
			emit_signal("connected_to_server")

		while socket.get_available_packet_count() > 0:
			var packet = socket.get_packet()
			_handle_message(packet.get_string_from_utf8())
	elif state == WebSocketPeer.STATE_CLOSED:
		var was_connected = connected
		var was_connecting = connecting
		socket = null
		connected = false
		connecting = false

		if was_connected:
			emit_signal("server_disconnected")
		elif was_connecting:
			emit_signal("connection_failed")


func _exit_tree():
	if socket != null:
		socket.close()
		socket = null


func connect_to_server():
	if socket != null:
		socket.close()
		socket = null

	connecting = false
	connected = false
	my_id = 0

	socket = WebSocketPeer.new()
	var err = socket.connect_to_url(SERVER_URL + ":" + str(PORT) + WS_PATH)
	if err != OK:
		socket = null
		emit_signal("connection_failed")
		return

	connecting = true


func _send_message(message_type: String, fields: Dictionary = {}) -> void:
	if socket == null or socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return

	var message = fields.duplicate()
	message["type"] = message_type
	socket.send_text(JSON.stringify(message))


func get_my_id() -> int:
	return my_id


func create_room():
	room_owner = true
	players = []
	_send_message("create_room")


func join_room(code):
	room_owner = false
	players = []
	_send_message("join_room", {"room_code": str(code)})


func set_username(name):
	username = name
	_send_message("set_username", {"name": str(name)})


func is_room_owner():
	return room_owner


func request_start_game():
	_send_message("request_start_game")


func ready_for_game():
	# Tell the server that I'm ready to start playing
	_send_message("ready_for_game")
	call_deferred("get_game_node_ref")


func load_and_go_to_waiting_room():
	var path = "res://scenes/waitingroom/waiting.tscn"
	start.call_deferred("load_and_set_scene", path)


func get_game_node_ref():
	game = get_node("/root/start/Next/game")
	table = game.table
	table.insert_enemy_players(players)


func find_player_index(pid: int) -> int:
	for i in range(player_count()):
		var p = players[i]
		if pid == p.id:
			return i

	return -1


func player_count():
	return len(players)


func find_player(pid: int) -> Player:
	var index = find_player_index(pid)
	if index == -1:
		return null
	return players[index]


func place_cards(cards: Array):
	_send_message("place_cards", {"cards": cards})


func place_down_card():
	_send_message("place_down_card")


func pick_up_card(card_node: Control):
	_send_message("pick_up_card", {"card": [int(card_node.value), int(card_node.color)]})


func put_down_card(card: Array, up_card_index: int):
	_send_message("put_down_card", {
		"card": [int(card[0]), int(card[1])],
		"up_card_index": int(up_card_index),
	})


func place_card_on_opponent(card: Array, opponent_pid: int, stack_index: int):
	_send_message("place_card_on_opponent", {
		"card": [int(card[0]), int(card[1])],
		"opponent_pid": int(opponent_pid),
		"stack_index": int(stack_index),
	})


func done_trading():
	_send_message("done_trading")


func take_chance():
	_send_message("take_chance")


func pick_up_cards():
	_send_message("pick_up_cards")


func leaderboard_want_to_play_again():
	_send_message("leaderboard_want_to_play_again")


func leave_game():
	_send_message("leave_game")
	var path = "res://scenes/matchmaking/matchmaking.tscn"
	start.call_deferred("load_and_set_scene", path)


func _handle_message(text: String) -> void:
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var message: Dictionary = parsed
	var message_type = str(message.get("type", ""))

	match message_type:
		"welcome":
			my_id = int(message.get("id", 0))
		"go_to_waiting_room":
			room_code = str(message.get("room_code", room_code))
			load_and_go_to_waiting_room()
		"update_player_names":
			update_player_names(_normalize_names(message.get("names", [])))
		"start_loading_game":
			start.call_deferred("load_and_set_scene", "res://scenes/game/game.tscn")
		"all_players_ready":
			if game:
				game.remove_loader()
		"update_my_cards":
			update_my_cards(
				_normalize_cards(message.get("hand", [])),
				_normalize_stacks(message.get("up", [])),
				int(message.get("down_count", 0)),
				_normalize_ints(message.get("locked_up_indexes", []))
			)
		"update_player_cards":
			update_player_cards(
				int(message.get("id", 0)),
				int(message.get("hand_count", 0)),
				_normalize_stacks(message.get("up", [])),
				int(message.get("down_count", 0)),
				_normalize_ints(message.get("locked_up_indexes", []))
			)
		"cards_placed":
			cards_placed(
				_normalize_cards(message.get("cards", [])),
				int(message.get("placer_pid", 0))
			)
		"unruly_move":
			unruly_move(str(message.get("reason", "")))
		"empty_pile":
			empty_pile()
		"update_done_trading_amount":
			update_done_trading_amount(int(message.get("amount", 0)))
		"start_playing_phase":
			start_playing_phase()
		"deck_amount_changed":
			deck_amount_changed(int(message.get("amount", 0)))
		"player_finished":
			player_finished(int(message.get("pid", 0)), str(message.get("reason", "")))
		"go_to_leaderboard":
			go_to_leaderboard(_normalize_strings(message.get("order", [])))
		"update_players_who_want_to_play_again":
			update_players_who_want_to_play_again(int(message.get("amount", 0)))
		"restart_game":
			restart_game()
		"this_player_has_turn":
			this_player_has_turn(int(message.get("pid", 0)))


func _normalize_ints(values) -> Array:
	var result: Array = []
	if values is Array:
		for value in values:
			result.append(int(value))
	return result


func _normalize_strings(values) -> Array:
	var result: Array = []
	if values is Array:
		for value in values:
			result.append(str(value))
	return result


func _normalize_cards(values) -> Array:
	var result: Array = []
	if values is Array:
		for value in values:
			if value is Array and value.size() >= 2:
				result.append([int(value[0]), int(value[1])])
	return result


func _normalize_stacks(values) -> Array:
	var result: Array = []
	if values is Array:
		for value in values:
			result.append(_normalize_cards(value))
	return result


func _normalize_names(values) -> Array:
	var result: Array = []
	if values is Array:
		for value in values:
			if value is Array and value.size() >= 2:
				result.append([int(value[0]), str(value[1])])
	return result


func update_player_names(names: Array):
	var updated_players: Array = []
	for player in names:
		var pid: int = int(player[0])
		var pname: String = str(player[1])
		var index = find_player_index(pid)
		if index == -1:
			var new_player: Player = Player.new()
			new_player.id = pid
			new_player.name = pname
			updated_players.append(new_player)
		else:
			var existing = players[index]
			existing.name = pname
			updated_players.append(existing)

	players = updated_players
	emit_signal("player_names_changed", get_player_names())


func get_player_names() -> Array:
	var names = []
	for p in players:
		names.append(p.name)

	return names


func update_my_cards(thand: Array, tup: Array, down_count: int, locked_up_indexes: Array):
	# Recieve my cards from the server
	my_hand = transferable_array_to_cards(thand)
	my_up = []
	for stack in tup:
		my_up.append(transferable_array_to_cards(stack))
	my_down_count = down_count

	if table:
		table.update_my_hand(thand)
		table.update_my_up(tup, locked_up_indexes)
		table.update_my_down_count(down_count)


func update_player_cards(id: int, hand_count: int, up: Array, down_count: int, locked_up_indexes: Array):
	var p = find_player(id)
	if p == null:
		return

	p.hand_count = hand_count
	p.up_cards = up
	p.down_count = down_count

	if table:
		table.update_player_cards(id, up, down_count, hand_count, locked_up_indexes)


func card_to_transferable(card: Card) -> Array:
	return [card.value, card.color]


func card_array_to_transferable(card_array: Array) -> Array:
	var result: Array = []
	for card in card_array:
		result.append(card_to_transferable(card))
	return result


func transferable_to_card(transferable: Array) -> Card:
	var result = Card.new()
	result.value = int(transferable[0])
	result.color = int(transferable[1])
	return result


func transferable_array_to_cards(transferable_array: Array) -> Array:
	var result: Array = []
	for transferable in transferable_array:
		result.append(transferable_to_card(transferable))
	return result


func unruly_move(reason: String):
	if table:
		table.show_snackbar(tr(reason))


func cards_placed(cards: Array, placer_pid: int):
	if table:
		table.cards_placed(cards, placer_pid)


func empty_pile():
	if table:
		table.empty_pile()


func update_done_trading_amount(amount: int):
	if table:
		var text: String = str(amount) + "/" + str(len(players)) + tr("PLAYERS_DONE")
		table.update_done_trading_button_text(text)


func start_playing_phase():
	if table:
		table.start_playing_phase()


func deck_amount_changed(amount: int):
	if table:
		table.update_deck_amount(amount)


func player_finished(pid: int, reason: String):
	if table == null:
		return

	# Only care about other players for now
	if pid != my_id:
		table.player_finished(pid, reason)
	else:
		table.i_am_finished(reason)


func go_to_leaderboard(order: Array):
	if game:
		game.go_to_leaderboard(order)


func update_players_who_want_to_play_again(amount: int):
	if game:
		game.update_players_who_want_to_play_again(amount)


func restart_game():
	if game:
		game.restart_game()
	load_and_go_to_waiting_room()


func this_player_has_turn(has_turn_pid: int):
	if table == null:
		return

	if has_turn_pid == my_id:
		table.my_turn()
	else:
		table.new_player_has_turn(has_turn_pid)
