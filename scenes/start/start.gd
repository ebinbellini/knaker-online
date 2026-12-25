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

extends ColorRect


var first_load = true
var timer_done = false
var loaded_scene = null
var scene_to_move = null
var scenes_to_remove = []


@onready var animator: AnimationPlayer = get_node("AnimationPlayer")
@onready var timer: Timer = get_node("Timer")
@onready var remove_timer: Timer = get_node("RemoveTimer")
@onready var neterranim: AnimationPlayer = get_node("../neterror/anim")
@onready var next_node: Control = get_node("/root/start/Next")


func _ready():
	start_netclient_node()


func connected_ok():
	load_scene("res://scenes/choosename/choosename.tscn")


func network_error():
	neterranim.play("display")


func hide_network_error():
	neterranim.play_backwards("display")


func start_netclient_node():
	var net_scene = load("res://scenes/net/net.tscn")
	var inst = net_scene.instantiate()
	inst.connect("connected_to_server", Callable(self, "connected_ok"))
	inst.connect("connection_failed", Callable(self, "network_error"))
	inst.connect("server_disconnected", Callable(self, "network_error"))
	get_node("/root").call_deferred("add_child", inst)


func remove_old_scenes():
	for scene in scenes_to_remove:
		if is_instance_valid(scene):
			scene.queue_free()
	scenes_to_remove.clear()


func load_and_set_scene(path):
	# Select old scenes to remove after loading
	for child in next_node.get_children():
		if not scenes_to_remove.has(child):
			scenes_to_remove.append(child)

	# Start loading
	load_scene(path)

	# Remove old scenes shortly after the new one is on screen
	remove_timer.start()


func load_scene(path):
	var err = ResourceLoader.load_threaded_request(path)
	if err != OK:
		print("could not start loading: ", path)
		return
	load_interactively(path)


func load_interactively(path):
	while true:
		var status = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			set_new_scene(ResourceLoader.load_threaded_get(path))
			return
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			print("could not load scene: ", path)
			return
		await get_tree().process_frame


func set_new_scene(scene):
	if first_load:
		timer.start()
		first_load = false
	loaded_scene = scene
	if timer_done:
		set_scene(scene)


func set_scene(scene):
	animator.play("fadeout")
	call_deferred("insert_node", scene)


func insert_node(scene):
	var inst = scene.instantiate()
	next_node.add_child(inst)

	scene_to_move = inst
	var movt = get_node("MoveTimer")
	movt.start()


func _on_Timer_timeout():
	timer_done = true
	if is_instance_valid(loaded_scene):
		set_scene(loaded_scene)


func move_timer_done():
	if scene_to_move:
		var parent = scene_to_move.get_parent()
		parent.move_child(scene_to_move, parent.get_child_count())

		var parent2 = parent.get_parent()
		parent2.move_child(parent, parent2.get_child_count())
