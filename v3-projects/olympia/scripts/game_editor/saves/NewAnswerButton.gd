extends Button

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func on_click() -> void:
	get_parent().new_answer('',false)
	root.GameMap.blocks[root.selected_block_index].normal_question.answers.append({
		'content' : '',
		'correct' : false
	})
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	connect('pressed',self,'on_click')
