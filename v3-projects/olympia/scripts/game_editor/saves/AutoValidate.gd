extends Button

onready var validation_panel = get_parent()
onready var panel = validation_panel.get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var input_container = get_parent().get_node('Input')

func on_click(pressed: bool) -> void:
	root.GameMap.blocks[root.selected_block_index].question.auto_validation = not pressed
	input_container.visible = not pressed

func _ready() -> void:
	pressed = not root.GameMap.blocks[root.selected_block_index].question.auto_validation
	input_container.visible = not pressed
	connect('toggled',self,'on_click')

func _process(delta):
	validation_panel.rect_min_size.y = lerp(
		validation_panel.rect_min_size.y,
		225 if (root.GameMap.blocks[root.selected_block_index].question.type != 0 or root.GameMap.blocks[root.selected_block_index].normal_question.multiple_choice) else 0,
		min(1,15 * delta)
	)
