extends CanvasLayer

onready var chr = get_parent()

func _ready():
	pass

func _process(delta):
	transform.origin = lerp(transform.origin,chr.transform.origin,.2)
