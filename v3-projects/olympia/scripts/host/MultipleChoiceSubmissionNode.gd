extends Control

var hovered = false
onready var validation_screen = get_parent().get_parent()
onready var question_screen = validation_screen.get_parent()
onready var control_screen = question_screen.get_parent().get_parent()
onready var root = control_screen.get_parent()

var tween = Tween.new()

onready var content = $Content
onready var names = $Names

func on_hover(hovering: bool) -> void:
	if root.state == root.STATE.SUBMITTING:
		return
	hovered = hovering

func _ready() -> void:
	add_child(tween)
	content.connect('mouse_entered',self,'on_hover',[true])
	content.connect('mouse_exited',self,'on_hover',[false])
	call_deferred('align_size')

func _process(delta):
	rect_min_size.y = lerp(
		rect_min_size.y,
		150 + (names.rect_size.y if hovered else 0),
		min(1,15 * delta)
	)

func align_size() -> void:
	var size_y = content.rect_size.y
	rect_min_size.y = size_y
	$Content/Subtract.rect_size.y = size_y
	$Content/Points.rect_size.y = size_y
	$Content/Add.rect_size.y = size_y
	names.rect_position.y = size_y
