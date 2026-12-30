extends RefCounted
## Shared UI construction helpers (panel styles + styled text buttons).

static func panel_style(bg := Color(0.11, 0.13, 0.17, 0.85), radius := 12, margin := 12.0, border := Color(0.32, 0.42, 0.55)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(2)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	return sb

static func make_text_button(text: String, accent := Color(0.23, 0.52, 0.78), min_size := Vector2(150, 46), font_size := 17) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color(0.88, 0.94, 1.0))
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.5))
	for state in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = accent
		if state == "hover":
			sb.bg_color = accent.lightened(0.12)
		elif state == "pressed":
			sb.bg_color = accent.darkened(0.18)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(8.0)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b
