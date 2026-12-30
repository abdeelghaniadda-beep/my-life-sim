extends "res://scripts/ui/overlay_base.gd"
## Clean placeholder smartphone overlay: dark bezel frame, an in-screen clock
## status line, a 3x4 grid of empty app slots, and a Close button.

const Assets := preload("res://scripts/assets.gd")

var _status_label: Label

func _panel_size() -> Vector2:
	return Vector2(430.0, 0.0)

func _build_content() -> void:
	add_title("Phone")
	add_spacer(4.0)

	var phone_box := Control.new()
	phone_box.custom_minimum_size = Vector2(300.0, 525.0)
	phone_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(phone_box)

	var frame_tex: Texture2D = Assets.tex("ui_phone_frame_240x420.png")
	if frame_tex != null:
		var frame := TextureRect.new()
		frame.texture = frame_tex
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		phone_box.add_child(frame)
	else:
		var body := ColorRect.new()
		body.color = Color(0.20, 0.23, 0.29)
		body.set_anchors_preset(Control.PRESET_FULL_RECT)
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		phone_box.add_child(body)

	# Screen area inside the bezel (frame texture: screen ~ (18,36)-(222,380) of 240x420).
	var screen := Control.new()
	screen.position = Vector2(22.0, 45.0)
	screen.size = Vector2(256.0, 430.0)
	screen.mouse_filter = Control.MOUSE_FILTER_PASS
	phone_box.add_child(screen)

	if frame_tex == null:
		var screen_bg := ColorRect.new()
		screen_bg.color = Color(0.10, 0.12, 0.16)
		screen_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		screen_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		screen.add_child(screen_bg)

	_status_label = Label.new()
	_status_label.text = "%s   -   %s" % [WorldState.time_string(), WorldState.date_string()]
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", Color(0.85, 0.88, 0.92))
	_status_label.position = Vector2(6.0, 4.0)
	_status_label.size = Vector2(244.0, 16.0)
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(_status_label)
	WorldState.clock_changed.connect(_refresh_status)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.position = Vector2(8.0, 28.0)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(grid)

	var palette := [
		Color8(226, 106, 106), Color8(106, 170, 226), Color8(106, 190, 120),
		Color8(230, 180, 90), Color8(160, 120, 200), Color8(90, 190, 190),
		Color8(200, 140, 100), Color8(120, 140, 170), Color8(190, 120, 150),
		Color8(140, 190, 120), Color8(226, 160, 106), Color8(120, 190, 226),
	]
	for i in 12:
		var tile := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = palette[i % palette.size()].darkened(0.35)
		sb.set_corner_radius_all(14)
		sb.set_border_width_all(2)
		var bc: Color = palette[i % palette.size()]
		sb.border_color = Color(bc.r, bc.g, bc.b, 0.6)
		tile.add_theme_stylebox_override("panel", sb)
		tile.custom_minimum_size = Vector2(76.0, 76.0)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(tile)

	var hint := Label.new()
	hint.text = "Apps coming in future updates"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.6, 0.65, 0.72))
	hint.position = Vector2(6.0, 404.0)
	hint.size = Vector2(244.0, 16.0)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(hint)

	add_spacer(8.0)
	var close := UI.make_text_button("Close", Color(0.30, 0.42, 0.55), Vector2(200, 50), 17)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close)
	content.add_child(close)

func _refresh_status() -> void:
	_status_label.text = "%s   -   %s" % [WorldState.time_string(), WorldState.date_string()]
