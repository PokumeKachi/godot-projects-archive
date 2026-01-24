extends Button

var tween = Tween.new()
onready var root = get_parent().get_parent()

func _ready() -> void:
	add_child(tween)
	ProjectSettings.set('save_enabled',false)
	connect('pressed',self,'save')

func _process(delta: float) -> void:
	disabled = not ProjectSettings.get('save_enabled')

func save():
	root.GameMap.save_data(root.path)
	
	ProjectSettings.set('save_enabled',false)
