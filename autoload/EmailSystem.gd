extends Node
class_name EmailSystem

signal inbox_updated
signal outbox_updated

var inbox: Array = []
var outbox: Array = []
var nostalgia_mode: bool = false

func _ready() -> void:
	load_sample_emails()

func load_sample_emails() -> void:
	inbox.clear()
	var file := FileAccess.open("res://data/requests/sample_requests.json", FileAccess.READ)
	if file:
		var data := JSON.parse_string(file.get_as_text())
		if typeof(data) == TYPE_ARRAY:
			for entry in data:
				inbox.append(entry)
	if inbox.is_empty():
		inbox.append({"subject": "Welcome", "body": "No jobs loaded.", "request": {}})
	emit_signal("inbox_updated")

func send_outbox(message: Dictionary) -> void:
	outbox.append(message)
	emit_signal("outbox_updated")

func mark_handled(email_entry: Dictionary) -> void:
	inbox.erase(email_entry)
	emit_signal("inbox_updated")
