extends "res://scripts/ui/overlay_base.gd"
## Fridge interior popup: lists WorldState.fridge_items, tapping an item
## restores its meters and permanently removes it from the fridge.

const Assets := preload("res://scripts/assets.gd")

const ACCENT_FOOD := Color(0.72, 0.45, 0.22)
const ACCENT_DRINK := Color(0.25, 0.50, 0.72)

var _list: VBoxContainer

func _panel_size() -> Vector2:
	return Vector2(660.0, 0.0)

func _build_content() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	content.add_child(row)

	var tex: Texture2D = Assets.tex("ui_fridge_open_bg_320x480.png")
	if tex != null:
		var img := TextureRect.new()
		img.texture = tex
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.custom_minimum_size = Vector2(320.0, 480.0)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(img)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)

	var title := Label.new()
	title.text = "Fridge"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", COL_TEXT)
	col.add_child(title)

	var note := Label.new()
	note.text = "Tap an item to eat or drink it.\nIt is removed from the fridge for good!"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 14)
	note.add_theme_color_override("font_color", COL_TEXT_DIM)
	col.add_child(note)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(285.0, 330.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	var exit := UI.make_text_button("Exit", Color(0.62, 0.34, 0.30), Vector2(170, 48))
	exit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	exit.pressed.connect(_close)
	col.add_child(exit)

	WorldState.fridge_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	if WorldState.fridge_items.is_empty():
		var l := Label.new()
		l.text = "The fridge is empty.\nTime to go shopping!"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 15)
		l.add_theme_color_override("font_color", COL_TEXT_DIM)
		_list.add_child(l)
		return
	for item in WorldState.fridge_items:
		_list.add_child(_make_row(item))

func _effect_text(item: Dictionary) -> String:
	var parts: Array[String] = []
	if int(item.get("hunger", 0)) > 0:
		parts.append("+%d Hunger" % int(item.get("hunger", 0)))
	if int(item.get("thirst", 0)) > 0:
		parts.append("+%d Thirst" % int(item.get("thirst", 0)))
	if int(item.get("energy", 0)) > 0:
		parts.append("+%d Energy" % int(item.get("energy", 0)))
	if parts.is_empty():
		return "no effect"
	return " ".join(parts)

func _make_row(item: Dictionary) -> Button:
	var kind: String = item["kind"]
	var b := UI.make_text_button(
		"%s · %s   (%s)" % ["Eat" if kind == "food" else "Drink", item["name"], _effect_text(item)],
		ACCENT_FOOD if kind == "food" else ACCENT_DRINK,
		Vector2(280.0, 46.0), 13)
	var icon_tex: Texture2D = Assets.tex(item.get("icon", ""))
	if icon_tex != null:
		b.icon = icon_tex
	var item_id: String = item["id"]
	b.pressed.connect(func(): WorldState.consume_fridge_item(item_id))
	return b
