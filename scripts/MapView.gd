extends Control

const TILE_SIZE := 256

var zoom: int = 5
var center_lat: float = 51.0
var center_lon: float = 10.0
var route_points: PackedVector2Array = PackedVector2Array()

@onready var tile_container: Node2D = $TileContainer

func _ready() -> void:
	MapTileCache.tile_ready.connect(_on_tile_ready)
	tile_container.position = size * 0.5
	_update_tiles()

func set_route(route_data: Dictionary) -> void:
	route_points.clear()
	var coords := route_data.get("geometry", [])
	for coord in coords:
		if coord.size() >= 2:
			var point := _lonlat_to_pixel(coord[0], coord[1])
			route_points.append(point)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		center_lon -= event.relative.x * 0.05
		center_lat += event.relative.y * 0.05
		_update_tiles()

func set_center(lon: float, lat: float) -> void:
	center_lon = lon
	center_lat = lat
	_update_tiles()

func _draw() -> void:
	if route_points.size() < 2:
		return
	var offset := _center_offset()
	var transformed := PackedVector2Array()
	for point in route_points:
		transformed.append(point + offset)
	draw_polyline(transformed, Color(0.1, 0.8, 0.2), 3.0)

func _update_tiles() -> void:
	for child in tile_container.get_children():
		child.queue_free()
	tile_container.position = size * 0.5
	var center_tile := _lonlat_to_tile(center_lon, center_lat, zoom)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var x := int(center_tile.x) + dx
			var y := int(center_tile.y) + dy
			var tile_sprite := Sprite2D.new()
			tile_sprite.name = "%d_%d_%d" % [zoom, x, y]
			tile_sprite.position = Vector2(dx * TILE_SIZE, dy * TILE_SIZE)
			tile_container.add_child(tile_sprite)
			MapTileCache.get_tile(zoom, x, y)
	queue_redraw()

func _on_tile_ready(tile_key: String, texture: Texture2D) -> void:
	var sprite := tile_container.get_node_or_null(tile_key)
	if sprite:
		sprite.texture = texture

func _lonlat_to_tile(lon: float, lat: float, zoom_level: int) -> Vector2:
	var lat_rad := deg_to_rad(lat)
	var n := pow(2.0, zoom_level)
	var xtile := (lon + 180.0) / 360.0 * n
	var ytile := (1.0 - log(tan(lat_rad) + 1.0 / cos(lat_rad)) / PI) / 2.0 * n
	return Vector2(xtile, ytile)

func _lonlat_to_pixel(lon: float, lat: float) -> Vector2:
	var tile := _lonlat_to_tile(lon, lat, zoom)
	return tile * TILE_SIZE

func _center_offset() -> Vector2:
	var center_tile := _lonlat_to_tile(center_lon, center_lat, zoom)
	var center_pixel := center_tile * TILE_SIZE
	return -center_pixel
