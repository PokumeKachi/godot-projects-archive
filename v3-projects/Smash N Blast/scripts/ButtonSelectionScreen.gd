extends Button

export var Selection:NodePath
onready var SelectionNode:BoxContainer = get_node(Selection)

onready var OriginalPos = SelectionNode.rect_position

onready var _Tween = SelectionNode.get_node("Tween")

onready var MainNode = get_node("/root/MainMenu")

onready var ClickSound = $Click

func OnClick():
	ClickSound.play()
	
	if MainNode.CurrentSelectionScreen == SelectionNode.get_path():
		return
	elif MainNode.CurrentSelectionScreen != null and get_node_or_null(MainNode.CurrentSelectionScreen):
		var Screen = get_node(MainNode.CurrentSelectionScreen)
		
		var _Tween2:Tween = Screen.get_node("Tween")
		
		_Tween2.remove_all()
		
		_Tween.interpolate_property(
			Screen,
			"rect_position",
			Screen.rect_position,
			Screen.rect_position + Vector2(0,get_viewport().size.y),
			.5,
			Tween.TRANS_BACK,
			Tween.EASE_OUT
		)
		
		_Tween.start()
	
	MainNode.CurrentSelectionScreen = SelectionNode.get_path()
	
	SelectionNode.show()
	
	_Tween.interpolate_property(
		SelectionNode,
		"rect_position",
		SelectionNode.rect_position + Vector2(0,get_viewport().size.y),
		OriginalPos,
		.5,
		Tween.TRANS_BACK,
		Tween.EASE_OUT
	)
	
	_Tween.start()
	
	SelectionNode.visible = true

func _ready():
	SelectionNode.visible = false
	connect("button_down",self,"OnClick")
