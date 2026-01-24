extends LineEdit

onready var panel = get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func on_text_change(hhe) -> void:
	if panel.switching:
		return
	root.GameMap.blocks[root.selected_block_index].intro.title = text
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	text = root.GameMap.blocks[root.selected_block_index].intro.title
	connect('text_changed',self,'on_text_change')
