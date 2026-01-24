extends Resource
class_name block

class hehe:
	var type: String

static func new():
	return {
		'index' : 0,
		'type' : 'intro',
		'intro' : {
			'title' : '',
			'subtitle' : '',
		},
		
		'audio' : {
			'audio_file_name' : 'NONE',
			'stream' : AudioStreamSample.new(),
		},
		
		'question' : {
			'type' : 0,
			# 0 - normal
			# 1 - matching
			# 2 - blank filling
			'limit' : {
				'submission' : 0,
				'resubmission' : 0,
				'time' : 0,
			},
			'auto_validation' : false,
			'score' : 5,
			'penalty' : 5,
		},
		
		'normal_question' : {
			'content_type' : 'text',
			'text_content' : '',
			'image_content' : null,
			'multiple_choice' : false,
			'answers' : [
				#'content' : '',
				#'correct' : false
			],
		},
		'matching_question' : {
			'columns' : [
				[
					#{
					#	'content_type' : 'text',
					#	'text_content' : '',
					#	'image_content' : null,
					#	'matches' : [],
					#}
				],[
					
				]
			],
			'multiple_match' : [false,false],
		},
		'blank_question' : {
			
		},
	}
