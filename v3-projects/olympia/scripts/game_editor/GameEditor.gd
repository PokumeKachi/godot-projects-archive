extends Node2D

export var paused = true
export var editing = false

export var edit_mode = false
export var selected_block_index: int = -1

export var GameMap: Resource = DataLoader.new()
export var path: String = 'user://contests/' + ProjectSettings.get('selected_game') + '.res'

onready var camera: Camera2D = get_node('Camera')
var tween: Tween = Tween.new()
onready var main_background: Sprite = get_node('MainBackground')
onready var load_circle: Sprite = $LoadCircle

onready var UI: Control = get_node('UI')
onready var save_button: Button = UI.get_node('Save')

onready var add_gui: Panel = get_node('Add')
onready var add_button_rotation: Node2D = add_gui.get_node('RotationHelper')
onready var add_button: Button = add_button_rotation.get_node('Button')

onready var edit_panel: Panel = get_node('EditPanel')

onready var view: Node2D = get_node('View')
onready var blocks: Node2D = view.get_node('Blocks')
onready var parallels: Node2D = view.get_node('Parallels')

onready var hovering_sprite: Sprite = null
onready var hovering_block: Polygon2D = null

var dragging_block = null

func map(v,a,b,x,y):
	return float(v - a) / (float(b) - float(a)) * (float(y) - float(x)) + float(x)

