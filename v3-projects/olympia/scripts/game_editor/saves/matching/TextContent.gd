extends TextEdit

onready var answer = get_parent()
onready var column = answer.get_parent().get_parent()
onready var panel = column.get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

export onready var answer_index = answer.index
onready var column_index = column.get_index()

func text_change() -> void:
	if panel.switching:
		return
	answer_index = answer.index
	root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].text_content = text
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	text = root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].text_content
	
	connect('text_changed',self,'text_change')
