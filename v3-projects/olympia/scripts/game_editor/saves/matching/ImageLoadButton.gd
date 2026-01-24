extends Button

onready var answer = get_parent().get_parent()
onready var column = answer.get_parent().get_parent()
onready var panel = column.get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func on_click() -> void:
	root.get_node('ImageLoader2').popup_centered(Vector2(1920,1080))
	get_parent().selecting = true

func _ready() -> void:
	connect('pressed',self,'on_click')