func show_edit_panel(selecting: bool) -> void:
	editing = selecting
	tween.remove(edit_panel,'rect_size:y')
	tween.interpolate_property(
		edit_panel,'rect_size:y',
		edit_panel.rect_size.y,1080 if selecting else 0,
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	if selecting:
		edit_panel.show()
	else:
		get_tree().create_timer(.25).connect('timeout',edit_panel,'hide')

onready var new_block_buttons = add_gui.get_node('Background/Options')

const scroll_offset = 25.0

func update_background(delta) -> void:
	main_background.global_position = lerp(
		main_background.global_position,
		view.transform.origin / scroll_offset,
		5.0 * delta
	)

func block_hovering(delta:float) -> void:
	if Input.is_action_pressed('rmb') or editing:
		return
	var mouse_position: Vector2 = get_global_mouse_position()
	
	for block_node in blocks.get_children():
		if block_node.name == 'Start' or block_node.name == 'End':
			continue
		if !block_node.visible or !weakref(block_node).get_ref():
			continue
		if block_node.drag:
			continue
		if Geometry.is_point_in_polygon(mouse_position - block_node.global_position,block_node.get_polygon()):
			if block_node != hovering_block:
				if hovering_sprite != null and weakref(hovering_sprite).get_ref():
					hovering_sprite.modulate.a = 1
				var sprite:Sprite = block_node.get_node('Sprite')
				hovering_sprite = sprite
				hovering_block = block_node
				sprite.modulate.a = .75
			return
	
	for block_node in parallels.get_children():
		if !block_node.visible or !weakref(block_node).get_ref():
			continue
		if block_node.drag:
			continue
		if Geometry.is_point_in_polygon(mouse_position - block_node.global_position,block_node.get_polygon()):
			if block_node != hovering_block:
				if hovering_sprite != null and weakref(hovering_sprite).get_ref():
					hovering_sprite.modulate.a = 1
				var sprite:Sprite = block_node.get_node('Sprite')
				hovering_sprite = sprite
				hovering_block = block_node
				sprite.modulate.a = .75
			return
	
	if hovering_sprite != null and weakref(hovering_sprite).get_ref():
		hovering_sprite.modulate.a = 1
		hovering_sprite = null
		hovering_block = null

func block_dragging(delta: float) -> void:
	if dragging_block:
		dragging_block.get_node('Sprite').modulate = Color(.65,.65,.65)
		if blocks.is_a_parent_of(dragging_block):
			var target_pos: float = clamp(
				stepify(get_global_mouse_position().x - blocks.global_position.x,210),
				210,
				210 * GameMap.blocks.size()
			)
			dragging_block.transform.origin.x = lerp(
				dragging_block.transform.origin.x,
				target_pos,
				min(delta * 20,1)
			)
			var target_index = int(target_pos / 210) - 1
			var current_index = dragging_block.get_index() - 2
			if current_index != target_index:
				blocks.move_child(blocks.get_child(target_index + 2),dragging_block.get_index())
				blocks.move_child(dragging_block,target_index + 2)
				
				var cache = GameMap.blocks[current_index]
				GameMap.blocks[current_index] = GameMap.blocks[target_index]
				GameMap.blocks[target_index] = cache
				ProjectSettings.set('save_enabled',true)
			
		if parallels.is_a_parent_of(dragging_block):
			var target_pos: float = clamp(
				stepify(get_global_mouse_position().x - parallels.global_position.x,210),
				0,
				210 * (GameMap.blocks.size() + 1)
			)
			dragging_block.transform.origin.x = lerp(
				dragging_block.transform.origin.x,
				target_pos,
				min(delta * 20,1)
			)
			if GameMap.parallels[dragging_block.get_index()].index != int(target_pos / 210):
				ProjectSettings.set('save_enabled',true)
				GameMap.parallels[dragging_block.get_index()].index = int(target_pos / 210)

func on_mouse_click(pressed: bool,mouse_position: Vector2) -> void:
	if editing:
		return
	
	if pressed:
		var target: Polygon2D
		
		for block_node in blocks.get_children():
			if block_node.name == 'Start' or block_node.name == 'End':
				continue
			if !block_node.visible or !weakref(block_node).get_ref():
				continue
			if Geometry.is_point_in_polygon(mouse_position - block_node.global_position,block_node.get_polygon()):
				target = block_node
		for block_node in parallels.get_children():
			if !block_node.visible or !weakref(block_node).get_ref():
				continue
			if Geometry.is_point_in_polygon(mouse_position - block_node.global_position,block_node.get_polygon()):
				target = block_node
		
		if target == null or not weakref(target).get_ref():
			return
		var index = target.get_index() - (2 if blocks.is_a_parent_of(target) else 0)
		if index == selected_block_index:
			return
		
		if edit_mode:
			show_edit_panel(true)
			selected_block_index = index
			var block_info
			
			if blocks.is_a_parent_of(target):
				block_info = GameMap.blocks[selected_block_index]
			if parallels.is_a_parent_of(target):
				block_info = GameMap.parallels[selected_block_index]
			
			edit_panel.call_deferred('set_block',block_info)
		else:
			dragging_block = target
			target.drag = true
	else:
		if dragging_block:
			dragging_block.drag = false
			dragging_block.get_node('Sprite').modulate = Color(1,1,1)
			dragging_block = null

func _init() -> void:
	if GameMap.save_exists(path):
		GameMap = GameMap.load_data(path)

func _ready() -> void:
	for node in Main.get_all_children(self):
		if node.get('text') and typeof(node.get('text')) == TYPE_STRING and node.text.length():
			node.text = Main.translate(node.text)
		if node.get('mouse_filter'):
			node.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(tween)
	
	load_circle.show()
	
	yield(get_tree().create_timer(.1),'timeout')
	
	tween.interpolate_property(
		load_circle,'scale',
		load_circle.scale,Vector2(0,0),
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	yield(get_tree().create_timer(.6),'timeout')
	
	paused = false

func _process(delta) -> void:
	update_background(delta)
	
	if paused:
		return
	
	if Input.is_action_just_pressed('lmb'):
		on_mouse_click(true,get_global_mouse_position())
	if Input.is_action_just_released('lmb'):
		on_mouse_click(false,get_global_mouse_position())
	if Input.is_action_just_pressed('save'):
		save_button.save()
	
	block_hovering(delta)
	block_dragging(delta)

const SCROLL_SPEED = 10

func _input(event: InputEvent) -> void:
	if paused:
		return
	if edit_panel.get_rect().has_point(get_global_mouse_position()):
		return
	if (event is InputEventMouseMotion and Input.is_action_pressed('rmb')) or (event is InputEventScreenDrag):
		view.global_position += event.relative * 0.75
	
	if event is InputEventMouseButton and event.is_pressed():
		if edit_panel.get_rect().has_point(get_global_mouse_position()):
			return
		if event.button_index == BUTTON_WHEEL_DOWN:
			pass
		if event.button_index == BUTTON_WHEEL_UP:
			pass
	if event is InputEventScreenTouch:
		on_mouse_click(event.pressed,event.position)
