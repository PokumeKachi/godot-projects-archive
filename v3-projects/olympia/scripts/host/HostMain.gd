extends Node2D

enum STATE {
	NONE,
	WAITING,
	PROCEEDABLE,
	TRANSITION,
	INTRO,
	SUBMITTING,
	VALIDATING,
	GAME_OVER
}

signal hosted

var path = "user://contests/" + ProjectSettings.get("selected_game") + ".res"
export var GameMap: Resource = DataLoader.new()
export var paused: bool = true
export var audio_toggled: bool = true
export var validate_toggled = false
export var state = STATE.WAITING

onready var advertiser = get_node("ServerAdvertiser")

onready var start_screen: Node2D = get_node("StartScreen")
onready var start_button: Button = start_screen.get_node('Start')

onready var control_screen: Node2D = get_node("ControlScreen")
onready var game_over_screen = $GameOverScreen
onready var foreground = game_over_screen.get_node('Foreground')
var current_panel: Control

onready var player_list: ScrollContainer = get_node('Players')

onready var load_circle = $LoadCircle
onready var background = $MainBackground
var tween: Tween = Tween.new()

var server: TCP_Server = TCP_Server.new()
var port = 49152

export var clients = []

export var current_block_index = -1
export var current_block_info: Dictionary

export var audio_cache = {}

class sort_hehe:
	static func custom_sort(a,b) -> bool:
		return a.score > b.score
var sort = sort_hehe.new()

func make_unique_stylebox(node):
	node.add_stylebox_override('normal',node.get_stylebox('normal').duplicate())
func update_size_deferred(node1,node2):
	node1.rect_size.y = node2.rect_size.y
func get_data(client) -> void:
	var bytes = client.stream.get_available_bytes()
	if bytes > 0:
		var info = client.stream.get_var(bytes)
		
		if info:
			client.packets.append(info)
			print("The server received " + String(info))
func send_data(client,packet) -> void:
	while client.stream.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		pass
	client.stream.put_var(packet,true)

var audio_players = []

func get_audio_players():
	return audio_players

func play_audio() -> void:
	if (current_block_index + 1) in audio_cache.keys():
		for audio_stream in audio_cache[current_block_index + 1]:
			var audio_player = AudioStreamPlayer.new()
			if not audio_toggled:
				audio_player.volume_db = -80
			audio_player.stream = audio_stream
			add_child(audio_player)
			audio_player.play()
			audio_players.push_back(audio_player)
			get_tree().create_timer(audio_player.stream.get_length() + 0.1).connect('timeout',audio_player,'queue_free')
		for client in clients:
			send_data(client,{
				'info_type' : 'audio',
				'audio' : audio_cache[current_block_index + 1]
			})

func host() -> void:
	while server.listen(port) != OK:
		port += 1
		if port > 65535:
			start_screen.get_node("Message").text = Main.translate('FAILED TO HOST GAME')
			return
	start_screen.get_node("Message").text = Main.translate('HOSTED ON PORT ') + String(port)
	start_button.text = Main.translate('START')
	emit_signal('hosted')
	tween.interpolate_property(
		player_list,'rect_position:x',
		player_list.rect_position.x,-950,
		1.5,Tween.TRANS_QUINT,Tween.EASE_IN_OUT
	)
	tween.interpolate_property(
		player_list,'rect_size:x',
		0,player_list.rect_size.x,
		1.5,Tween.TRANS_QUART,Tween.EASE_IN_OUT
	)
	tween.interpolate_property(
		background,'modulate',
		background.modulate,Color8(65,25,25),
		2,Tween.TRANS_SINE,Tween.EASE_IN_OUT
	)
	tween.start()
	
	start_button.show()
	player_list.show()

