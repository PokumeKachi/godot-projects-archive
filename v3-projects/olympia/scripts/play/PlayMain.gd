extends Node2D

signal lock_answer

export var current_answer_index: int = -1
export var matching_pattern: Array = []

var counting: bool = false
var start_time: float
var total_time: float

export var current_question_info: Dictionary

export var paused: bool = true
export var audio_toggled: bool = true

onready var start_screen: Node2D = $StartScreen
onready var play_screen: Node2D = $PlayScreen
onready var game_over_screen: Node2D = $GameOverScreen
onready var foreground: ColorRect = game_over_screen.get_node('Foreground')

onready var intro_screen: Control = play_screen.get_node('intro')
onready var question_screen: Control = play_screen.get_node('question')
var current_screen: Control

onready var player_list = $Players

onready var load_circle: Sprite = $LoadCircle
var tween = Tween.new()

onready var my_score = player_list.get_node('VBox/Reserved')

var client: StreamPeerTCP = StreamPeerTCP.new()
var port = ProjectSettings.get('port')
var username = ProjectSettings.get('name')

export var packets: Array
export var state: String = 'connecting'

var audio_players = []

func get_data():
	var bytes = client.get_available_bytes()
	if bytes > 0:
		var info = client.get_var(true)
		
		if info:
			packets.append(info)
			print("The client received " + String(info))
func send_data(packet):
	while client.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		pass
	client.put_var(packet,true)
func get_audio_players():
	return audio_players

func audio(packet) -> void:
	for audio_stream in packet.audio:
		var audio_player = AudioStreamPlayer.new()
		if not audio_toggled:
			audio_player.volume_db = -80
		audio_player.stream = audio_stream
		add_child(audio_player)
		audio_player.play()
		audio_players.push_back(audio_player)
		get_tree().create_timer(audio_player.stream.get_length() + 0.1).connect('timeout',audio_player,'queue_free')

