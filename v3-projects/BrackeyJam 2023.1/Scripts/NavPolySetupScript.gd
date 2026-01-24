extends NavigationPolygonInstance

onready var _TileMap = get_parent().get_parent()

var ExistingVertex = []

var CollisionID = 1

func _ready():
	var Polygon = get_navigation_polygon()
	var CollisionTiles = _TileMap.get_used_cells_by_id(CollisionID)
	
	for tile in CollisionTiles:
		var NewPolygon = PoolVector2Array()
		var PolygonOffset = _TileMap.map_to_world(tile) - Vector2(_TileMap.get_cell_size()[0]/2,0)
		var TileRegion = _TileMap.get_cell_autotile_coord(tile[0],tile[1])
		var TileTransform = _TileMap.get_tileset().tile_get_shape_transform(CollisionID,TileRegion[0])
		var PolygonBP = _TileMap.get_tileset().tile_get_shape(CollisionID,TileRegion[0]).get_points()
		
		for vertex in PolygonBP:
			vertex += PolygonOffset
			
			if ExistingVertex.has(TileTransform.xform(vertex)):
				continue
			
			ExistingVertex.append(TileTransform.xform(vertex))
			NewPolygon.append(TileTransform.xform(vertex))
		
		Polygon.add_outline(NewPolygon)
		
		Polygon.make_polygons_from_outlines()
	
	for vertex in Polygon.get_vertices():
		var ImageClone = $Sprite.duplicate()
		ImageClone.show()
		ImageClone.transform.origin = vertex
		add_child(ImageClone)
		
	navpoly = Polygon
	
	enabled = false
	enabled = true

	var NewPolygon = get_navigation_polygon()
