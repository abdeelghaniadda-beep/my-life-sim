extends Control
## Base class for full-screen popups: dim backdrop + centered rounded panel.
## Subclasses override _panel_size() and _build_content() and must NOT
## override _ready(). Call _close() (or the Exit button) to dismiss.

signal closed

const UI := preload("res://scripts/ui/ui_kit.gd")

const COL_PANEL := Color(0.11, 0.13, 0.17, 0.98)
const COL_EDGE := Color(0.34, 0.44, 0.56)
const COL_TEXT := Color(0.93, 0.95, 0.98)
const COL_TEXT_DIM := Color(0.66, 0.72, 0.80)

var panel: PanelContainer
var content: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(center)

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.panel_style(COL_PANEL, 14, 16.0, COL_EDGE))
	panel.custom_minimum_size = _panel_size()
	center.add_child(panel)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)

	_build_content()

func _panel_size() -> Vector2:
	return Vector2(520.0, 0.0)

func _build_content() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()

func add_title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", COL_TEXT)
	content.add_child(l)
	return l

func add_note(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", COL_TEXT_DIM)
	content.add_child(l)
	return l

func add_spacer(px := 6.0) -> void:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0.0, px)
	content.add_child(s)

func add_exit_button(label_text := "Exit") -> Button:
	var b := UI.make_text_button(label_text, Color(0.62, 0.34, 0.30), Vector2(170, 48))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_close)
	content.add_child(b)
	return b

func _close() -> void:
	closed.emit()
	queue_free()
