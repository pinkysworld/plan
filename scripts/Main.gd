extends Node

@onready var room_container: Node = $RoomContainer

func _ready() -> void:
	GameState.room_changed.connect(_on_room_changed)
	_load_room("OfficeBuilding")
	TimeSystem.day_finished.connect(_on_day_finished)

func _on_room_changed(room_name: String) -> void:
	_load_room(room_name)

func _load_room(room_name: String) -> void:
	for child in room_container.get_children():
		child.queue_free()
	var scene_path := "res://scenes/%s.tscn" % room_name
	if ResourceLoader.exists(scene_path):
		var scene := load(scene_path)
		var instance := scene.instantiate()
		room_container.add_child(instance)

func _on_day_finished() -> void:
	var summary := {
		"kpi_delta": 1.0
	}
	GameState.on_day_end(summary)
	SaveSystem.autosave()
	TimeSystem.reset_day()
	EmailSystem.load_sample_emails()
