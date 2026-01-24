extends Label

func _ready():
	randomize()
	
	rect_pivot_offset = rect_size/2

func _process(_delta):
	pass

export (float, 1, 1000) var frequency = 3
export (float, 1000) var amplitude = 100

export (float, 1, 1000) var rotationFrequency = 4
export (float, 1000) var rotationAmplitude = 100

var time = 0
var rotationTime = 0 

func _physics_process(_delta):
	time += _delta
	var movement = cos(time * frequency) * amplitude
	rect_position.x += movement * _delta

	rotationTime += _delta * rand_range(.1,1)

	rect_rotation = (sin((time) * rotationFrequency) * rotationAmplitude)/20
