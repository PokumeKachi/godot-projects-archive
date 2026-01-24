extends Camera2D

func _ready() -> void:
	pass

var elapsed_time: float = 0

func _processe(delta: float) -> void:
	global_position = Vector2(960,540) + Vector2(
		sin(elapsed_time * .5) * 2.0,
		sin(elapsed_time * .5)
	)
	rotation_degrees = sin(elapsed_time * .5) * .2
	
	elapsed_time += delta
