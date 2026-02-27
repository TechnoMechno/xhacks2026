extends CanvasLayer

# Leaderboard UI — reads from LeaderboardManager, purely reactive

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/MarginContainer/VBoxContainer/TitleLabel
@onready var scroll_container: ScrollContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer
@onready var entries_container: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer/EntriesContainer
@onready var close_button: Button = $Panel/MarginContainer/VBoxContainer/CloseButton

func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	layer = 110  # Above everything
	refresh()

func refresh() -> void:
	# Clear existing entries
	for child in entries_container.get_children():
		child.queue_free()

	var all_entries := LeaderboardManager.get_all_sorted()

	if all_entries.is_empty():
		var empty_label := Label.new()
		empty_label.text = "No records yet. Win a game to get on the board!"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		entries_container.add_child(empty_label)
		return

	# Header row
	var header := _create_row("#", "Name", "Time", "Date", true)
	entries_container.add_child(header)

	# Add separator
	var sep := HSeparator.new()
	entries_container.add_child(sep)

	# Data rows
	for i in range(all_entries.size()):
		var entry: Dictionary = all_entries[i]
		var rank_str := str(i + 1)
		var name_str: String = entry.get("player_name", "???")
		var time_str: String = LeaderboardManager.format_time(entry.get("time_seconds", 0.0))
		var date_str: String = entry.get("date", "")
		# Only show the date portion (first 10 chars of ISO)
		if date_str.length() > 10:
			date_str = date_str.substr(0, 10)

		var row := _create_row(rank_str, name_str, time_str, date_str, false)
		# Alternate row colors
		if i % 2 == 0:
			var bg := ColorRect.new()
			bg.color = Color(1, 1, 1, 0.03)
			bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(bg)
			row.move_child(bg, 0)
		entries_container.add_child(row)

func _create_row(rank: String, player_name: String, time_str: String, date: String, is_header: bool) -> HBoxContainer:
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)

	var font_size := 18 if is_header else 16
	var font_color := Color(1, 0.85, 0.4) if is_header else Color(1, 1, 1)

	# Rank column
	var rank_label := Label.new()
	rank_label.text = rank
	rank_label.custom_minimum_size = Vector2(50, 0)
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_label.add_theme_font_size_override("font_size", font_size)
	rank_label.add_theme_color_override("font_color", font_color)
	hbox.add_child(rank_label)

	# Name column
	var name_label := Label.new()
	name_label.text = player_name
	name_label.custom_minimum_size = Vector2(200, 0)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", font_size)
	name_label.add_theme_color_override("font_color", font_color)
	hbox.add_child(name_label)

	# Time column
	var time_label := Label.new()
	time_label.text = time_str
	time_label.custom_minimum_size = Vector2(120, 0)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_font_size_override("font_size", font_size)
	time_label.add_theme_color_override("font_color", font_color)
	hbox.add_child(time_label)

	# Date column
	var date_label := Label.new()
	date_label.text = date
	date_label.custom_minimum_size = Vector2(120, 0)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	date_label.add_theme_font_size_override("font_size", font_size)
	date_label.add_theme_color_override("font_color", font_color)
	hbox.add_child(date_label)

	return hbox

func _on_close_pressed() -> void:
	queue_free()
