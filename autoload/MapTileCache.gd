extends Node
class_name MapTileCache

signal tile_ready(tile_key: String, texture: Texture2D)

var tile_url_template: String = "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
var memory_cache: Dictionary = {}
var memory_access: Array = []
var max_memory_tiles: int = 64
var disk_cache_path: String = "user://tile_cache"
var max_disk_mb: float = 128.0
var rate_limit_delay: float = 0.4
var base_rate_limit_delay: float = 0.4

var _last_request_time: float = 0.0

func _ready() -> void:
	var config := SaveSystem.load_config()
	tile_url_template = config.get("tile_url_template", tile_url_template)
	DirAccess.make_dir_recursive_absolute(disk_cache_path)

func get_tile(z: int, x: int, y: int) -> void:
	var key := "%d_%d_%d" % [z, x, y]
	if memory_cache.has(key):
		_emit_tile(key, memory_cache[key])
		_update_memory_access(key)
		return
	var file_path := "%s/%s.png" % [disk_cache_path, key]
	if FileAccess.file_exists(file_path):
		var image := Image.new()
		var err := image.load(file_path)
		if err == OK:
			var texture := ImageTexture.create_from_image(image)
			_cache_memory(key, texture)
			_emit_tile(key, texture)
			return
	_request_tile(key, z, x, y)

func _request_tile(key: String, z: int, x: int, y: int) -> void:
	var now := Time.get_unix_time_from_system()
	if now - _last_request_time < rate_limit_delay:
		await get_tree().create_timer(rate_limit_delay).timeout
	_last_request_time = Time.get_unix_time_from_system()
	var url := tile_url_template.replace("{z}", str(z)).replace("{x}", str(x)).replace("{y}", str(y))
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_tile_request.bind(key, z, x, y, http))
	var headers := ["User-Agent: DispatchPlanner2026/1.0"]
	var err := http.request(url, headers)
	if err != OK:
		http.queue_free()

func _on_tile_request(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, key: String, z: int, x: int, y: int, http: HTTPRequest) -> void:
	if response_code != 200:
		rate_limit_delay = min(rate_limit_delay * 2.0, 4.0)
		http.queue_free()
		return
	rate_limit_delay = base_rate_limit_delay
	var image := Image.new()
	var err := image.load_png_from_buffer(body)
	if err != OK:
		http.queue_free()
		return
	var texture := ImageTexture.create_from_image(image)
	_cache_memory(key, texture)
	_save_disk(key, body)
	_emit_tile(key, texture)
	http.queue_free()

func _cache_memory(key: String, texture: Texture2D) -> void:
	memory_cache[key] = texture
	_update_memory_access(key)
	if memory_access.size() > max_memory_tiles:
		var oldest := memory_access.pop_front()
		memory_cache.erase(oldest)

func _update_memory_access(key: String) -> void:
	memory_access.erase(key)
	memory_access.append(key)

func _save_disk(key: String, body: PackedByteArray) -> void:
	var file_path := "%s/%s.png" % [disk_cache_path, key]
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_buffer(body)
	_prune_disk_cache()

func _prune_disk_cache() -> void:
	var dir := DirAccess.open(disk_cache_path)
	if dir == null:
		return
	var total_size: float = 0.0
	var files: Array = []
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir():
			var path := "%s/%s" % [disk_cache_path, name]
			var size := FileAccess.get_file_len(path)
			total_size += size
			files.append({"path": path, "size": size})
		name = dir.get_next()
	dir.list_dir_end()
	if total_size / 1024.0 / 1024.0 <= max_disk_mb:
		return
	files.sort_custom(func(a, b): return a["size"] > b["size"])
	while total_size / 1024.0 / 1024.0 > max_disk_mb and files.size() > 0:
		var entry := files.pop_back()
		total_size -= entry["size"]
		DirAccess.remove_absolute(entry["path"])

func _emit_tile(key: String, texture: Texture2D) -> void:
	emit_signal("tile_ready", key, texture)
