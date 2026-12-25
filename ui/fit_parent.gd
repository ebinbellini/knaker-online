extends Control

## Instanced full-screen layers can be laid out while their parent is still
## zero-sized in exported builds. Force them to fill the parent now and again
## whenever the parent is resized.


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
