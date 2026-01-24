extends Label

var tween = Tween.new()
onready var panel = get_parent()
onready var root = panel.get_parent()

func on_click(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.button_index == BUTTON_LEFT) or (event is InputEventScreenTouch):
		if event.is_pressed():
			return
		root.show_edit_panel(false)
		root.selected_block_index = -1
		root.paused = true
		panel.set_block(null)
		get_tree().create_timer(.25).connect('timeout',root,'set',['paused',false])

func _ready() -> void:
	connect('gui_input',self,'on_click')
	
	var base_stylebox = get_stylebox('normal')
	var hover_stylebox = base_stylebox.duplicate()
	hover_stylebox.bg_color += Color(.05,.05,.05)
	connect('mouse_entered',self,'add_stylebox_override',['normal',hover_stylebox])
	connect('mouse_exited',self,'add_stylebox_override',['normal',base_stylebox])
