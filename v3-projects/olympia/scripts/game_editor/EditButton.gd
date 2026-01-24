extends Button

var tween = Tween.new()
onready var root = get_parent()
onready var icon_node = $Icon
onready var shadow = icon_node.get_node('Shadow')
export var toggled: bool = false

func on_click() -> void:
	if root.paused or root.editing:
		return
	
	tween.remove(icon_node,'modulate')
	tween.remove(shadow,'transform:origin')
	tween.interpolate_property(
		icon_node,'modulate',
		icon_node.modulate,Color(1,1,1) if toggled else Color(.5,2,.5),
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.interpolate_property(
		shadow,'transform:origin',
		shadow.transform.origin,-Vector2(25,15) if toggled else Vector2(50,50),
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	toggled = not toggled
	root.edit_mode = toggled

func on_hover(is_hovering) -> void:
	pass

func _ready() -> void:
	add_child(tween)
	connect('mouse_entered',self,'on_hover',[true])
	connect('mouse_exited',self,'on_hover',[false])
	connect('pressed',self,'on_click')
