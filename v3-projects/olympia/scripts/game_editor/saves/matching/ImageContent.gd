extends TextureRect

export var selecting: bool = false

onready var answer = get_parent()
onready var column = answer.get_parent().get_parent()
onready var panel = column.get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

export onready var answer_index = answer.index
onready var column_index = column.get_index()

func image_selected(path: String) -> void:
	if not selecting:
		return
	
	selecting = false
	
	if path != '':
		answer_index = answer.index
		
		var image = Image.new()
		var err = image.load(path)
		
		if err == OK:
			var new_texture: ImageTexture = ImageTexture.new()
			new_texture.create_from_image(image)
			texture = new_texture
			
			root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].image_content = new_texture
			ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	root.get_node('ImageLoader2').connect('file_selected',self,'image_selected')
	
	var content = root.GameMap.blocks[root.selected_block_index].matching_question.columns[column_index][answer_index].image_content
	
	if content:
		texture = content
