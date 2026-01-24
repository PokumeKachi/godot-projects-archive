extends Label

onready var tween = Tween.new()
onready var player_list = get_parent().get_parent().get_parent()
onready var root = player_list.get_parent()

func _ready() -> void:
	add_child(tween)

func update_score(new_score: int) -> void:
	var current_score = int(text)
	
	if current_score == new_score:
		return
	
	var effect = preload('res://scenes/effects/score.tscn').instance()
	
	if get_parent().name == 'Reserved':
		if new_score > current_score:
			var validity_effect = preload('res://scenes/effects/correct.tscn').instance()
			root.add_child(validity_effect)
		else:
			var validity_effect = preload('res://scenes/effects/incorrect.tscn').instance()
			root.add_child(validity_effect)
	
	if new_score > current_score:
		effect.text = "+" + String(new_score - current_score)
		effect.add_color_override('font_color',Color8(100,200,75))
		effect.get_node('Particle').process_material.color = Color8(100,255,75)
	else:
		effect.text = "-" + String(current_score - new_score)
		effect.add_color_override('font_color',Color8(200,50,75))
		effect.get_node('Particle').process_material.color = Color8(255,115,75)
	
	root.add_child(effect)
	effect.rect_position.y = rect_global_position.y
	effect.show()
	tween.interpolate_property(
		effect,'rect_position:x',
		-1000,-1000 + 150 + (randi() % 50),
		3,Tween.TRANS_QUAD,Tween.EASE_OUT
	)
	tween.interpolate_property(
		effect,'rect_rotation',
		effect.rect_rotation,rand_range(-45.0,45.0),
		1,Tween.TRANS_QUAD,Tween.EASE_IN_OUT
	)
	tween.interpolate_property(
		effect,'rect_scale',
		Vector2.ZERO,effect.rect_scale,
		.5,Tween.TRANS_QUAD,Tween.EASE_OUT
	)
	tween.start()
	
	effect.get_node('Particle').restart()
	get_tree().create_timer(2).connect('timeout',effect,'queue_free')
	
	yield(get_tree().create_timer(.5),'timeout')
	
	text = String(new_score)
	
	tween.interpolate_property(
		effect,'rect_scale',
		effect.rect_scale,Vector2.ZERO,
		1.5,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
