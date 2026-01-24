extends LineEdit

export var type: String
onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func on_text_change(he) -> void:
	if panel.switching:
		return
	if text.length() and root.GameMap.blocks[root.selected_block_index].question.limit[type] != int(text):
		root.GameMap.blocks[root.selected_block_index].question.limit[type] = int(text)
		ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	connect('text_changed',self,'on_text_change')

func _process(delta: float) -> void:
	var placeholder
	match type:
		'submission':
			placeholder = 'SUBMISSIONS: '
		'resubmission':
			placeholder = 'RESUBMISSIONS: '
		'time':
			placeholder = 'TIME (s):'
	placeholder_text = Main.translate(placeholder) + String(root.GameMap.blocks[root.selected_block_index].question.limit[type])
