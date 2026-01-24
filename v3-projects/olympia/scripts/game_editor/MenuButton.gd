extends Button

var tween = Tween.new()
onready var root = get_parent().get_parent()
onready var load_circle = root.get_node('LoadCircle')

func on_click() -> void:
	if root.paused:
		return
	root.paused = true
	
	tween.remove(load_circle,'scale')
	tween.interpolate_property(
		load_circle,'scale',
		load_circle.scale,Vector2(3,3),
		.5,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
	get_parent().get_node('Save').save()
	yield(get_tree().create_timer(.6),'timeout')
	get_tree().change_scene('res://scenes/menus/CreateMenu.tscn')

func _ready() -> void:
	add_child(tween)
	connect('pressed',self,'on_click')
