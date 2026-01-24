extends Node2D

export var paused = true

var tween: Tween = Tween.new()
onready var load_circle = $LoadCircle
onready var server_listener = $ServerListener

var directory: Directory = Directory.new()

onready var game_list = $Scroll/VBox
onready var name_input = $Name
var game_cache = {}

var hash_key = "olympia"

func on_host_button_click(event: InputEvent,game_node) -> void:
	if paused:
		return
	if not (event is InputEventMouseButton and event.button_index == BUTTON_LEFT and event.is_pressed()) and not (event is InputEventScreenTouch and event.pressed):
		return
	if not weakref(game_node).get_ref():
		return
	
	if game_node.selected:
		if name_input.text == '':
			return
		
		paused = true
		
		ProjectSettings.set("ip",game_node.ip)
		ProjectSettings.set("port",game_node.port)
		ProjectSettings.set("name",name_input.text)
		
		tween.interpolate_property(
			load_circle,"scale",
			load_circle.scale,Vector2(3,3),
			.5,Tween.TRANS_EXPO,Tween.EASE_IN
		)
		tween.start()
		
		get_tree().create_timer(.6).connect('timeout',get_tree(),'change_scene',['res://scenes/play/MainScene.tscn'])
	else:
		for game_node2 in game_list.get_children():
			if game_node2.selected and game_node2 != game_node:
				game_node2.selected = false
				var stylebox = game_node2.get_stylebox('normal')
				tween.remove(stylebox,'bg_color')
				tween.interpolate_property(
					stylebox,'bg_color',
					stylebox.bg_color,game_list.get_node('Template').get_stylebox('normal').bg_color,
					2,Tween.TRANS_EXPO,Tween.EASE_OUT
				)
				tween.start()
		game_node.selected = true
		var stylebox = game_node.get_stylebox('normal')
		tween.remove(stylebox,'bg_color')
		tween.interpolate_property(
			stylebox,'bg_color',
			stylebox.bg_color,Color(.2,.1,.6),
			2,Tween.TRANS_EXPO,Tween.EASE_OUT
		)
		tween.start()

func _on_new_server(server_info):
	if server_info.name.substr(0,hash_key.length()).to_lower() != hash_key or game_cache.has(server_info.key):
		return
	
	var server_name = server_info.name.substr(hash_key.length(),server_info.name.length() - hash_key.length())
	
	var key = server_info.key
	
	var game_node: Label = game_list.get_node("Template").duplicate()
	game_node.text = server_name
	game_node.name = server_name
	game_node.ip = server_info.ip
	game_node.port = server_info.port
	game_node.show()
	game_list.add_child(game_node)
	
	game_cache[key] = game_node
	game_node.call_deferred('connect','gui_input',self,'on_host_button_click',[game_node])

func _on_remove_server(key):
	if game_cache.has(key) and weakref(game_cache[key]).get_ref():
		game_cache[key].queue_free()

func _ready() -> void:
	$Name.placeholder_text = Main.translate('USERNAME')
	
	ProjectSettings.set("selected_game",null)
	server_listener.connect('new_server',self,'_on_new_server')
	server_listener.connect('remove_server',self,'_on_remove_server')
	server_listener.start()
	add_child(tween)
	
	load_circle.show()
	
	yield(get_tree().create_timer(.1),'timeout')
	
	tween.interpolate_property(
		load_circle,'scale',
		load_circle.scale,Vector2(0,0),
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	get_tree().create_timer(.5).connect('timeout',self,'set',['paused',false])

func _process(delta):
	pass
