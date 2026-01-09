extends Control

@onready var day_label: Label = $Panel/Stats/DayLabel
@onready var time_label: Label = $Panel/Stats/TimeLabel
@onready var money_label: Label = $Panel/Stats/MoneyLabel
@onready var rep_label: Label = $Panel/Stats/ReputationLabel
@onready var energy_label: Label = $Panel/Stats/EnergyLabel
@onready var kpi_label: Label = $Panel/Stats/KPILabel
@onready var debug_panel: PanelContainer = $DebugPanel

func _ready() -> void:
	GameState.stats_changed.connect(_refresh)
	TimeSystem.tick_advanced.connect(_on_tick)
	_debug_toggle(GameState.debug_enabled)
	_refresh()

func _on_tick(_tick: int) -> void:
	_refresh()

func _refresh() -> void:
	day_label.text = "Day %d" % GameState.current_day
	time_label.text = "Time %s" % TimeSystem.format_time()
	money_label.text = "€ %.0f" % GameState.money_eur
	rep_label.text = "Rep %.0f" % GameState.reputation
	energy_label.text = "Energy %.0f" % GameState.personal_energy
	kpi_label.text = "KPI %.0f" % GameState.kpi_score

func _debug_toggle(enabled: bool) -> void:
	debug_panel.visible = enabled

func _on_fast_forward_pressed() -> void:
	TimeSystem.fast_forward_to_end()

func _on_quicksave_pressed() -> void:
	SaveSystem.quicksave()

func _on_spawn_jobs_pressed() -> void:
	EmailSystem.load_sample_emails()

func _on_force_event_pressed() -> void:
	var random_event := "Road closure near Leipzig"
	EmailSystem.send_outbox({"subject": "Event", "body": random_event})

func _on_print_debug_pressed() -> void:
	var distance_km := 120.0
	var vehicle := {"tzgm_t": 18.0, "co2_class": 3, "emission_free": false}
	var toll := TollCalculator.calculate_toll("de", distance_km, vehicle)
	var energy_cost := distance_km * Economy.get_value("diesel_price_eur_per_l", 1.7) * 0.28
	var profit := Economy.calculate_job_profit(distance_km, energy_cost, toll, 4.5, distance_km * 0.12, 0.0, Economy.get_value("overhead_eur_per_day", 180) / 3.0)
	print("Active jobs:", GameState.active_jobs.size())
	print("Debug route km:", distance_km, "Toll:", toll, "Profit:", profit)
