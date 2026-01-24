extends Button

onready var root = get_parent().get_parent()

func on_click() -> void:
	root.get_node('ControlScreen/Controls').get_node('question').hide()
	root.get_node('ControlScreen/Controls').get_node('intro').hide()
	if root.state == root.STATE.PROCEEDABLE:
		root.state = root.STATE.NONE
		if root.current_block_index > -1:
			if root.current_block_info.type == 'question' or root.current_block_info.type == 'intro':
				for client in root.clients:
					root.send_data(client,{'info_type':'transition'})
				yield(get_tree().create_timer(.5),"timeout")
		
		root.current_block_index += 1
		
		if root.current_block_index == root.GameMap.blocks.size():
			root.state = root.STATE.GAME_OVER
			return
		root.current_block_info = root.GameMap.blocks[root.current_block_index]
		root.state = root.STATE.TRANSITION
		
		root.play_audio()

func _ready() -> void:
	connect('button_up',self,'on_click')

func _process(delta):
	rect_position.x = lerp(rect_position.x,860 if root.state == root.STATE.PROCEEDABLE else 960,min(10 * delta,1))
