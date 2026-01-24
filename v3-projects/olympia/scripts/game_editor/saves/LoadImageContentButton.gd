extends Button

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func on_click() -> void:
	root.get_node('ImageLoader').popup_centered(Vector2(1920,1080))

func _ready() -> void:
	connect('pressed',self,'on_click')
