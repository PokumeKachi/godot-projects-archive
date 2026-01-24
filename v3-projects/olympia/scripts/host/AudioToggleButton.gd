extends Button

onready var root = get_parent().get_parent()
var tween = Tween.new()

func on_click() -> void:
	root.audio_toggled = not root.audio_toggled
	icon = preload('res://sprites/volume-on.svg') if root.audio_toggled else preload('res://sprites/volume-off.svg')
	
	for audio_player in root.get_audio_players():
		if weakref(audio_player).get_ref():
			audio_player.volume_db = 0 if root.audio_toggled else -80

func on_hover(hovering: bool) -> void:
	tween.remove(self,'rect_position:y')
	tween.interpolate_property(
		self,'rect_position:y',
		rect_position.y,-520 + (-5 if hovering else 0),
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()

func _ready() -> void:
	add_child(tween)
	connect('button_up',self,'on_click')
	connect('mouse_entered',self,'on_hover',[true])
	connect('mouse_exited',self,'on_hover',[false])