func transition() -> void:
	submissions_count = 0
	validate_toggled = false
	for client in clients:
		client.check = false
		client.correct = false
		client.answer_score = 0
		client.answer_time = 0
		client.resubmissions = 0
		client.answer = null
	
	if current_panel:
		current_panel.queue_free()
	current_panel = control_screen.get_node('Controls').get_node_or_null(current_block_info.type).duplicate()
	
	if current_panel:
		match current_block_info.type:
			'intro':
				var info = {
					'info_type' : 'intro',
					'title' : current_block_info.intro.title,
					'subtitle' : current_block_info.intro.subtitle,
				}
				
				current_panel.get_node('Title').text = current_block_info.intro.title
				current_panel.get_node('Subtitle').text = current_block_info.intro.subtitle
				
				for client in clients:
					send_data(client,info)
				state = STATE.INTRO
			'question':
				var info
				
				var content_screen = current_panel.get_node('Content')
				
				if current_block_info.question.type == 0 and not current_block_info.normal_question.multiple_choice:
					current_panel.get_node('Validation/Submissions/Template/Content/Text').show()
				
				if current_block_info.question.type != 0 or not current_block_info.normal_question.multiple_choice:
					var validation_screen = current_panel.get_node('Validation')
					var submission_container = validation_screen.get_node('Submissions')
					var template = submission_container.get_node('Template')
					var reserved_button = submission_container.get_node('Reserved')
					
					make_unique_stylebox(reserved_button)
					
					validation_screen.show()
					
					for client in clients:
						var submission_node = template.duplicate()
						var name_label = submission_node.get_node('Name')
						if current_block_info.question.auto_validation:
							name_label.get_node('Subtract').queue_free()
							name_label.get_node('Points').queue_free()
							name_label.get_node('Add').queue_free()
						var content = submission_node.get_node('Content')
						make_unique_stylebox(name_label)
						make_unique_stylebox(content)
						name_label.text = client.name
						submission_node.name = client.name
						submission_node.show()
						submission_container.add_child(submission_node)
						submission_container.move_child(submission_node,submission_container.get_child_count() - 2)
				
				match current_block_info.question.type:
					0:
						info = {
							'info_type' : 'question',
							'question_type' : current_block_info.question.type,
							'content_type' : current_block_info.normal_question.content_type,
							'content' : '',
							'multiple_choice' : false,
							'answers' : [],
							'time_limit' : current_block_info.question.limit.time
						}
						
						var content_box = content_screen.get_node('Normal')
						
						if current_block_info.normal_question.multiple_choice:
							var validation_screen = current_panel.get_node('MultipleChoice')
							var answer_container = validation_screen.get_node('Answers')
							var template = answer_container.get_node('Template')
							var reserved_button = answer_container.get_node('Reserved')
							
							make_unique_stylebox(reserved_button)
							
							validation_screen.show()
							info.multiple_choice = true
							current_block_info.normal_question.answers.shuffle()
							
							for answer in current_block_info.normal_question.answers:
								info.answers.append(answer.content)
								
								var answer_node = template.duplicate()
								var content = answer_node.get_node('Content')
								var name_container = answer_node.get_node('Names')
								
								if current_block_info.question.auto_validation:
									content.get_node('Subtract').queue_free()
									content.get_node('Points').queue_free()
									content.get_node('Add').queue_free()
								make_unique_stylebox(content)
								content.text = answer.content
								answer_node.show()
								answer_container.add_child(answer_node)
								answer_container.move_child(answer_node,answer_container.get_child_count() - 2)
						
						match current_block_info.normal_question.content_type:
							'text':
								var text_content = content_box.get_node('Text')
								text_content.text = current_block_info.normal_question.text_content
								info.content = current_block_info.normal_question.text_content
								text_content.show()
							'image':
								var image_content = content_box.get_node('Image')
								
								if current_block_info.normal_question.image_content:
									image_content.texture = current_block_info.normal_question.image_content
								info.content = current_block_info.normal_question.image_content
								image_content.show()
						content_box.show()
					1:
						info = {
							'info_type' : 'question',
							'question_type' : current_block_info.question.type,
							'content' : [],
							'time_limit' : current_block_info.question.limit.time
						}
						
						var content_box = current_panel.get_node('Content/Matching')
						var columns = content_box.get_node('VBox/Columns')
						var submission_template = current_panel.get_node('Validation/Submissions/Template/Content/MatchingTemplate')
						
						var max_size = 0
						
						for column_index in range(current_block_info.matching_question.columns.size()):
							var column = columns.get_child(column_index)
							var submission_column = submission_template.get_child(column_index)
							info.content.append([])
							for answer_info in current_block_info.matching_question.columns[column_index]:
								var match_node = column.get_node('Template').duplicate()
								column.add_child(match_node)
								match_node.show()
								
								var submission_node = submission_column.get_node('Template').duplicate()
								submission_column.add_child(submission_node)
								submission_node.show()
								
								match answer_info.content_type:
									'text':
										var text_content = match_node.get_node('TextContent')
										text_content.text = answer_info.text_content
										text_content.show()
										
										text_content = submission_node.get_node('TextContent')
										text_content.text = answer_info.text_content
										text_content.show()
									'image':
										var image_content = match_node.get_node('ImageContent')
										if answer_info.image_content:
											image_content.texture = answer_info.image_content
										image_content.show()
										
										image_content = submission_node.get_node('ImageContent')
										if answer_info.image_content:
											image_content.texture = answer_info.image_content
										image_content.show()
								
								info.content[column_index].append({
									'content_type' : answer_info.content_type,
									'text_content' : answer_info.text_content,
									'image_content' : answer_info.image_content,
								})
							max_size = max(max_size,submission_column.rect_size.y)
							submission_template.get_parent().rect_size.y = max_size
						content_box.show()
				
				for client in clients:
					client.answer = null
					send_data(client,info)
				submissions_count = 0
				submission_start = Time.get_ticks_usec()
				state = STATE.SUBMITTING
		
		current_panel.show()
		control_screen.get_node('Controls').add_child(current_panel)

