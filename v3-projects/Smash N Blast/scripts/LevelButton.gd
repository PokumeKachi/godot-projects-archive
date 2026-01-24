extends Button

onready var HoverTween = $HoverTween
onready var tween = $Tween
onready var HoverSound = $Hover
onready var ClickSound = $Click

var Clicked = false

onready var LoadingScreen = get_owner().get_node("LoadingScreen")

onready var OriginalPosition = self.rect_position

export var TargetSceneName = "Tutorial"

onready var TargetScene:NodePath = "res://scenes/levels/" + TargetSceneName + ".tscn"

func _ready():
	connect("mouse_entered",self,"_on_LevelButton_mouse_entered")
	connect("mouse_exited",self,"_on_LevelButton_mouse_exited")
	connect("button_down",self,"_on_LevelButton_button_down")

func _process(delta):
	pass

func _on_LevelButton_mouse_entered():
	HoverTween.remove_all()
	
	HoverTween.interpolate_property(
		self,
		"rect_position",
		OriginalPosition,
		OriginalPosition - Vector2(0,10),
		.1,
		Tween.TRANS_QUAD,
		Tween.EASE_IN_OUT
	)

	HoverTween.start()
	
	HoverSound.play()

func _on_LevelButton_mouse_exited():
	HoverTween.remove_all()
	
	HoverTween.interpolate_property(
		self,
		"rect_position",
		rect_position,
		OriginalPosition,
		.1,
		Tween.TRANS_QUAD,
		Tween.EASE_IN_OUT
	)

	HoverTween.start()

func _on_LevelButton_button_down():
	if Clicked:
		return
	else:
		Clicked = true
	
	ClickSound.play()
	
	LoadingScreen.visible = true
	
	tween.interpolate_property(
		LoadingScreen,
		"rect_position",
		Vector2(-get_viewport().size.x,0),
		Vector2(0,0),
		1
	)
	
	tween.start()
	
	yield(get_tree().create_timer(1.5),"timeout")
	
	get_tree().change_scene(TargetScene)
