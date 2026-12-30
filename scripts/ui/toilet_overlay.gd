extends "res://scripts/ui/overlay_base.gd"
## Toilet: simple timed action (no mini-game). A short progress bar runs and
## then refills Bladder to 100.

var _bar: ProgressBar
var _note: Label

func _panel_size() -> Vector2:
	return Vector2(430.0, 0.0)

func _build_content() -> void:
	add_title("Toilet")
	_note = add_note("Relieving... hold on.")
	add_spacer(10.0)
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_bar.value = 0.0
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(360.0, 22.0)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.0, 0.0, 0.0, 0.5)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color8(168, 106, 220)
	fill.set_corner_radius_all(6)
	_bar.add_theme_stylebox_override("background", bg)
	_bar.add_theme_stylebox_override("fill", fill)
	content.add_child(_bar)
	var tw := create_tween()
	tw.tween_property(_bar, "value", 100.0, 2.5).from(0.0)
	tw.tween_interval(0.35)
	tw.tween_callback(_finish)

func _finish() -> void:
	WorldState.set_meter("bladder", 100.0)
	_note.text = "All relieved!"
	get_tree().create_timer(0.6).timeout.connect(_close)
