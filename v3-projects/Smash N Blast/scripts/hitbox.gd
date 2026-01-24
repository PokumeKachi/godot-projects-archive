extends Area2D

export var overlappingAreas = []

func _ready():
	#connect("area_entered",self,"_on_hitbox_area_entered")
	#connect("area_exited",self,"_on_hitbox_area_exited")
	pass

func _physics_process(delta):
	overlappingAreas = get_overlapping_areas()

func _on_hitbox_area_entered(area):
	if area.get_parent() != get_parent():
		overlappingAreas.append(area)

func _on_hitbox_area_exited(area):
	if area.get_parent() != get_parent():
		overlappingAreas.erase(area)
