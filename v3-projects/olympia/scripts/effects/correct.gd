extends Control

var tween = Tween.new()

onready var line1 = $Line1
onready var line2 = $Line2

func _ready():
	add_child(tween)
	
	tween.interpolate_property(
		self,'rect_scale',
		Vector2.ZERO,Vector2(5,5),
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.interpolate_property(
		line1,'rect_size:x',
		0,100,
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.interpolate_property(
		line2,'rect_size:y',
		0,200,
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	get_tree().create_timer(2).connect('timeout',self,'queue_free')
	
	yield(get_tree().create_timer(1),'timeout')
	
	tween.interpolate_property(
		self,'rect_position:y',
		0,2000,
		1,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
