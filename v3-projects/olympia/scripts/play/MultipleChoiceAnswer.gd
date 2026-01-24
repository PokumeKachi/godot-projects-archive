extends Label

var tween = Tween.new()
onready var base_stylebox = get_stylebox('normal').duplicate()
onready var default_bg_color = base_stylebox.bg_color

func change_bg_color(bg_color: Color) -> void:
	var stylebox = base_stylebox.duplicate()
	tween.interpolate_property(
		stylebox,'bg_color',
		get_stylebox('normal').bg_color,bg_color,
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	add_stylebox_override('normal',stylebox)

func set_validity(correct: bool) -> void:
	if correct:
		pass

func set_selected() -> void:
	change_bg_color(Color(.5,.5,.3,.7))

func lock() -> void:
	disconnect('gui_input',self,'on_click')
	change_bg_color(Color(.2,.2,.2,.7))

func on_click(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.button_index == BUTTON_LEFT and event.is_pressed()) or (event is InputEventScreenTouch and not event.pressed):
		var question_screen = get_parent().get_parent().get_parent().get_parent()
		var play_screen = question_screen.get_parent()
		var root = play_screen.get_parent()
		
		var answer_index = get_index()
		
		if root.current_answer_index == answer_index:
			change_bg_color(base_stylebox.bg_color)
			
			var info = {
				'info_type' : 'answer',
				'answer' : answer_index,
			}
			
			root.send_data(info)
			root.current_answer_index = -1
		else:
			if root.current_answer_index != -1:
				var old_answer = get_parent().get_child(root.current_answer_index)
				var stylebox = base_stylebox.duplicate()
				tween.interpolate_property(
					stylebox,'bg_color',
					old_answer.get_stylebox('normal').bg_color,stylebox.bg_color,
					1,Tween.TRANS_EXPO,Tween.EASE_OUT
				)
				tween.start()
				old_answer.add_stylebox_override('normal',stylebox)
			
			root.current_answer_index = answer_index
			
			var stylebox = base_stylebox.duplicate()
			tween.interpolate_property(
				stylebox,'bg_color',
				get_stylebox('normal').bg_color,Color(.2,.5,.2,.7),
				1,Tween.TRANS_EXPO,Tween.EASE_OUT
			)
			tween.start()
			add_stylebox_override('normal',stylebox)

func _ready():
	add_child(tween)
	add_stylebox_override('normal',base_stylebox.duplicate())
	connect('gui_input',self,'on_click')
