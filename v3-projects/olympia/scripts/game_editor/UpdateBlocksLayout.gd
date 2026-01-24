extends Node2D

onready var root = get_parent()
onready var templates = get_node('Templates')
onready var blocks = get_node('Blocks')
onready var parallels = get_node('Parallels')
onready var end_block = blocks.get_node('End')

func _process(delta: float) -> void:
	var lerp_amount = min(delta * 20,1)
	end_block.transform.origin.x = lerp(
		end_block.transform.origin.x,
		210 + root.GameMap.blocks.size() * 210,
		lerp_amount
	)
	var ID = 1
	var index = 2
	for block_info in root.GameMap.blocks:
		var block_node: Polygon2D
		if index >= blocks.get_child_count():
			block_node = templates.get_node(block_info.type).duplicate()
			block_node.transform.origin = Vector2(210 * index - 210,0)
			block_node.show()
			blocks.add_child(block_node)
		block_node = blocks.get_child(index)
		if block_node.drag:
			continue
		block_node.transform.origin.x = lerp(
			block_node.transform.origin.x,
			210 * index - 210,
			lerp_amount
		)
		block_node.get_node('ID').text = String(ID)
		ID += 1
		index += 1
	ID = 1
	index = 0
	var cache = {}
	for block_info in root.GameMap.parallels:
		var block_node: Polygon2D
		if index >= parallels.get_child_count():
			block_node = templates.get_node(block_info.type).duplicate()
			block_node.transform.origin = Vector2(210 * index - 210,0)
			block_node.show()
			parallels.add_child(block_node)
		block_node = parallels.get_child(index)
		if block_node.drag:
			pass
		if not block_info.index in cache.keys():
			cache[block_info.index] = 0
		block_node.transform.origin.x = lerp(
			block_node.transform.origin.x,
			210 * block_info.index,
			lerp_amount
		)
		block_node.transform.origin.y = lerp(
			block_node.transform.origin.y,
			-200 * cache[block_info.index],
			lerp_amount
		)
		cache[block_info.index] += 1
		block_node.get_node('ID').text = String(ID)
		ID += 1
		index += 1
