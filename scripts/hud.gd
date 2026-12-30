extends CanvasLayer
## HUD: 5 compact meters (top-left), calendar/clock + cash/card (top-right),
## touch movement buttons (bottom-left), context Interact button
## (bottom-right), bottom-center action drawer with a Phone overlay, the
## opening intro subtitle and the first-goal hint.

signal move_left_changed(pressed: bool)
signal move_right_changed(pressed: bool)
signal interact_pressed
signal phone_requested
signal intro_dismissed

const UI := preload("res://scripts/ui/ui_kit.gd")
const PixelIconScript := preload("res://scripts/ui/pixel_icon.gd")
const TouchButtonScript := preload("res://scripts/ui/touch_button.gd")

const METER_DEFS := [
	["hunger", Color8(226, 106, 76)],
	["thirst", Color8(74, 156, 232)],
	["energy", Color8(240, 196, 64)],
	["hygiene", Color8(64, 204, 172)],
	["bladder", Color8(168, 106, 220)],
]

var _bars := {}
var _date_label: Label
var _time_label: Label
var _cash_label: Label
var _card_label: Label
var _interact_btn
var _actions_row: HBoxContainer
var _actions_toggle
var _hint_label: Label
var _intro_panel: Control

func _ready() -> void:
	layer = 10
	_build_meters_panel()
	_build_info_panel()
	_build_movement_buttons()
	_build_actions_drawer()
	_build_interact_button()
	_build_goal_hint()
	_build_intro_panel()
	WorldState.meter_changed.connect(_on_meter_changed)
	WorldState.clock_changed.connect(_refresh_clock)
	WorldState.money_changed.connect(_refresh_money)
	WorldState.intro_goal_changed.connect(_refresh_goal_hint)
	_refresh_all()

# --- Top-left: meters ----------------------------------------------------

func _build_meters_panel() -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.08, 0.10, 0.14, 0.82), 10, 10.0))
	panel.position = Vector2(12.0, 10.0)
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)
	for def in METER_DEFS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(row)
		var icon = PixelIconScript.new()
		icon.kind = def[0]
		icon.icon_color = def[1]
		icon.meter_link = def[0]
		icon.custom_minimum_size = Vector2(22, 22)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = 50.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(150, 15)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.0, 0.0, 0.0, 0.55)
		bg.set_corner_radius_all(4)
		var fill := StyleBoxFlat.new()
		fill.bg_color = def[1]
		fill.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)
		_bars[def[0]] = bar

# --- Top-right: calendar / clock / money ---------------------------------

func _build_info_panel() -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.08, 0.10, 0.14, 0.82), 10, 10.0))
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = 0.0
	panel.offset_right = -12.0
	panel.offset_top = 10.0
	panel.offset_bottom = 10.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_END
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)
	_date_label = _make_right_label(15, Color(0.85, 0.9, 0.96))
	vbox.add_child(_date_label)
	_time_label = _make_right_label(21, Color.WHITE)
	vbox.add_child(_time_label)
	vbox.add_child(_make_money_row("cash", Color8(126, 214, 148)))
	vbox.add_child(_make_money_row("card", Color8(120, 170, 235)))

func _make_right_label(font_size: int, col: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _make_money_row(kind: String, col: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon = PixelIconScript.new()
	icon.kind = kind
	icon.icon_color = col
	icon.custom_minimum_size = Vector2(20, 20)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var label := _make_right_label(16, col.lightened(0.25))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	if kind == "cash":
		_cash_label = label
	else:
		_card_label = label
	return row

# --- Bottom-left: movement ------------------------------------------------

func _build_movement_buttons() -> void:
	var left_btn = TouchButtonScript.new()
	left_btn.hold_mode = true
	left_btn.texture_path = "ui_btn_arrow_left_48x48.png"
	left_btn.texture_mode = "stretch"
	left_btn.custom_minimum_size = Vector2(86, 86)
	left_btn.anchor_top = 1.0
	left_btn.anchor_bottom = 1.0
	left_btn.offset_left = 18.0
	left_btn.offset_top = -104.0
	left_btn.offset_right = 104.0
	left_btn.offset_bottom = -18.0
	left_btn.hold_started.connect(func(): move_left_changed.emit(true))
	left_btn.hold_ended.connect(func(): move_left_changed.emit(false))
	add_child(left_btn)
	var right_btn = TouchButtonScript.new()
	right_btn.hold_mode = true
	right_btn.texture_path = "ui_btn_arrow_right_48x48.png"
	right_btn.texture_mode = "stretch"
	right_btn.custom_minimum_size = Vector2(86, 86)
	right_btn.anchor_top = 1.0
	right_btn.anchor_bottom = 1.0
	right_btn.offset_left = 114.0
	right_btn.offset_top = -104.0
	right_btn.offset_right = 200.0
	right_btn.offset_bottom = -18.0
	right_btn.hold_started.connect(func(): move_right_changed.emit(true))
	right_btn.hold_ended.connect(func(): move_right_changed.emit(false))
	add_child(right_btn)

# --- Bottom-center: action drawer + Phone --------------------------------

func _build_actions_drawer() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 14)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.alignment = BoxContainer.ALIGNMENT_END
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)

	_actions_row = HBoxContainer.new()
	_actions_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_actions_row.add_theme_constant_override("separation", 10)
	_actions_row.visible = false
	box.add_child(_actions_row)

	var phone_btn = TouchButtonScript.new()
	phone_btn.hold_mode = false
	phone_btn.texture_path = "ui_icon_phone_32x32.png"
	phone_btn.texture_mode = "icon_left"
	phone_btn.label_text = "Phone"
	phone_btn.custom_minimum_size = Vector2(130, 54)
	phone_btn.tapped.connect(func(): phone_requested.emit())
	_actions_row.add_child(phone_btn)

	_actions_toggle = TouchButtonScript.new()
	_actions_toggle.hold_mode = false
	_actions_toggle.texture_path = "ui_btn_drawer_toggle_48x24.png"
	_actions_toggle.texture_mode = "stretch"
	_actions_toggle.label_text = "Actions"
	_actions_toggle.custom_minimum_size = Vector2(150, 54)
	_actions_toggle.tapped.connect(_toggle_actions)
	box.add_child(_actions_toggle)

