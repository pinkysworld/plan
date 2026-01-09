extends Control

@onready var status_label: Label = $Panel/StatusLabel

func _ready() -> void:
	GameState.stats_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	status_label.text = "Energy: %.0f | Stress: %.0f | Savings: €%.0f" % [GameState.personal_energy, GameState.personal_stress, GameState.personal_savings]

func _on_rest_pressed() -> void:
	GameState.personal_energy = clamp(GameState.personal_energy + 15.0, 0.0, 100.0)
	GameState.personal_stress = clamp(GameState.personal_stress - 10.0, 0.0, 100.0)
	GameState.apply_action_tick(1)

func _on_buy_course_pressed() -> void:
	if GameState.personal_savings < 500.0:
		return
	GameState.personal_savings -= 500.0
	GameState.personal_reputation = clamp(GameState.personal_reputation + 3.0, 0.0, 100.0)
	GameState.apply_action_tick(2)
	_refresh()

func _on_back_pressed() -> void:
	GameState.set_room("OfficeBuilding")
