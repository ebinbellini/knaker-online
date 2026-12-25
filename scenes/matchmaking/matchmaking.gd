extends Control


@onready var net = get_node("/root/net")
@onready var code_input: LineEdit = get_node("CodeBorder/CodeInput")
@onready var code_border: Control = get_node("CodeBorder")
@onready var create_button: Button = get_node("CreateButton")
@onready var join_button: Button = get_node("JoinButton")


func _ready():
	create_button.pressed.connect(_create_room)
	join_button.pressed.connect(_join_room)
	code_input.text_submitted.connect(_on_code_submitted)
	code_input.text_changed.connect(_on_code_changed)
	code_input.text = _sanitize_code(code_input.text)
	code_input.grab_focus()


func _create_room():
	# The server allocates the 4 character room code and immediately sends us
	# to the waiting room.
	net.create_room()


func _on_code_submitted(_text: String):
	_join_room()


func _on_code_changed(new_text: String):
	var clean := _sanitize_code(new_text)
	if clean != new_text:
		code_input.text = clean
		code_input.caret_column = clean.length()


func _join_room():
	var code := _sanitize_code(code_input.text)
	if code.length() != 4:
		code_input.grab_focus()
		return
	if code_input.text != code:
		code_input.text = code
		code_input.caret_column = code.length()
	net.join_room(code)


func _sanitize_code(value: String) -> String:
	var result := ""
	for character in value.to_upper():
		if (character >= "A" and character <= "Z") or (character >= "0" and character <= "9"):
			result += character
			if result.length() == 4:
				break
	return result
