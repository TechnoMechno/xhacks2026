extends Node

# Manages leaderboard data persistence (load/save to user://leaderboard.json)

const SAVE_PATH := "user://leaderboard.json"

var entries: Array = []

func _ready() -> void:
	load_leaderboard()
	clear_leaderboard()  # One-time clear — remove this line after running once

func load_leaderboard() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		entries = []
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("[LeaderboardManager] Could not open leaderboard file")
		entries = []
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var error := json.parse(json_text)
	if error != OK:
		push_warning("[LeaderboardManager] Failed to parse leaderboard JSON")
		entries = []
		return

	var data = json.data
	if data is Array:
		entries = data
	else:
		entries = []

	_sort_entries()
	print("[LeaderboardManager] Loaded %d entries" % entries.size())

func save_leaderboard() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("[LeaderboardManager] Could not save leaderboard file")
		return

	file.store_string(JSON.stringify(entries, "\t"))
	file.close()
	print("[LeaderboardManager] Saved %d entries" % entries.size())

func add_entry(player_name: String, time_seconds: float) -> void:
	var entry := {
		"player_name": player_name if player_name.strip_edges() != "" else "Player",
		"time_seconds": time_seconds,
		"date": Time.get_datetime_string_from_system(true)  # ISO format
	}
	entries.append(entry)
	_sort_entries()
	save_leaderboard()
	print("[LeaderboardManager] Added entry: %s - %.2fs" % [entry.player_name, entry.time_seconds])

func clear_leaderboard() -> void:
	entries = []
	save_leaderboard()
	print("[LeaderboardManager] Leaderboard cleared")

func get_all_sorted() -> Array:
	_sort_entries()
	return entries.duplicate()

func _sort_entries() -> void:
	entries.sort_custom(_compare_by_time)

func _compare_by_time(a: Dictionary, b: Dictionary) -> bool:
	return a.get("time_seconds", 999999.0) < b.get("time_seconds", 999999.0)

static func format_time(time_seconds: float) -> String:
	var total_seconds = int(time_seconds)
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60
	var ms = int(fmod(time_seconds, 1.0) * 100)
	return "%02d:%02d.%02d" % [minutes, seconds, ms]
