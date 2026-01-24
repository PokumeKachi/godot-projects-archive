extends Button

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var current_container = get_parent().get_parent().get_parent()

func on_toggle(pressed: bool) -> void:
	if panel.switching:
		return
	root.GameMap.blocks[root.selected_block_index].normal_question.multiple_choice = pressed
	
	if not pressed:
		root.GameMap.blocks[root.selected_block_index].question.auto_validation = false
	
	current_container.get_node('Normal/Misc/MultipleChoiceUI').visible = pressed
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	pressed = root.GameMap.blocks[root.selected_block_index].normal_question.multiple_choice
	connect('toggled',self,'on_toggle')
