extends Panel

export var switching: bool = false

onready var root = get_parent()
var tween = Tween.new()

onready var question_container: PackedScene = preload('res://scenes/game_editor/containers/question.tscn')
onready var intro_container: PackedScene = preload('res://scenes/game_editor/containers/intro.tscn')
onready var audio_container: PackedScene = preload('res://scenes/game_editor/containers/audio.tscn')
onready var current_container: VBoxContainer

func _ready() -> void:
	add_child(tween)

func set_block(block_info) -> void:
	if typeof(block_info) == TYPE_NIL:
		if current_container and weakref(current_container).get_ref():
			remove_child(current_container.get_parent())
			current_container.get_parent().queue_free()
		return
	
	switching = true
	
	match block_info.type:
		'intro':
			current_container = intro_container.instance().get_node('VBox')
		'question':
			current_container = question_container.instance().get_node('VBox')
			
			current_container.get_node('Validation').rect_min_size.y = 225 if (block_info.question.type or block_info.normal_question.multiple_choice) else 0
		'audio':
			current_container = audio_container.instance().get_node('VBox')
	
	current_container.get_parent().show()
	add_child(current_container.get_parent())
	move_child(current_container.get_parent(),0)
	
	switching = false
