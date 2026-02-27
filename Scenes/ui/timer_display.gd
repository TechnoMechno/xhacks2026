extends Label

# Timer display HUD element — reads from GameState.elapsed_time

func _ready() -> void:
	text = "00:00"
	GameState.timer_updated.connect(_on_timer_updated)

func _on_timer_updated(time: float) -> void:
	var total_seconds = int(time)
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60
	text = "%02d:%02d" % [minutes, seconds]
