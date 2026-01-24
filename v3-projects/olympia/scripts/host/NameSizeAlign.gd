extends Label

func _ready():
	call_deferred('align_size')

func align_size() -> void:
	$Time.rect_size.y = rect_size.y
