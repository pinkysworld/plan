extends Control

@onready var inbox_list: ItemList = $Panel/Content/InboxList
@onready var detail_text: RichTextLabel = $Panel/Content/DetailPanel/DetailVBox/DetailText
@onready var warning_label: Label = $Panel/Content/MapPanel/MapVBox/WarningLabel
@onready var city_search: LineEdit = $Panel/Content/MapPanel/MapVBox/CitySearch
@onready var city_list: ItemList = $Panel/Content/MapPanel/MapVBox/CityList
@onready var map_view: Node = $Panel/Content/MapPanel/MapVBox/MapView

var selected_email: Dictionary = {}
var cities: Array = []

func _ready() -> void:
	EmailSystem.inbox_updated.connect(_refresh_inbox)
	RoutingClient.route_ready.connect(_on_route_ready)
	city_search.text_changed.connect(_on_city_search_changed)
	city_list.item_selected.connect(_on_city_selected)
	_load_cities()
	_refresh_inbox()

func _refresh_inbox() -> void:
	inbox_list.clear()
	for email in EmailSystem.inbox:
		inbox_list.add_item(email.get("subject", "Request"))
	if EmailSystem.inbox.size() > 0:
		_select_email(0)

func _on_inbox_list_item_selected(index: int) -> void:
	_select_email(index)

func _select_email(index: int) -> void:
	if index < 0 or index >= EmailSystem.inbox.size():
		return
	selected_email = EmailSystem.inbox[index]
	var request := selected_email.get("request", {})
	detail_text.text = _format_request(request)
	if request.has("pickup") and request.has("delivery"):
		var start := request["pickup"]
		var end := request["delivery"]
		_set_map_center(start["lon"], start["lat"])
		RoutingClient.request_route(start["lon"], start["lat"], end["lon"], end["lat"])

func _format_request(request: Dictionary) -> String:
	if request.is_empty():
		return "No request data."
	var lines := []
	lines.append("[b]Cargo:[/b] %s" % request["cargo"]["type"])
	lines.append("[b]Weight:[/b] %s kg" % request["cargo"]["weight_kg"])
	lines.append("[b]Pickup:[/b] %s" % request["pickup"]["city_name"])
	lines.append("[b]Delivery:[/b] %s" % request["delivery"]["city_name"])
	lines.append("[b]Offer:[/b] €%s" % request["price_offer_eur"])
	return "\n".join(lines)

func _on_accept_pressed() -> void:
	if selected_email.is_empty():
		return
	GameState.add_job(selected_email.get("request", {}))
	EmailSystem.mark_handled(selected_email)
	GameState.apply_action_tick(1)

func _on_reject_pressed() -> void:
	if selected_email.is_empty():
		return
	EmailSystem.mark_handled(selected_email)
	GameState.apply_action_tick(1)

func _on_counteroffer_pressed() -> void:
	if selected_email.is_empty():
		return
	EmailSystem.send_outbox({"subject": "Counteroffer", "body": "Counteroffer sent."})
	GameState.apply_action_tick(2)

func _on_plan_route_pressed() -> void:
	GameState.apply_action_tick(2)

func _on_dispatch_pressed() -> void:
	if selected_email.is_empty():
		return
	EmailSystem.send_outbox({"subject": "Dispatch", "body": "Order dispatched to driver."})
	GameState.apply_action_tick(1)

func _on_route_ready(route_data: Dictionary) -> void:
	if route_data.get("fallback", false):
		warning_label.text = "Routing offline: using straight-line fallback."
	else:
		warning_label.text = ""
	if map_view.has_method("set_route"):
		map_view.call("set_route", route_data)

func _on_back_pressed() -> void:
	GameState.set_room("OfficeBuilding")

func _load_cities() -> void:
	var file := FileAccess.open("res://data/cities_de_eu.json", FileAccess.READ)
	if file:
		var data := JSON.parse_string(file.get_as_text())
		if typeof(data) == TYPE_ARRAY:
			cities = data
	_refresh_city_list("")

func _on_city_search_changed(text: String) -> void:
	_refresh_city_list(text)

func _refresh_city_list(filter_text: String) -> void:
	city_list.clear()
	var term := filter_text.strip_edges().to_lower()
	for city in cities:
		var name := String(city.get("name", ""))
		if term == "" or name.to_lower().find(term) >= 0:
			city_list.add_item(name)

func _on_city_selected(index: int) -> void:
	var search_text := city_search.text.strip_edges().to_lower()
	var matches: Array = []
	for city in cities:
		var name := String(city.get("name", ""))
		if search_text == "" or name.to_lower().find(search_text) >= 0:
			matches.append(city)
	if index >= 0 and index < matches.size():
		var city := matches[index]
		_set_map_center(city.get("lon", 10.0), city.get("lat", 51.0))

func _set_map_center(lon: float, lat: float) -> void:
	if map_view.has_method("set_center"):
		map_view.call("set_center", lon, lat)
