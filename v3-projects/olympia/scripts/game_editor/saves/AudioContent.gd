extends Label

var loader = AudioLoader.new()
onready var panel = get_parent().get_parent().get_parent()
onready var root = panel.get_parent()
onready var audio_player = $AudioPlayer

func image_selected(path: String) -> void:
	if path != '':
		var file_name = path.get_file()
		var stream = loader.loadfile(path)
		
		root.GameMap.parallels[root.selected_block_index].audio.audio_file_name = file_name
		root.GameMap.parallels[root.selected_block_index].audio.stream = stream
		
		text = file_name
		audio_player.stream = stream
		ProjectSettings.set('save_enabled',true)

func _ready() -> void:
	get_node('Play').connect('pressed',audio_player,'play')
	root.get_node('AudioLoader').connect('file_selected',self,'image_selected')
	
	text = root.GameMap.parallels[root.selected_block_index].audio.audio_file_name
	audio_player.stream = root.GameMap.parallels[root.selected_block_index].audio.stream