func update_score() -> void:
	var score_data = {}
	
	for client in clients:
		score_data[client.name] = client.score
	
	for client in clients:
		send_data(client,{
			'info_type' : 'update_score',
			'score_data' : score_data
		})
		
		player_list.get_node('VBox').get_node(client.name).get_node('Points').text = String(client.score)

func auto_validate() -> void:
	var info
	
	match current_block_info.question.type:
		0:
			var multiple_choice_container = current_panel.get_node('MultipleChoice')
			var submissions = multiple_choice_container.get_node('Answers')
			
			info = {
				'info_type' : 'multiple_choice_pattern',
				'pattern' : [],
			}
			
			var index = 1
			
			for answer in current_block_info.normal_question.answers:
				var stylebox = submissions.get_child(index).get_node('Content').get_stylebox('normal')
				tween.remove(stylebox,'bg_color')
				tween.interpolate_property(
					stylebox,'bg_color',
					stylebox.bg_color,Color(.1,.3,.2,.7) if answer.correct else Color(.3,.1,.2,.7),
					.5,Tween.TRANS_EXPO,Tween.EASE_OUT
				)
				tween.start()
				info.pattern.append(answer.correct)
				index += 1
			
			for client in clients:
				send_data(client,info)
				
				if client.answer == null:
					continue
				
				var correct_answer = current_block_info.normal_question.answers[int(client.answer)].correct
				client.score += current_block_info.question.score if correct_answer else -current_block_info.question.penalty
	
	update_score()
	
	state = STATE.PROCEEDABLE

