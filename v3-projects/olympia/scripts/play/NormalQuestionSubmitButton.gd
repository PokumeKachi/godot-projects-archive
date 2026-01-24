extends Button

onready var root = get_parent().get_parent().get_parent()
onready var answer_input = get_parent().get_node('Normal/Answer')

func submit() -> void:
	var info
	match root.current_question_info.question_type:
		0:
			if answer_input.visible and answer_input.text.length() != 0:
				info = {
					'info_type' : 'answer',
					'answer' : -1,
				}
				info.answer = answer_input.text
				root.send_data(info)
		1:
			info = {
				'info_type' : 'answer',
				'pattern' : root.matching_pattern
			}
	root.send_data(info)
	

func _ready() -> void:
	connect('pressed',self,'submit')
