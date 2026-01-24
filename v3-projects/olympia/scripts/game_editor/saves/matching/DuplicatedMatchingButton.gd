extends Button

onready var column = get_parent()
onready var panel = column.get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var column_index = column.get_index()

func toggle(pressed: bool) -> void:
	root.GameMap.blocks[root.selected_block_index].matching_question.multiple_match[column_index] = pressed

func _ready() -> void:
	pressed = root.GameMap.blocks[root.selected_block_index].matching_question.multiple_match[column_index]
	connect('toggled',self,'toggle')
