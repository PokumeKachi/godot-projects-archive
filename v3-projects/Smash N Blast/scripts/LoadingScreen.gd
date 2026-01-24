extends ColorRect

onready var tween = $Tween

var startTime

var _material = get_material()

func getCurrentCamera2D():
	var viewport = get_viewport()
	if not viewport:
		return null
	var camerasGroupName = "__cameras_%d" % viewport.get_viewport_rid().get_id()
	var cameras = get_tree().get_nodes_in_group(camerasGroupName)
	for camera in cameras:
		if camera is Camera2D and camera.current:
			return camera
	return null

func _ready():
	var CurrentViewport = get_viewport()
	
	var AspectRatio = CurrentViewport.size
	
	_material.set_shader_param("screen_width",AspectRatio.x)
	_material.set_shader_param("screen_height",AspectRatio.y)
	
	rect_position = CurrentViewport.canvas_transform.origin
	
	var _Camera:Camera2D = getCurrentCamera2D()
	
	if _Camera:
		rect_size = Vector2(
			rect_size.x * _Camera.zoom.x,
			rect_size.y * _Camera.zoom.y
		)

func fadeOut():
	_material.set_shader_param("circle_size",0)
	
	tween.interpolate_property(
		_material,
		"shader_param/circle_size",
		0,1,3,
		Tween.TRANS_QUAD,Tween.EASE_IN_OUT
	)
	
	tween.start()

func fadeIn():
	#get_tree().paused = true
	
	_material.set_shader_param("circle_size",1)
	
	tween.interpolate_property(
		_material,
		"shader_param/circle_size",
		1,0,3,
		Tween.TRANS_QUAD,Tween.EASE_IN_OUT
	)
	
	tween.start()
	
	yield(get_tree().create_timer(1),"timeout")
	
	#get_tree().paused = false
