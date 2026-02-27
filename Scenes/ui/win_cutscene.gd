extends CanvasLayer

# Win cutscene that plays the victory video using built-in VideoStreamPlayer

@onready var video_player: VideoStreamPlayer = $BorderPanel/VideoStreamPlayer

signal cutscene_finished

var _finished: bool = false
var _results_shown: bool = false

# Results UI nodes (built in code)
var results_panel: PanelContainer
var time_label: Label
var name_input: LineEdit
var save_button: Button
var leaderboard_button: Button
var menu_button: Button

func _ready() -> void:
	# Load video using VideoStreamPlayer (.ogv format required for Godot)
	var video_stream = load("res://videos/win.ogv")
	if video_stream:
		video_player.stream = video_stream
		video_player.play()
		print("[WinCutscene] Video started playing")
		# Connect the finished signal
		video_player.finished.connect(_on_video_finished)
	else:
		push_error("[WinCutscene] Failed to load video file: res://videos/win.ogv")
		# Fallback - go to end screen after a delay
		await get_tree().create_timer(2.0).timeout
		_on_video_finished()

func _input(event: InputEvent) -> void:
	# Allow skipping with space or click (only before results panel)
	if _finished:
		return
	if _results_shown:
		return
	if (event is InputEventKey and event.pressed and event.keycode == KEY_SPACE) or \
	   (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		_on_video_finished()

func _on_video_finished() -> void:
	if _finished:
		return
	_finished = true
	print("[WinCutscene] Video finished")
	
	# Disconnect signal to prevent double-triggering
	if video_player and video_player.finished.is_connected(_on_video_finished):
		video_player.finished.disconnect(_on_video_finished)
	
	# Hide video player instead of stopping (safer on Mac)
	if video_player:
		video_player.visible = false
	
	cutscene_finished.emit()
	
	# Show results screen instead of going to menu
	_show_results_panel()

func _show_results_panel() -> void:
	_results_shown = true

	# Dark background
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.85)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Panel
	results_panel = PanelContainer.new()
	results_panel.anchor_left = 0.5
	results_panel.anchor_top = 0.5
	results_panel.anchor_right = 0.5
	results_panel.anchor_bottom = 0.5
	results_panel.offset_left = -280
	results_panel.offset_top = -240
	results_panel.offset_right = 280
	results_panel.offset_bottom = 240
	results_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	results_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.1, 0.18, 0.97)
	style.border_color = Color(0.8, 0.6, 0.2, 1)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(20)
	results_panel.add_theme_stylebox_override("panel", style)
	add_child(results_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	results_panel.add_child(vbox)

	# Title
	var title := Label.new()
	title.text = "🎉 You Win!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	vbox.add_child(title)

	# Time display
	time_label = Label.new()
	time_label.text = "Your Time: " + GameState.get_detailed_time()
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_font_size_override("font_size", 24)
	time_label.add_theme_color_override("font_color", Color(1, 1, 1))
	vbox.add_child(time_label)

	# Spacer
	var spacer1 := Control.new()
	spacer1.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer1)

	# Name input label
	var name_prompt := Label.new()
	name_prompt.text = "Enter your name for the leaderboard:"
	name_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_prompt.add_theme_font_size_override("font_size", 16)
	name_prompt.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	vbox.add_child(name_prompt)

	# Name input field
	name_input = LineEdit.new()
	name_input.placeholder_text = "Player"
	name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_input.custom_minimum_size = Vector2(250, 40)
	name_input.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_input)

	# Save button
	save_button = Button.new()
	save_button.text = "Save Score"
	save_button.custom_minimum_size = Vector2(200, 45)
	save_button.add_theme_font_size_override("font_size", 18)
	save_button.pressed.connect(_on_save_pressed)
	vbox.add_child(save_button)

	# Spacer
	var spacer2 := Control.new()
	spacer2.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(spacer2)

	# Leaderboard button
	leaderboard_button = Button.new()
	leaderboard_button.text = "🏆 View Leaderboard"
	leaderboard_button.custom_minimum_size = Vector2(200, 45)
	leaderboard_button.add_theme_font_size_override("font_size", 18)
	leaderboard_button.pressed.connect(_on_leaderboard_pressed)
	vbox.add_child(leaderboard_button)

	# Menu button
	menu_button = Button.new()
	menu_button.text = "Back to Menu"
	menu_button.custom_minimum_size = Vector2(200, 45)
	menu_button.add_theme_font_size_override("font_size", 18)
	menu_button.pressed.connect(_on_menu_pressed)
	vbox.add_child(menu_button)

func _on_save_pressed() -> void:
	var player_name := name_input.text.strip_edges()
	if player_name == "":
		player_name = "Player"
	LeaderboardManager.add_entry(player_name, GameState.elapsed_time)
	save_button.text = "Saved! ✓"
	save_button.disabled = true
	name_input.editable = false
	print("[WinCutscene] Score saved: %s - %s" % [player_name, GameState.get_detailed_time()])

func _on_leaderboard_pressed() -> void:
	var lb_scene = load("res://Scenes/ui/leaderboard.tscn")
	if lb_scene:
		var lb_instance = lb_scene.instantiate()
		get_tree().root.add_child(lb_instance)

func _on_menu_pressed() -> void:
	GameState.change_state(GameState.State.MENU)
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/ui/menu.tscn")
