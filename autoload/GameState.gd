extends Node
class_name GameState

signal stats_changed
signal day_ended
signal room_changed(new_room: String)

const SAVE_VERSION := 1

var current_day: int = 1
var money_eur: float = 25000.0
var reputation: float = 50.0
var kpi_score: float = 50.0
var personal_energy: float = 80.0
var personal_stress: float = 20.0
var personal_family: float = 50.0
var personal_reputation: float = 40.0
var personal_savings: float = 5000.0
var weekly_salary_eur: float = 900.0
var commission_rate: float = 0.04

var current_room: String = "LobbyRoom"
var debug_enabled: bool = true
var rng_seed: int = 2026
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var active_jobs: Array = []
var completed_jobs: Array = []

func _ready() -> void:
	reset_rng()

func reset_rng() -> void:
	rng.seed = rng_seed

func set_room(room_name: String) -> void:
	current_room = room_name
	emit_signal("room_changed", room_name)

func apply_action_tick(cost_ticks: int) -> void:
	TimeSystem.advance_ticks(cost_ticks)
	personal_energy = clamp(personal_energy - 1.5 * cost_ticks, 0.0, 100.0)
	personal_stress = clamp(personal_stress + 0.8 * cost_ticks, 0.0, 100.0)
	emit_signal("stats_changed")

func add_money(amount: float) -> void:
	money_eur += amount
	emit_signal("stats_changed")

func add_job(job: Dictionary) -> void:
	active_jobs.append(job)
	emit_signal("stats_changed")

func complete_job(job: Dictionary, profit: float) -> void:
	completed_jobs.append(job)
	active_jobs.erase(job)
	money_eur += profit
	var satisfaction_delta := clamp(profit / 1000.0, -5.0, 5.0)
	reputation = clamp(reputation + satisfaction_delta, 0.0, 100.0)
	emit_signal("stats_changed")

func on_day_end(summary: Dictionary) -> void:
	current_day += 1
	var salary_due := (current_day % 7 == 1)
	if salary_due:
		money_eur += weekly_salary_eur
		personal_savings += weekly_salary_eur * 0.3
	kpi_score = clamp(kpi_score + summary.get("kpi_delta", 0.0), 0.0, 100.0)
	personal_energy = clamp(personal_energy + 25.0, 0.0, 100.0)
	personal_stress = clamp(personal_stress - 15.0, 0.0, 100.0)
	emit_signal("day_ended")
	emit_signal("stats_changed")

func to_save_dict() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"current_day": current_day,
		"money_eur": money_eur,
		"reputation": reputation,
		"kpi_score": kpi_score,
		"personal_energy": personal_energy,
		"personal_stress": personal_stress,
		"personal_family": personal_family,
		"personal_reputation": personal_reputation,
		"personal_savings": personal_savings,
		"weekly_salary_eur": weekly_salary_eur,
		"commission_rate": commission_rate,
		"rng_seed": rng_seed,
		"active_jobs": active_jobs,
		"completed_jobs": completed_jobs
	}

func load_from_save(save_data: Dictionary) -> void:
	current_day = save_data.get("current_day", 1)
	money_eur = save_data.get("money_eur", 25000.0)
	reputation = save_data.get("reputation", 50.0)
	kpi_score = save_data.get("kpi_score", 50.0)
	personal_energy = save_data.get("personal_energy", 80.0)
	personal_stress = save_data.get("personal_stress", 20.0)
	personal_family = save_data.get("personal_family", 50.0)
	personal_reputation = save_data.get("personal_reputation", 40.0)
	personal_savings = save_data.get("personal_savings", 5000.0)
	weekly_salary_eur = save_data.get("weekly_salary_eur", 900.0)
	commission_rate = save_data.get("commission_rate", 0.04)
	rng_seed = save_data.get("rng_seed", 2026)
	active_jobs = save_data.get("active_jobs", [])
	completed_jobs = save_data.get("completed_jobs", [])
	reset_rng()
	emit_signal("stats_changed")
