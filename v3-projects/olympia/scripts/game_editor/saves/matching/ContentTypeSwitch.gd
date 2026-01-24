extends Panel

var tween = Tween.new()
onready var answer = get_parent()
onready var column = answer.get_parent().get_parent()
onready var panel = column.get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var text_button = $Text
onready var image_button = $Image
onready var selection = $Selection
onready var delete_button = $Delete

onready var column_index = column.get_index()

func toggle(content_type) -> void:
	if panel.switching:
		return
	var answer_index = answer.index
	root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].content_type = content_type
	answer.get_node('TextContent').visible = content_type == 'text'
	answer.get_node('ImageContent').visible = content_type == 'image'
	
	tween.remove(selection,'rect_position:x')
	tween.interpolate_property(
		selection,"rect_position:x",
		selection.rect_position.x,5 if answer.get_node('TextContent').visible else 250,
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	ProjectSettings.set('save_enabled',true)

var nuh = false

func delete() -> void:
	if nuh:
		return
	nuh = true
	
	var answer_index = answer.index
	for answer_node in answer.get_parent().get_children():
		if answer_node.index == answer_index:
			answer.queue_free()
		if answer_node.index > answer_index:
			answer_node.index -= 1
	root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index].remove(answer_index)
	
	tween.interpolate_property(
		answer,"rect_position:x",
		answer.rect_position.x,answer.rect_position.x + 1500,
		.35,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
	
	if column_index == 1:
		var i = 0
		for answer in root.GameMap.blocks[root.selected_block_index].matching_question.columns[0]:
			var j = 0
			while j < answer.matches.size():
				print(j)
				return
				if answer.matches[j] == answer_index:
					root.GameMap.blocks[root.selected_block_index].matching_question.columns[0][i].matches.remove(j)
					j -= 1
				elif answer.matches[j] > answer_index:
					root.GameMap.blocks[root.selected_block_index].matching_question.columns[0][i].matches[j] -= 1
				j += 1
			i += 1
	
	get_tree().create_timer(.35).connect('timeout',answer,'queue_free')
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	var answer_index = answer.index
	
	delete_button.connect('pressed',self,'delete')
	
	add_child(tween)
	
	answer.get_node('TextContent').visible = root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].content_type == 'text'
	answer.get_node('ImageContent').visible = root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].content_type == 'image'
	
	selection.rect_position.x = 5 if answer.get_node('TextContent').visible else 250
	
	text_button.connect('pressed',self,'toggle',['text'])
	image_button.connect('pressed',self,'toggle',['image'])