func manual_validate() -> void:
	if state == STATE.SUBMITTING:
		state = STATE.NONE
		
		match current_block_info.question.type:
			0:
				if current_block_info.normal_question.multiple_choice:
					var validate_button = current_panel.get_node('MultipleChoice/Answers/Reserved')
					validate_button.show()
					validate_button.text = Main.translate('CONFIRM')
					validate_button.disconnect('pressed',self,'close_submission')
					validate_button.connect('pressed',self,'confirm_validation',[validate_button])
					
					for i in range(current_block_info.normal_question.answers.size()):
						var answer = current_panel.get_node('MultipleChoice/Answers').get_child(i + 1)
						tween.interpolate_property(
							answer.get_node('Content'),'rect_size:x',
							answer.get_node('Content').rect_size.x,1225,
							.5,Tween.TRANS_EXPO,Tween.EASE_OUT
						)
						tween.start()
				else:
					var validate_button = current_panel.get_node('Validation/Submissions/Reserved')
					validate_button.show()
					validate_button.text = Main.translate('CONFIRM')
					validate_button.disconnect('pressed',self,'close_submission')
					validate_button.connect('pressed',self,'confirm_validation',[validate_button])
					
					for client in clients:
						var submission = current_panel.get_node('Validation/Submissions').get_node(client.name)
						tween.interpolate_property(
							submission.get_node('Name'),'rect_size:x',
							submission.get_node('Name').rect_size.x,1050,
							.5,Tween.TRANS_EXPO,Tween.EASE_OUT
						)
						tween.start()
		
		state = STATE.VALIDATING
	elif state == STATE.VALIDATING:
		state = STATE.NONE
		
		match current_block_info.question.type:
			0:
				if current_block_info.normal_question.multiple_choice:
					var answers = current_panel.get_node('MultipleChoice/Answers')
					var pattern = []
					
					for i in range(current_block_info.normal_question.answers.size()):
						pattern.append(int(answers.get_child(i + 1).get_node('Content/Points').text))
					
					for client in clients:
						if client.answer != null:
							client.score += pattern[client.answer]
				else:
					var submissions = current_panel.get_node('Validation/Submissions')
					for client in clients:
						var player_node = submissions.get_node(client.name)
						
						client.score += int(player_node.get_node('Name/Points').text)
		
		update_score()
		
		state = STATE.PROCEEDABLE

