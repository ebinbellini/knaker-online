extends HBoxContainer

@onready var name_label: Label = get_node("Name")
@onready var host_badge: Label = get_node("HostBadge")


func set_player_name(new_name: String):
	name_label.text = new_name


func set_host(is_host: bool):
	host_badge.visible = is_host


func set_player(new_name: String, is_host: bool):
	set_player_name(new_name)
	set_host(is_host)
