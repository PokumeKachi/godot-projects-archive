extends Button

export var ButtonDirection = "Left"

onready var _Tween = $Tween

onready var OriginalPosition = rect_position

func OnHover(IsHoverStart):
	if IsHoverStart:
		_Tween.remove(self,'rect_position')
		
		_Tween.interpolate_property(
			self,"rect_position",
			rect_position,OriginalPosition - Vector2(0,10),
			.1,
			Tween.TRANS_SINE,Tween.EASE_OUT
		)
		
		_Tween.start()
	else:
		_Tween.remove(self,'rect_position')
		
		_Tween.interpolate_property(
			self,"rect_position",
			rect_position,OriginalPosition,
			.1,
			Tween.TRANS_SINE,Tween.EASE_OUT
		)
		
		_Tween.start()

func _ready():
	connect("mouse_entered",self,"OnHover",[true])
	connect("mouse_exited",self,"OnHover",[false])

func _process(delta):
	pass
