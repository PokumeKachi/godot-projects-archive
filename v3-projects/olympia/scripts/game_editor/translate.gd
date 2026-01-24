extends ScrollContainer

func _ready() -> void:
	for node in Main.get_all_children(self):
		if node.get('text') and typeof(node.get('text')) == TYPE_STRING and node.text.length():
			node.text = Main.translate(node.text)
		if node.get('mouse_filter'):
			node.mouse_filter = Control.MOUSE_FILTER_PASS
