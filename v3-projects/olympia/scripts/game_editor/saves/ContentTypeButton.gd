extends Panel

var tween = Tween.new()
onready var container = get_parent()
onready var panel = container.get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

onready var text_button = $Text
onready var image_button = $Image
onready var selection = $Selection

func toggle(content_type) -> void:
	if panel.switching:
		return
	root.GameMap.blocks[root.selected_block_index].normal_question.content_type = content_type
	container.get_node('TextContent').visible = content_type == 'text'
	container.get_node('ImageContent').visible = content_type == 'image'
	
	tween.remove(selection,'rect_position:x')
	tween.interpolate_property(
		selection,"rect_position:x",
		selection.rect_position.x,5 if container.get_node('TextContent').visible else 375,
		.25,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	add_child(tween)
	
	container.get_node('TextContent').visible = root.GameMap.blocks[root.selected_block_index].normal_question.content_type == 'text'
	container.get_node('ImageContent').visible = root.GameMap.blocks[root.selected_block_index].normal_question.content_type == 'image'
	
	selection.rect_position.x = 5 if container.get_node('TextContent').visible else 375
	
	text_button.connect('pressed',self,'toggle',['text'])
	image_button.connect('pressed',self,'toggle',['image'])
