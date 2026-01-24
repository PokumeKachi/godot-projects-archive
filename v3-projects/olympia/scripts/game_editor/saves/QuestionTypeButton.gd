extends Button

export var type: int = 0

onready var container = get_parent().get_parent().get_parent().get_parent()
onready var root = container.get_parent().get_parent().get_parent()

func on_click() -> void:
	root.GameMap.blocks[root.selected_block_index].question.type = type
	container.get_node('Normal').visible = type == 0
	container.get_node('Matching').visible = type == 1
	container.get_node('Blank').visible = type == 2
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	container.get_node('Normal').visible = root.GameMap.blocks[root.selected_block_index].question.type == 0
	container.get_node('Matching').visible = root.GameMap.blocks[root.selected_block_index].question.type == 1
	container.get_node('Blank').visible = root.GameMap.blocks[root.selected_block_index].question.type == 2
	connect('pressed',self,'on_click')
