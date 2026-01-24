extends Area2D

onready var tween = $Tween

onready var sprite = $Sprite

func _ready():
	pass
	
func _process(_delta):
	pass
	
func _physics_process(_delta):
	pass

func givePowerup(player):
	pass

func _on_powerup_area_entered(area:Area2D):
	if area.name == "hurtbox" and area.get_parent().name == "Player":
		var player = area.get_parent()
		
		givePowerup(player)
		
		$CollisionShape2D.queue_free()
		
		var newTransform = sprite.transform
		newTransform.origin += Vector2(0,-50)
		
		tween.interpolate_property(
			sprite,
			"transform",
			sprite.transform,
			newTransform,
			1,
			Tween.TRANS_SINE,
			Tween.EASE_OUT
		)
		
		tween.start()
		
		tween.interpolate_property(
			sprite,
			"modulate",
			sprite.modulate,
			Color(1,1,1,0),
			1,
			Tween.TRANS_SINE,
			Tween.EASE_OUT
		)
		
		tween.start()
		
		yield(get_tree().create_timer(1),"timeout")
		
		queue_free()