func transition() -> void:
	current_answer_index = -1
	matching_pattern = []
	
	tween.interpolate_property(
		current_screen,'rect_position:y',
		current_screen.rect_position.y,2000,
		1,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
	get_tree().create_timer(1).connect('timeout',current_screen,'queue_free')

func intro(info):
	current_screen = intro_screen.duplicate()
	current_screen.show()
	
	current_screen.get_node('title').text = info.title
	current_screen.get_node('title/subtitle').text = info.subtitle
	current_screen.rect_scale = Vector2(25,20)
	tween.interpolate_property(
		current_screen,'rect_scale',
		current_screen.rect_scale,Vector2(1,1),
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	get_tree().create_timer(1).connect('timeout',self,'send_data',[{'info_type':'check'}])
	play_screen.add_child(current_screen)

func question(info) -> void:
	current_screen = question_screen.duplicate()
	current_screen.show()
	
	current_question_info = info
	
	match info.question_type:
		0:
			var normal_question_ui = current_screen.get_node('Normal')
			normal_question_ui.show()
			
			match info.content_type:
				'text':
					var text_content = normal_question_ui.get_node('Content/Text')
					text_content.text = info.content
					text_content.show()
				'image':
					var image_content = normal_question_ui.get_node('Content/Image')
					image_content.texture = info.content
					image_content.show()
			
			if info.multiple_choice:
				normal_question_ui.get_node('MultipleChoice').show()
				var multiple_choice_box = normal_question_ui.get_node('MultipleChoice/VBox')
				var answer_template = normal_question_ui.get_node('TemplateAnswer')
				
				for i in range(info.answers.size()):
					var answer = answer_template.duplicate()
					answer.text = info.answers[i]
					answer.show()
					multiple_choice_box.add_child(answer)
			else:
				normal_question_ui.get_node('Answer').show()
				current_screen.get_node('Submit').show()
		1:
			var matching_question_ui = current_screen.get_node('Matching')
			matching_question_ui.show()
			
			for column_index in range(info.content.size()):
				var column = matching_question_ui.get_node('Columns').get_child(column_index)
				for answer_info in info.content[column_index]:
					var match_node = column.get_node('Template').duplicate()
					match_node.show()
					
					match answer_info.content_type:
						'text':
							var text_content = match_node.get_node('TextContent')
							text_content.text = answer_info.text_content
							text_content.show()
						'image':
							var image_content = match_node.get_node('ImageContent')
							if answer_info.image_content:
								image_content.texture = answer_info.image_content
							image_content.show()
					column.add_child(match_node)
			for i in range(info.content[0].size()):
				matching_pattern.append([])
			current_screen.get_node('Submit').show()
	
	if info.time_limit:
		current_screen.get_node('Timer').show()
		counting = true
		start_time = Time.get_ticks_msec()
		total_time = info.time_limit
	
	current_screen.rect_scale = Vector2(20,25)
	tween.interpolate_property(
		current_screen,'rect_scale',
		current_screen.rect_scale,Vector2(1,1),
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	play_screen.add_child(current_screen)

func update_score(packet) -> void:
	var score_data = packet.score_data
	for player in score_data.keys():
		var score = score_data[player]
	
		var player_node = my_score
		if player != username:
			player_node = player_list.get_node('VBox').get_node(player)
		
		player_node.get_node('Points').update_score(score)

func submission_lock(packet) -> void:
	counting = false
	match current_question_info.question_type:
		0:
			var submit_screen = current_screen.get_node('Normal')
			var multiple_choice_container = submit_screen.get_node('MultipleChoice/VBox')
			
			for answer in multiple_choice_container.get_children():
				answer.lock()
			
			current_screen.get_node('Submit').hide()
			submit_screen.get_node('Answer').focus_mode = Control.FOCUS_NONE
			submit_screen.get_node('Answer').text = ''
			match typeof(packet.answer):
				TYPE_STRING:
					submit_screen.get_node('Answer').text = packet.answer
				TYPE_INT:
					multiple_choice_container.get_child(packet.answer).set_selected()

func multiple_choice_pattern(packet):
	var pattern = packet.pattern
	var submit_screen = current_screen.get_node('Normal')
	var multiple_choice_container = submit_screen.get_node('MultipleChoice/VBox')
	
	for i in range(pattern.size()):
		var answer = multiple_choice_container.get_child(i)
		answer.set_validity(pattern[i])

func start(packet):
	for player_name in packet.names:
		var node = player_list.get_node('VBox/Template').duplicate()
		node.text = player_name
		node.name = player_name
		node.show()
		player_list.get_node('VBox').add_child(node)
	
	tween.interpolate_property(
		start_screen,'global_position:x',
		start_screen.global_position.x,-1920,
		1,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.interpolate_property(
		player_list,'rect_position:x',
		-2000,player_list.rect_position.x,
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	player_list.show()
	player_list.enabled = true
	play_screen.show()
	
	get_tree().create_timer(1).connect('timeout',start_screen,'queue_free')

func game_over(packet) -> void:
	game_over_screen.show()
	
	tween.interpolate_property(
		foreground,'color:a',
		foreground.color.a,1,
		1,Tween.TRANS_EXPO,Tween.EASE_IN
	)
	tween.start()
	
	yield(get_tree().create_timer(1),'timeout')
	
	start_screen.queue_free()
	play_screen.queue_free()
	player_list.queue_free()
	
	tween.interpolate_property(
		foreground,'color:a',
		foreground.color.a,0,
		1,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	yield(get_tree().create_timer(1),'timeout')
	
	var index = 0
	
	for info in packet.leaderboard:
		var player_node: Label = game_over_screen.get_node('PlayerList/VBox/Template').duplicate()
		player_node.text = info.name
		player_node.get_node('Points').text = String(info.score)
		game_over_screen.get_node('PlayerList/VBox').add_child(player_node)
		
		var stylebox = player_node.get_stylebox('normal').duplicate()
		if index < 3:
			match index:
				0:
					stylebox.bg_color = Color8(200,200,50)
				1:
					stylebox.bg_color = Color8(150,150,150)
				2:
					stylebox.bg_color = Color8(150,75,25)
		else:
			if info.name == username:
				player_node.text = 'YOU'
				stylebox.bg_color = Color(.6,.2,.1)
			
		tween.interpolate_property(
			player_node,'modulate:a',
			0,1,
			.5,Tween.TRANS_QUART,Tween.EASE_OUT
		)
		
		player_node.add_stylebox_override('normal',stylebox)
		
		tween.start()
		player_node.show()
		
		if index < 3:
			yield(get_tree().create_timer(.25),'timeout')
		
		index += 1

func join() -> void:
	var ip = ProjectSettings.get('ip')
	var port = ProjectSettings.get('port')
	if not ip or not port:
		get_tree().change_scene('res://scenes/menus/MainMenu.tscn')
	while true:
		var result = client.connect_to_host(String(ip),int(port))

		if result == OK:
			break
		
		yield(get_tree().create_timer(.1),'timeout')
	start_screen.get_node('Message').text = Main.translate('CONNECTED, THE GAME WILL START SOON')
	send_data({
		'info_type' : 'regis',
		'name' : username,
	})
	state = 'waiting'

func _ready():
	add_child(tween)
	start_screen.get_node('Message').text = Main.translate('CONNECTING TO SERVER...')
	get_tree().auto_accept_quit = false
	load_circle.show()
	
	yield(get_tree().create_timer(.1),'timeout')
	
	tween.interpolate_property(
		load_circle,'scale',
		load_circle.scale,Vector2(0,0),
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	var timer: SceneTreeTimer = get_tree().create_timer(.6)
	timer.connect('timeout',self,'join')
	timer.connect('timeout',self,'set',['paused',false])

func _process(delta):
	if paused:
		return
	get_data()
	for packet in packets:
		if packet.info_type.length():
			var info = packet.info_type
			
			match info:
				'start':
					start(packet)
				'audio':
					audio(packet)
				'intro':
					intro(packet)
				'question':
					question(packet)
				'multiple_choice_pattern':
					multiple_choice_pattern(packet)
				'submission_lock':
					submission_lock(packet)
				'update_score':
					update_score(packet)
				'game_over':
					game_over(packet)
				'transition':
					transition()
				'q':
					get_tree().change_scene('res://scenes/menus/MainMenu.tscn')
	packets.clear()
	
	if counting:
		var time_left = total_time * 1000 - (Time.get_ticks_msec() - start_time)
		current_screen.get_node('Timer').text = '%.2f' % max((round(time_left / 10)/100.0),0)

func _notification(what):
	if what == NOTIFICATION_WM_QUIT_REQUEST:
		send_data({'info_type':'q'})
		get_tree().quit()
func _exit_tree():
	get_tree().auto_accept_quit = true
