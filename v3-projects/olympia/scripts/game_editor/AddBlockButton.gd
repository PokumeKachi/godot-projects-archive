extends Button

export var type: String

onready var add_gui = get_parent().get_parent().get_parent()
onready var root = add_gui.get_parent()

func on_click() -> void:
	if not add_gui.toggled or root.editing:
		return
	var new_block = block.new()
	new_block.type = type
	
	match type:
		'intro':
			root.GameMap.blocks.append(new_block)
		'question':
			root.GameMap.blocks.append(new_block)
		'audio':
			root.GameMap.parallels.append(new_block)
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	connect('pressed',self,'on_click')
