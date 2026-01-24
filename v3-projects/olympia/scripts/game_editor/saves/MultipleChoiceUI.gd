extends VBoxContainer

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()
onready var answer_template = $AnswerTemplate

func new_answer(content: String,correct: bool) -> void:
	var answer = answer_template.duplicate()
	answer.show()
	
	answer.get_node('Answer').text = content
	answer.get_node('Validity').icon = preload('res://sprites/check.svg') if correct else preload('res://sprites/uncheck.svg')
	
	answer.get_node('Answer').connect('text_changed',self,'on_content_change',[answer])
	answer.get_node('Validity').connect('pressed',self,'on_validity_change',[answer])
	answer.get_node('Delete').connect('pressed',self,'on_delete',[answer])
	
	add_child(answer)
	move_child(answer,get_child_count() - 2)

func on_content_change(answer) -> void:
	var answer_index = answer.get_index() - 1
	root.GameMap.blocks[root.selected_block_index].normal_question.answers[answer_index].content = answer.get_node('Answer').text
	ProjectSettings.set('save_enabled',true)

func on_validity_change(answer) -> void:
	var answer_index = answer.get_index() - 1
	root.GameMap.blocks[root.selected_block_index].normal_question.answers[answer_index].correct = not root.GameMap.blocks[root.selected_block_index].normal_question.answers[answer_index].correct
	answer.get_node('Validity').icon = preload('res://sprites/check.svg') if root.GameMap.blocks[root.selected_block_index].normal_question.answers[answer_index].correct else preload('res://sprites/uncheck.svg')
	ProjectSettings.set('save_enabled',true)

func on_delete(answer) -> void:
	var answer_index = answer.get_index() - 1
	root.GameMap.blocks[root.selected_block_index].normal_question.answers.remove(answer_index)
	answer.queue_free()
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	visible = root.GameMap.blocks[root.selected_block_index].normal_question.multiple_choice
	for answer_info in root.GameMap.blocks[root.selected_block_index].normal_question.answers:
		new_answer(answer_info.content,answer_info.correct)
