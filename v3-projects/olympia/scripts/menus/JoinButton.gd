extends Button

var tween = Tween.new()
onready var root = get_parent()
onready var load_circle = root.get_node('LoadCircle')

onready var name_text = get_parent().get_node("Name")

func on_click() -> void:
	var selected_host = ProjectSettings.get("selected_host")
	
	if root.paused or name_text.text == '' or not selected_host:
		return
	
	root.paused = true
	
	var selected_node = root.get_node("Scroll/VBox").get_node(selected_host)
	
	ProjectSettings.set("ip",selected_node.ip)
	ProjectSettings.set("port",selected_node.port)
	ProjectSettings.set("name",name_text.text)
	
	tween.interpolate_property(
		load_circle,"scale",
		load_circle.scale,Vector2(3,3),
		.5,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
	
	get_tree().create_timer(.6).connect('timeout',get_tree(),'change_scene',['res://scenes/play/MainScene.tscn'])

func on_hover(is_hovering) -> void:
	tween.remove(self,"rect_position:y")
	tween.interpolate_property(
		self,"rect_position:y",
		rect_position.y,-410 + (-5 if is_hovering else 0),
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()

func _ready():
	add_child(tween)
	
	connect('mouse_entered',self,"on_hover",[true])
	connect('mouse_exited',self,"on_hover",[false])
	connect('button_up',self,"on_click")
