extends Node
class_name TollCalculator

var toll_tables: Dictionary = {}

func _ready() -> void:
	_load_toll_tables()

func _load_toll_tables() -> void:
	_load_toll_table("de", "res://data/tolls/de/toll_rates.json")
	_load_toll_table("at", "res://data/tolls/at/toll_rules.json")
	_load_toll_table("nl", "res://data/tolls/nl/toll_rules.json")
	_load_toll_table("pl", "res://data/tolls/pl/toll_rules.json")

func _load_toll_table(country_code: String, path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file:
		toll_tables[country_code] = JSON.parse_string(file.get_as_text())

func calculate_toll(country_code: String, distance_km: float, vehicle: Dictionary) -> float:
	if not toll_tables.has(country_code):
		return 0.0
	var table: Dictionary = toll_tables[country_code]
	if country_code == "de":
		return _calculate_de(table, distance_km, vehicle)
	return _calculate_placeholder(table, distance_km, vehicle)

func _calculate_de(table: Dictionary, distance_km: float, vehicle: Dictionary) -> float:
	var tzgm := float(vehicle.get("tzgm_t", 18.0))
	if tzgm <= 3.5:
		return 0.0
	var emission_free := bool(vehicle.get("emission_free", false))
	var co2_class := int(vehicle.get("co2_class", 3))
	var exempt_until := table.get("emission_free_exempt_until_date", "2031-06-30")
	var exempt_under_4_25 := bool(table.get("emission_free_exempt_under_4_25t", true))
	if emission_free and (tzgm <= 4.25 and exempt_under_4_25):
		return 0.0
	if emission_free:
		return 0.0
	var rates := table.get("rates_eur_per_km", {})
	var rate := float(rates.get(str(co2_class), rates.get("default", 0.19)))
	return distance_km * rate

func _calculate_placeholder(table: Dictionary, distance_km: float, _vehicle: Dictionary) -> float:
	var rate := float(table.get("placeholder_rate_eur_per_km", 0.12))
	return distance_km * rate

func import_new_table(country_code: String, new_table: Dictionary) -> void:
	toll_tables[country_code] = new_table
