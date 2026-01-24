extends Label

onready var panel = get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func _process(delta: float) -> void:
	rect_position.x = lerp(
		rect_position.x,
		300 + 560 * root.GameMap.blocks[root.selected_block_index].question.type,
		min(15 * delta,1)
	)