func _toggle_actions() -> void:
	_actions_row.visible = not _actions_row.visible
	_actions_toggle.set_label("Close" if _actions_row.visible else "Actions")

# --- Bottom-right: context Interact --------------------------------------

func _build_interact_button() -> void:
	_interact_btn = TouchButtonScript.new()
	_interact_btn.hold_mode = false
	_interact_btn.texture_path = "ui_btn_interact_64x64.png"
	_interact_btn.texture_mode = "icon_left"
	_interact_btn.label_text = "Interact"
	_interact_btn.custom_minimum_size = Vector2(196, 64)
	_interact_btn.anchor_left = 1.0
	_interact_btn.anchor_right = 1.0
	_interact_btn.anchor_top = 1.0
	_interact_btn.anchor_bottom = 1.0
	_interact_btn.offset_left = -214.0
	_interact_btn.offset_right = -18.0
	_interact_btn.offset_top = -82.0
	_interact_btn.offset_bottom = -18.0
	_interact_btn.visible = false
	_interact_btn.tapped.connect(func(): interact_pressed.emit())
	add_child(_interact_btn)

func set_interact(shown: bool, label := "") -> void:
	if _interact_btn.visible != shown:
		_interact_btn.visible = shown
	if shown and label != "" and _interact_btn.label_text != label:
		_interact_btn.set_label(label)

# --- Goal hint ------------------------------------------------------------

func _build_goal_hint() -> void:
	_hint_label = Label.new()
	_hint_label.text = "First goal: grab a snack from the Fridge"
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 16)
	_hint_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	_hint_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_hint_label.add_theme_constant_override("outline_size", 5)
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 8)
	_hint_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_label.grow_vertical = Control.GROW_DIRECTION_END
	_hint_label.visible = WorldState.intro_goal_active
	add_child(_hint_label)

# --- Intro ----------------------------------------------------------------

func _build_intro_panel() -> void:
	_intro_panel = Control.new()
	_intro_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_intro_panel)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.66)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro_panel.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	_intro_panel.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	center.add_child(box)
	var title := Label.new()
	title.text = "New life, new day. Let's get started."
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.97, 0.96, 0.92))
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	title.add_theme_constant_override("outline_size", 6)
	box.add_child(title)
	var btn := UI.make_text_button("Tap to Continue", Color(0.24, 0.55, 0.45), Vector2(220, 54), 18)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(_on_intro_continue)
	box.add_child(btn)

func _on_intro_continue() -> void:
	_intro_panel.visible = false
	intro_dismissed.emit()

# --- Refresh --------------------------------------------------------------

func _refresh_all() -> void:
	for m in _bars:
		_bars[m].value = WorldState.get_meter(m)
	_refresh_clock()
	_refresh_money()
	_refresh_goal_hint()

func _on_meter_changed(meter: String, value: float) -> void:
	if _bars.has(meter):
		_bars[meter].value = value

func _refresh_clock() -> void:
	_date_label.text = WorldState.date_string()
	_time_label.text = WorldState.time_string()

func _refresh_money() -> void:
	_cash_label.text = "$ %d" % WorldState.cash
	_card_label.text = "$ %d" % WorldState.card

func _refresh_goal_hint() -> void:
	_hint_label.visible = WorldState.intro_goal_active
