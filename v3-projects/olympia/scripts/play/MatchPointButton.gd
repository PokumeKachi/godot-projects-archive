extends Button

onready var answer = get_parent().get_parent()
onready var column = answer.get_parent()
onready var right_column = column.get_parent().get_node_or_null('Right')
onready var question_screen = column.get_parent().get_parent().get_parent()
onready var play_screen = question_screen.get_parent()
onready var root = play_screen.get_parent()

onready var line: Line2D = $Line

var matching: bool = false
var hovered: bool = false
var target_match
var target_match_distance

var hovered_match_line: Line2D

onready var answer_index = answer.get_index() - 1

func is_point_on_line_segment(A: Vector2, B: Vector2, C: Vector2):
	A = lerp(A,B,.2)
	B = lerp(B,A,.2)
	return C.x >= min(A.x, B.x) and C.x <= max(A.x, B.x) and C.y >= min(A.y, B.y) and C.y <= max(A.y, B.y)

func is_on_line(point: Vector2, line_start: Vector2, line_end: Vector2, distance: int):
	var line_direction = line_end - line_start
	var point_vector = point - line_start
	var projection = point_vector.dot(line_direction) / line_direction.length_squared()

	var closest_point = line_start + projection * line_direction
	
	if is_point_on_line_segment(line_start,line_end,closest_point) and point.distance_to(closest_point) <= distance:
		return true
	
	return false

func on_click() -> void:
	if column.matching_answer_index == -1:
		column.matching_answer_index = answer_index
		matching = true

func _ready() -> void:
	if answer_index == -1:
		set_process(false)
		set_process_input(false)
		return
	connect('pressed',self,'on_click')
	connect('mouse_entered',self,'set',['hovered',true])
	connect('mouse_exited',self,'set',['hovered',false])
	line.add_point(Vector2.ZERO)
	line.add_point(Vector2.ZERO)

const range1 = 0.25
const range2 = 0.85

func _process(delta: float) -> void:
	if hovered_match_line:
		hovered_match_line.self_modulate = Color(1,1,1)
		hovered_match_line = null
	if target_match:
		target_match.modulate.r = 0
		target_match = null
	target_match_distance = 0
	
	while line.points.size() < 2:
		line.add_point(Vector2.ZERO)
	if matching:
		var mouse_position = get_global_mouse_position() - line.global_position
		line.set_point_position(1,mouse_position)
		self_modulate.r = 10
		
		for children in right_column.get_children():
			if  children.name == 'Template':
				continue
			var match_point = children.get_node('MatchPoint/Point')
			var distance = match_point.rect_global_position.distance_squared_to(get_global_mouse_position())
			if not target_match or target_match_distance > distance:
				target_match = match_point
				target_match_distance = distance
		if target_match:
			if target_match_distance > 50000:
				target_match = null
			else:
				target_match.modulate.r = 10
	elif column.matching_answer_index == -1:
		line.set_point_position(1,Vector2.ZERO)
		self_modulate.r = 0
		
		var match_info = root.matching_pattern[answer_index]
		
		while get_child_count() <= match_info.size():
			var clone = line.duplicate()
			#clone.default_color = Color(rand_range(range1,range2),rand_range(range1,range2),rand_range(range1,range2),1)
			while clone.points.size() < 2:
				clone.add_point(Vector2.ZERO)
			add_child(clone)
		
		while get_child_count() > match_info.size() + 1:
			get_child(get_child_count() - 1).queue_free()
		
		for i in range(1,get_child_count()):
			var match_line: Line2D = get_child(i)
			match_line.set_point_position(1,
				lerp(
					match_line.points[1],
					Vector2(450,(match_info[i - 1] - answer_index) * 260),
					min(1,15 * delta)
				)
			)
			var A = match_line.global_position + match_line.points[0]
			var B = match_line.global_position + match_line.points[1]
			var C = get_global_mouse_position()
			
			if is_on_line(C,A,B,match_line.width * 2) and hovered_match_line == null:
				hovered_match_line = match_line
		if hovered_match_line:
			hovered_match_line.self_modulate = Color(5,0,0)
		
func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.is_pressed() and event.button_index == BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		if hovered:
			return
		
		if matching:
			if target_match:
				var match_index = target_match.get_parent().get_parent().get_index() - 1
				
				if not match_index in root.matching_pattern[answer_index]:
					root.matching_pattern[answer_index].append(match_index)
				
				target_match.modulate = Color8(0,250,150)
				target_match = null
			
			matching = false
			column.matching_answer_index = -1
			ProjectSettings.set('save_enabled',true)
		else:
			if hovered_match_line:
				var A = hovered_match_line.global_position + hovered_match_line.points[0]
				var B = hovered_match_line.global_position + hovered_match_line.points[1]
				var C = get_global_mouse_position()
				
				var match_index = hovered_match_line.get_index() - 1
				
				root.matching_pattern[answer_index].remove(match_index)
				
				hovered_match_line.queue_free()
				hovered_match_line = null
				ProjectSettings.set('save_enabled',true)
