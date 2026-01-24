extends Button

onready var validation_screen = get_parent().get_parent()
onready var question_screen = validation_screen.get_parent()
onready var control_screen = question_screen.get_parent().get_parent()
onready var root = control_screen.get_parent()

func _ready():
	connect('pressed',root,'close_submission')
