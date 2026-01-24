extends Control

var hovered = false
onready var validation_screen = get_parent().get_parent()
onready var question_screen = validation_screen.get_parent()
onready var control_screen = question_screen.get_parent().get_parent()
onready var root = control_screen.get_parent()

var tween = Tween.new()

onready var name_label = $Name
onready var content = $Content

func on_hover(hovering: bool) -> void:
	if root.state == root.STATE.SUBMITTING:
		return
	hovered = hovering

func _ready():
	add_child(tween)
	name_label.connect('mouse_entered',self,'on_hover',[true])
	name_label.connect('mouse_exited',self,'on_hover',[false])
	call_deferred('align_size')

func _process(delta):
	rect_min_size.y = lerp(
		rect_min_size.y,
		150 + (content.rect_size.y if hovered else 0),
		min(1,15 * delta)
	)

func align_size() -> void:
	var size_y = name_label.rect_size.y
	rect_min_size.y = size_y
	$Name/Subtract.rect_size.y = size_y
	$Name/Points.rect_size.y = size_y
	$Name/Add.rect_size.y = size_y
	$Name/Time.rect_size.y = size_y
	content.rect_position.y = size_y
