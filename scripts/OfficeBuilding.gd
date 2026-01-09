extends Control

func _on_room_button_pressed(room_name: String) -> void:
	GameState.set_room(room_name)