func confirm_validation(validate_button) -> void:
	tween.interpolate_property(
		validate_button,'modulate:r',
		validate_button.modulate.r,5,
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	if validate_toggled:
		manual_validate()
		validate_button.disconnect('pressed',self,'confirm_validation')
		validate_button.queue_free()
	
	validate_toggled = not validate_toggled

func update_answer(client) -> void:
	var validation = current_panel.get_node('Validation')
	var submission_container = validation.get_node('Submissions')
	
	match current_block_info.question.type:
		0:
			if current_block_info.normal_question.multiple_choice:
				var multiple_choice_container = current_panel.get_node('MultipleChoice')
				var answer_container = multiple_choice_container.get_node('Answers')
				
				for i in range(current_block_info.normal_question.answers.size()):
					var answer_node = answer_container.get_child(i + 1)
					var player_node = answer_node.get_node('Names').get_node_or_null(client.name)
					
					if player_node:
						player_node.queue_free()
				var target_answer_node = answer_container.get_child(client.answer + 1)
				var name_container = target_answer_node.get_node('Names')
				var player_node = name_container.get_node('Template').duplicate()
				player_node.text = client.name
				player_node.name = client.name
				player_node.show()
				name_container.add_child(player_node)
			else:
				var submission_node = submission_container.get_node_or_null(client.name)
				var name_node = submission_node.get_node('Name')
				var content = submission_node.get_node('Content')
				
				tween.remove(name_node,'modulate')
				tween.interpolate_property(
					name_node,'modulate',
					Color(50,10,10,1),Color(1,1,1),
					1,Tween.TRANS_EXPO,Tween.EASE_OUT
				)
				tween.start()
				
				content.get_node('Text').text = current_block_info.normal_question.answers[client.answer].content if current_block_info.normal_question.multiple_choice else client.answer
				call_deferred('update_size_deferred',content,content.get_node('Text'))
		1:
			var submission_node = submission_container.get_node_or_null(client.name)
			var name_node = submission_node.get_node('Name')
			var content = submission_node.get_node('Content')
			
			tween.remove(name_node,'modulate')
			tween.interpolate_property(
				name_node,'modulate',
				Color(50,10,10,1),Color(1,1,1),
				1,Tween.TRANS_EXPO,Tween.EASE_OUT
			)
			tween.start()
			
			var matching_ui = content.get_node_or_null('MatchingAnswer')
			if matching_ui:
				matching_ui.queue_free()
			matching_ui = content.get_node('MatchingTemplate').duplicate()

func close_submission() -> void:
	for client in clients:
		send_data(client,{
			'info_type' : 'submission_lock',
			'answer' : client.answer
		})
	
	current_panel.get_node('Validation/Submissions/Reserved').hide()
	current_panel.get_node('MultipleChoice/Answers/Reserved').hide()
	
	var ai_chat_box = current_panel.get_node('AI')
	tween.interpolate_property(
		ai_chat_box,'rect_position:y',
		ai_chat_box.rect_position.y,950,
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	ai_chat_box.show()
	
	match current_block_info.question.type:
		0:
			if current_block_info.normal_question.multiple_choice:
				for client in clients:
					if client.answer != -1 and client.answer != null:
						print(client.answer)
						var answer_node = current_panel.get_node('MultipleChoice/Answers').get_child(client.answer + 1)
						var player_node = answer_node.get_node('Names').get_node(client.name)
						player_node.get_node('Time').text = String(client.answer_time)
			else:
				for client in clients:
					var submission_node = current_panel.get_node('Validation/Submissions').get_node(client.name)
					submission_node.get_node('Name/Time').text = String(client.answer_time)
	if current_block_info.question.auto_validation and not (current_block_info.question.type == 0 and not current_block_info.normal_question.multiple_choice):
		auto_validate()
	else:
		manual_validate()

func receive_client() -> void:
	while server.is_connection_available():
		clients.append({
			'name' : null,
			'stream' : server.take_connection(),
			'packets' : [],
			'answer' : null,
			'correct' : false,
			'answer_score' : 0,
			'answer_time' : 0,
			'resubmissions' : 0,
			'check' : false,
			'score' : 0,
		})

func _ready() -> void:
	for node in Main.get_all_children(self):
		if node.get('text') and typeof(node.get('text')) == TYPE_STRING and node.text.length():
			node.text = Main.translate(node.text)
		if node.get('mouse_filter'):
			node.mouse_filter = Control.MOUSE_FILTER_PASS
	start_screen.get_node("Message").text = Main.translate('HOSTING...')
	get_tree().auto_accept_quit = false
	add_child(tween)
	
	if GameMap.save_exists(path):
		GameMap = GameMap.load_data(path)
	
	load_circle.show()
	
	yield(get_tree().create_timer(.1),'timeout')
	
	tween.interpolate_property(
		load_circle,'scale',
		load_circle.scale,Vector2(0,0),
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()

	yield(get_tree().create_timer(.6),"timeout")
	
	paused = false
	
	host()
	advertiser.broadcast_interval = 0.3
	advertiser.serverInfo.name = "olympia" + ProjectSettings.get("selected_game")
	advertiser.serverInfo.port = port
	advertiser.start()
	
	var index = 0
	
	for block_info in GameMap.blocks:
		var block_node = get_node('Templates').get_node(block_info.type).duplicate()
		block_node.get_node('ID').queue_free()
		block_node.transform.origin = Vector2(210 + 210 * index,0)
		block_node.show()
		control_screen.get_node('Blocks').add_child(block_node)
		index += 1
	
	for block_info in GameMap.parallels:
		var block_node = get_node('Templates').get_node(block_info.type).duplicate()
		block_node.get_node('ID').queue_free()
		if not block_info.index in audio_cache.keys():
			audio_cache[block_info.index] = []
		audio_cache[block_info.index].append(block_info.audio.stream)
		block_node.transform.origin = Vector2(210 * block_info.index,audio_cache[block_info.index].size() * -200)
		block_node.show()
		control_screen.get_node('Blocks').add_child(block_node)
	
	control_screen.get_node('Blocks/End').transform.origin.x = 210 + 210 * GameMap.blocks.size()

var submissions_count = 0
var submission_start = 0

var name_cache = []

func _process(delta) -> void:
	if paused:
		return
	
	control_screen.get_node('Blocks').transform.origin.x = lerp(
		control_screen.get_node('Blocks').transform.origin.x,
		(current_block_index + 1) * -210,
		min(1,10 * delta)
	)
	
	for client in clients:
		get_data(client)
	
	var index = 0
	
	while index < clients.size():
		var client = clients[index]
		for packet in client.packets:
			match packet.info_type:
				'regis':
					var client_name = packet.name
					var no = false
					
					if client_name == "Template" or client_name == "Reserved" or client.name in name_cache:
						send_data(client,{'info_type':"q"})
						clients.remove(index)
						continue
					name_cache.append(client_name)
					
					client.name = client_name
					
					var name_text = player_list.get_node('VBox/Template').duplicate()
					
					name_text.text = client.name
					name_text.name = client.name
					name_text.show()
					player_list.get_node('VBox').add_child(name_text)
				'answer':
					if current_block_info.question.limit.submission != 0 and submissions_count >= current_block_info.question.limit.submission:
						continue
					if state != STATE.SUBMITTING:
						continue
					if typeof(client.answer) == TYPE_NIL:
						submissions_count += 1
					else:
						if client.resubmissions > current_block_info.question.limit.resubmission:
							continue
					client.answer = packet.answer
					client.answer_time = round((Time.get_ticks_usec() - submission_start) / 10000)/100.0
					client.resubmissions += 1
					update_answer(client)
				'q':
					name_cache.erase(client.name)
					player_list.get_node('VBox').get_node(client.name).queue_free()
					clients.remove(index)
					index -= 1
				'check':
					client.check = true
		client.packets.clear()
		index += 1
	
	match state:
		STATE.PROCEEDABLE:
			pass
		STATE.TRANSITION:
			transition()
		STATE.VALIDATING:
			pass
		STATE.SUBMITTING:
			if (submissions_count == clients.size() and current_block_info.question.auto_validation) or (current_block_info.question.limit.submission != 0 and submissions_count >= current_block_info.question.limit.submission) or (current_block_info.question.limit.time != 0 and Time.get_ticks_usec() - submission_start >= current_block_info.question.limit.time * 1000000):
				close_submission()
		STATE.INTRO:
			var all_checked = true
			
			for client in clients:
				if not client.check:
					all_checked = false
					break
			
			if all_checked:
				state = STATE.PROCEEDABLE
		STATE.WAITING:
			receive_client()
		STATE.GAME_OVER:
			paused = true
			
			var info = {
				'info_type' : 'game_over',
				'leaderboard' : [],
			}
			
			clients.sort_custom(sort,'custom_sort')
			
			for client in clients:
				info.leaderboard.append(
					{'name':client.name,'score':client.score}
				)
			
			for client in clients:
				send_data(client,info)
			
			game_over_screen.show()
			
			tween.interpolate_property(
				foreground,'color:a',
				foreground.color.a,1,
				1,Tween.TRANS_EXPO,Tween.EASE_IN
			)
			tween.start()
			
			yield(get_tree().create_timer(1),'timeout')
			
			control_screen.queue_free()
			player_list.queue_free()
			
			tween.interpolate_property(
				foreground,'color:a',
				foreground.color.a,0,
				1,Tween.TRANS_EXPO,Tween.EASE_OUT
			)
			tween.start()
			
			yield(get_tree().create_timer(1),'timeout')
			
			index = 0
			
			for player_info in info.leaderboard:
				var player_node: Label = game_over_screen.get_node('PlayerList/VBox/Template').duplicate()
				player_node.text = player_info.name
				player_node.get_node('Points').text = String(player_info.score)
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
			
			state = STATE.NONE

func _notification(what) -> void:
	if what == NOTIFICATION_WM_QUIT_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST or (what == NOTIFICATION_WM_FOCUS_OUT and OS.get_name() == 'Android'):
		for client in clients:
			send_data(client,{'info_type':"q"})
		get_tree().quit()
func _exit_tree() -> void:
	get_tree().auto_accept_quit = true
