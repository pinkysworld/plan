extends Node
class_name Economy

var defaults: Dictionary = {}

func _ready() -> void:
	load_defaults()

func load_defaults() -> void:
	var file := FileAccess.open("res://data/economy/defaults_2026.json", FileAccess.READ)
	if file:
		defaults = JSON.parse_string(file.get_as_text())
	else:
		defaults = {}

func get_value(key: String, fallback: float = 0.0) -> float:
	return float(defaults.get(key, fallback))

func calculate_job_profit(distance_km: float, energy_cost: float, toll_cost: float, driver_hours: float, maintenance_cost: float, penalties: float, overhead_share: float) -> float:
	var revenue := distance_km * get_value("avg_spot_rate_eur_per_km", 2.49)
	var wages := driver_hours * get_value("driver_hourly_cost_eur", 24.0)
	return revenue - (energy_cost + toll_cost + wages + maintenance_cost + penalties + overhead_share)
