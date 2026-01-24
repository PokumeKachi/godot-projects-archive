extends Node

func _ready():
	pass

func wait(waitDuration,noTimeScale):	
	var t = Timer.new()
	if noTimeScale:
		t.set_wait_time(waitDuration)
	else:
		t.set_wait_time(waitDuration/Engine.time_scale)
		print(t.wait_time)
	t.set_one_shot(true)
	self.add_child(t)
	t.start()	
	t.connect("timeout",self,"queue_free")
	yield(t,"timeout")
