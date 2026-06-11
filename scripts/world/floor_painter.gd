@tool
class_name FloorPainter
extends Node

@export var tilemap_path: NodePath
@export var floor_row_y: int = 0
@export var rows: int = 3
@export var start_x: int = 0
@export var end_x: int = 175
@export var source_id: int = 0
@export var atlas_x: int = 1
@export var atlas_y: int = 0

var _painted: bool = false


func _ready() -> void:
	if _painted:
		return
	_paint_floor()
	_painted = true


func _paint_floor() -> void:
	if tilemap_path.is_empty():
		return

	var tilemap: TileMapLayer = get_node_or_null(tilemap_path) as TileMapLayer
	if tilemap == null:
		return

	tilemap.clear()

	for y: int in range(rows):
		var atlas_coords: Vector2i = Vector2i(atlas_x, atlas_y + y)
		for x: int in range(start_x, end_x + 1):
			tilemap.set_cell(Vector2i(x, floor_row_y + y), source_id, atlas_coords)
