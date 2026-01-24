extends Button

const API_KEY = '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'
const API_LINK = 'https://api.openai.com/v1/chat/completions'
const headers = PoolStringArray(['Authorization: Bearer ' + API_KEY,'Content-Type: application/json'])

var body = {
	'model' : 'gpt-3.5-turbo-1106',
	'messages' : [],
	'temperature' : 0
}

var http_request: HTTPRequest = HTTPRequest.new()
var tween = Tween.new()
onready var response = get_parent().get_node('Response')
onready var container = get_parent().get_parent()
onready var question_screen = container.get_parent()
onready var control_screen = question_screen.get_parent().get_parent()
onready var root = control_screen.get_parent()

export var toggled = false
var first_time = true

func on_click() -> void:
	tween.remove(container,'rect_size:y')
	tween.remove(container,'rect_position:y')
	
	tween.interpolate_property(
		container,'rect_position:y',
		container.rect_position.y,950 if toggled else 0,
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.interpolate_property(
		container,'rect_size:y',
		container.rect_size.y,100 if toggled else 1080,
		.5,Tween.TRANS_EXPO,Tween.EASE_OUT
	)
	tween.start()
	
	toggled = not toggled
	
	if first_time:
		first_time = false
		
		if ProjectSettings.get('lang') == 'eng':
			append_message('system',"""
				I am hosting a live quiz game, but I am unsure about my answers. Your job is to provide me with
				accurate answers for my question.
			""")
		else:
			append_message('system',"""
				Tôi đang tổ chức một cuộc thi đố vui trực tiếp, nhưng tôi lại không chắc chắn lắm về các đáp án của tôi.
				Nhiệm vụ của bạn là cung cấp cho tôi các đáp án chính xác cho các câu hỏi của tôi.
			""")
		
		var question = ''
		
		match root.current_block_info.question.type:
			0:
				if root.current_block_info.normal_question.content_type != 'text':
					return
				if root.current_block_info.normal_question.multiple_choice:
					if ProjectSettings.get('lang') == 'eng':
						question = """
							I'm providing my contestants with a multiple choice question, and their job is to pick out
							which one is the correct answer. The question is:
						"""
					else:
						question = """
							Tôi đang đưa cho các thí sinh một câu hỏi trắc nghiệm, và họ sẽ phải chọn ra câu trả lời
							đúng. Nội dung câu hỏi là:
						"""
					
					question += root.current_block_info.normal_question.text_content
					
					if ProjectSettings.get('lang') == 'eng':
						question += """
							. I have also provided the contestants with a few answer choices:
						"""
					else:
						question += """
							. Tôi cũng đã cung cấp những thí sinh với một vài câu trả lời trắc nghiệm:
						"""
					
					for i in range(root.current_block_info.normal_question.answers.size()):
						question += String(i + 1) + ". "
						question += root.current_block_info.normal_question.answers[i].content
						question += '\n'
					
					if ProjectSettings.get('lang') == 'eng':
						question += """
							Now tell me which answers are correct and which ones are wrong
						"""
					else:
						question += """
							Giờ thì hãy cho tôi biết câu trả lời nào đúng và câu nào sai
						"""
				else:
					if ProjectSettings.get('lang') == 'eng':
						question = """
							I'm providing my contestants with a question, and their job is to answer it.
							The question content is:
						"""
					else:
						question = """
							Tôi đang đưa cho các thí sinh một câu hỏi tự luận, và họ sẽ phải đưa ra câu trả lời đúng.
							Nội dung câu hỏi là:
						"""
					
					question += root.current_block_info.normal_question.text_content
					
					if ProjectSettings.get('lang') == 'eng':
						question += """
							. The contestants have given the following answers:
						"""
					else:
						question += """
							. Các thí sinh đã đưa ra các câu trả lời như sau:
						"""
					
					#for i in range(root.current_block_info.normal_question.answers.size()):
					#	question += 
					#	question += root.current_block_info.normal_question.answers[i].content
					#	question += '\n'
					for client in root.clients:
						if client.answer:
							question += client.name
							
							if ProjectSettings.get('lang') == 'eng':
								question += ' answered '
							else:
								question += ' trả lời rằng '
							
							question += client.answer + '\n'
					
					if ProjectSettings.get('lang') == 'eng':
						question += """
							Now tell me which answers are correct and which ones are wrong
						"""
					else:
						question += """
							Giờ thì hãy cho tôi biết câu trả lời nào đúng và câu nào sai
						"""
			1:
				pass
		append_message('user',question)
		
		while http_request.request(API_LINK,headers,true,HTTPClient.METHOD_POST,to_json(body)) != OK:
			pass

func append_message(role: String,content: String) -> void:
	body.messages.append({'role' : role,'content' : content})

func update_response(result,response_code,headers,body):
	var response_info = parse_json(body.get_string_from_utf8())
	response.text = response_info.choices[0].message.content

func _ready():
	add_child(tween)
	add_child(http_request)
	connect('pressed',self,'on_click')
	http_request.connect('request_completed',self,'update_response')
