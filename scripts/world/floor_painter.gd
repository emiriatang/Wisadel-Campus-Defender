## FloorPainter - 地板绘制器
## 在场景加载时自动为TileMapLayer铺设一行地板瓦片。
## 使用瓦片图集的 (1, 0) 坐标作为地板纹理。
@tool
class_name FloorPainter
extends Node

## 目标TileMapLayer节点路径
@export var tilemap_path: NodePath

## 地板行的Y坐标（瓦片网格坐标）
@export var floor_row_y: int = 9

## 起始X坐标
@export var start_x: int = 0

## 结束X坐标
@export var end_x: int = 31

## 瓦片源ID（通常为0）
@export var source_id: int = 0

## 图集坐标 X
@export var atlas_x: int = 1

## 图集坐标 Y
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

	var atlas_coords: Vector2i = Vector2i(atlas_x, atlas_y)

	for x: int in range(start_x, end_x + 1):
		tilemap.set_cell(Vector2i(x, floor_row_y), source_id, atlas_coords)
