extends Node
class_name RoutingClient

signal route_ready(route_data: Dictionary)
signal route_failed(error_message: String)

var base_url: String = "https://router.project-osrm.org"
var use_fallback: bool = false

func _ready() -> void:
	var config := SaveSystem.load_config()
	base_url = config.get("routing_base_url", base_url)

func request_route(start_lon: float, start_lat: float, end_lon: float, end_lat: float) -> void:
	if use_fallback:
		emit_signal("route_ready", _fallback_route(start_lon, start_lat, end_lon, end_lat))
		return
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_request_completed.bind(http))
	var endpoint := "%s/route/v1/driving/%s,%s;%s,%s" % [base_url, start_lon, start_lat, end_lon, end_lat]
	var url := endpoint + "?overview=full&geometries=geojson&annotations=distance,duration"
	var headers := ["User-Agent: DispatchPlanner2026/1.0"]
	var err := http.request(url, headers)
	if err != OK:
		emit_signal("route_ready", _fallback_route(start_lon, start_lat, end_lon, end_lat))
		http.queue_free()

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	if response_code != 200:
		emit_signal("route_ready", _fallback_route_from_body())
		http.queue_free()
		return
	var json := JSON.parse_string(body.get_string_from_utf8())
	if typeof(json) != TYPE_DICTIONARY or not json.has("routes"):
		emit_signal("route_ready", _fallback_route_from_body())
		http.queue_free()
		return
	var route := json["routes"][0]
	var geometry := route["geometry"]["coordinates"]
	var data := {
		"total_distance_m": route.get("distance", 0.0),
		"total_duration_s": route.get("duration", 0.0),
		"geometry": geometry,
		"fallback": false
	}
	emit_signal("route_ready", data)
	http.queue_free()

func _fallback_route(start_lon: float, start_lat: float, end_lon: float, end_lat: float) -> Dictionary:
	var distance_m := _haversine_distance(start_lat, start_lon, end_lat, end_lon)
	return {
		"total_distance_m": distance_m,
		"total_duration_s": distance_m / 18000.0,
		"geometry": [[start_lon, start_lat], [end_lon, end_lat]],
		"fallback": true
	}

func _fallback_route_from_body() -> Dictionary:
	return {
		"total_distance_m": 0.0,
		"total_duration_s": 0.0,
		"geometry": [],
		"fallback": true
	}

func _haversine_distance(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
	var r := 6371000.0
	var dlat := deg_to_rad(lat2 - lat1)
	var dlon := deg_to_rad(lon2 - lon1)
	var a := sin(dlat / 2.0) * sin(dlat / 2.0) + cos(deg_to_rad(lat1)) * cos(deg_to_rad(lat2)) * sin(dlon / 2.0) * sin(dlon / 2.0)
	var c := 2.0 * atan2(sqrt(a), sqrt(1.0 - a))
	return r * c
