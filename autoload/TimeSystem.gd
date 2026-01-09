extends Node
class_name TimeSystem

signal tick_advanced(current_tick: int)
signal day_finished

const DAY_START_MINUTES := 6 * 60
const DAY_END_MINUTES := 22 * 60
const TICK_MINUTES := 10
const TICKS_PER_DAY := int((DAY_END_MINUTES - DAY_START_MINUTES) / TICK_MINUTES)

var current_tick: int = 0
var fast_forwarding: bool = false

func _ready() -> void:
	reset_day()

func reset_day() -> void:
	current_tick = 0
	emit_signal("tick_advanced", current_tick)

func get_minutes_from_start() -> int:
	return DAY_START_MINUTES + current_tick * TICK_MINUTES

func format_time() -> String:
	var minutes := get_minutes_from_start()
	var hours := minutes / 60
	var mins := minutes % 60
	return "%02d:%02d" % [hours, mins]

func advance_ticks(ticks: int) -> void:
	for i in range(ticks):
		current_tick += 1
		emit_signal("tick_advanced", current_tick)
		if current_tick >= TICKS_PER_DAY:
			end_day()
			return

func end_day() -> void:
	current_tick = TICKS_PER_DAY
	emit_signal("day_finished")

func fast_forward_to_end() -> void:
	fast_forwarding = true
	advance_ticks(TICKS_PER_DAY - current_tick)
	fast_forwarding = false
