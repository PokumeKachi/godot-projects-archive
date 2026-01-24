extends Button

export var addition = 5

onready var submission_node = get_parent()
onready var points = submission_node.get_node('Points')

func on_click() -> void:
	var current_points = int(points.text)
	points.text = String(current_points + addition)

func _ready():
	connect('pressed',self,'on_click')
