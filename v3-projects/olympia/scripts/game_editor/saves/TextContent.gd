extends TextEdit

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func text_change() -> void:
	if panel.switching:
		return
	root.GameMap.blocks[root.selected_block_index].normal_question.text_content = text
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	text = root.GameMap.blocks[root.selected_block_index].normal_question.text_content
	
	connect('text_changed',self,'text_change')
