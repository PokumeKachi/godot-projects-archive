extends Button

export var is_parallels = false

onready var screen = get_parent().get_parent()
onready var edit_panel = screen.get_parent()
onready var root = edit_panel.get_parent()
onready var blocks = root.get_node('View/Blocks')
onready var parallels = root.get_node('View/Parallels')

var tween = Tween.new()
var toggled = false

func on_click() -> void:
	tween.remove(self,'modulate:r')
	if not toggled:
		tween.interpolate_property(
			self,'modulate:r',
			self.modulate.r,2,
			1,Tween.TRANS_EXPO,Tween.EASE_OUT
		)
		get_tree().create_timer(1).connect('timeout',self,'set',['toggled',true])
	else:
		toggled = false
		tween.interpolate_property(
			self,'modulate:r',
			self.modulate.r,1,
			1,Tween.TRANS_EXPO,Tween.EASE_OUT
		)
		
		if is_parallels:
			root.show_edit_panel(false)
			screen.queue_free()
			parallels.get_child(root.selected_block_index).queue_free()
			root.GameMap.parallels.remove(root.selected_block_index)
		else:
			root.show_edit_panel(false)
			screen.queue_free()
			blocks.get_child(root.selected_block_index + 2).queue_free()
			root.GameMap.blocks.remove(root.selected_block_index)
		ProjectSettings.set('save_enabled',true)
	tween.start()

func _ready() -> void:
	add_child(tween)
	connect('pressed',self,'on_click')
