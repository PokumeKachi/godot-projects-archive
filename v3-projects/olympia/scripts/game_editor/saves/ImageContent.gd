extends TextureRect

onready var panel = get_parent().get_parent().get_parent().get_parent().get_parent()
onready var root = panel.get_parent()

func image_selected(path: String) -> void:
	if path != '':
		var image = Image.new()
		var err = image.load(path)
		
		if err == OK:
			var new_texture: ImageTexture = ImageTexture.new()
			new_texture.create_from_image(image)
			texture = new_texture
			
			root.GameMap.blocks[root.selected_block_index].normal_question.image_content = texture.duplicate()
			ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	root.get_node('ImageLoader').connect('file_selected',self,'image_selected')
	
	var content = root.GameMap.blocks[root.selected_block_index].normal_question.image_content
	
	if content:
		texture = content.duplicate()
