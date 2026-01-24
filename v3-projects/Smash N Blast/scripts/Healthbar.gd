extends Control

onready var cam = get_parent()
onready var chr = cam.get_parent()

onready var healthbar = $HealthBar
onready var healthbarred = $HealthBarRed
onready var tween = $Tween

onready var maxSize = rect_size.x
onready var ySize = rect_size.y

onready var maxHealth = chr.health
onready var lastHealth = 0

export var tweenDuration = .5

func updateGUI():
	lastHealth = chr.health
	healthbar.rect_size = Vector2(chr.health/chr.maxHealth * maxSize,ySize)
		
	tween.interpolate_property(
		healthbarred,
		"rect_size",
		healthbarred.rect_size,
		Vector2(chr.health/chr.maxHealth * maxSize,ySize),
		tweenDuration
	)
	
	tween.start()

func _ready():
	#updateGUI()
	pass

func _process(delta):
	if chr.health != lastHealth:
		updateGUI()
