extends Label

var tween = Tween.new()

func on_hosted() -> void:
	tween.interpolate_property(
		self,'rect_position:x',
		rect_position.x,275,
		1.5,Tween.TRANS_QUINT,Tween.EASE_IN_OUT
	)
	tween.interpolate_property(
		self,'rect_size',
		rect_size,Vector2(675,800),
		1.5,Tween.TRANS_QUINT,Tween.EASE_IN_OUT
	)
	tween.start()

func _ready() -> void:
	add_child(tween)
	get_parent().get_parent().connect('hosted',self,'on_hosted')
