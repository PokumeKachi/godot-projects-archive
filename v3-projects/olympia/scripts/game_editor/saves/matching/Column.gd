extends VBoxContainer

export var matching_answer_index = -1

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var answer_container = $Answers
onready var template = preload('res://scenes/game_editor/containers/matching/RightAnswer.tscn') if name == 'Right' else preload('res://scenes/game_editor/containers/matching/LeftAnswer.tscn')
onready var new_button = $New

onready var column_index = get_index()

func new_answer(index: int) -> void:
	var answer_node = template.instance()
	answer_node.index = index
	answer_container.add_child(answer_node)

func on_click() -> void:
	var info = {
		'content_type' : 'text',
		'text_content' : '',
		'image_content' : null,
		'matches' : [],
	}
	root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index].append(info)
	
	new_answer(root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index].size() - 1)
	
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	$New.connect('pressed',self,'on_click')
	
	for i in range(root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index].size()):
		new_answer(i)

func _process(delta: float) -> void:
	pass#print(String(column_index) + ' ' + String(matching_answer_index))
