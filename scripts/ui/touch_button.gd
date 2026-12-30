extends Control
## Touch button: drawn with a PNG from /assets/ when available, otherwise a
## clean procedural style. Supports hold (movement) and tap (interact /
## actions) modes. Receiving both a touch and its emulated mouse event is
## harmless because pressed-state changes are idempotent.

const Assets := preload("res://scripts/assets.gd")

signal hold_started
signal hold_ended
signal tapped

@export var hold_mode := true
@export var label_text := ""
@export var texture_path := ""
@export var texture_mode := "stretch"   # "stretch" | "icon_left" | "center"
@export var base_color := Color(0.16, 0.19, 0.25, 0.92)
@export var press_color := Color(0.30, 0.44, 0.56, 0.95)

var _down := false
var _tex: Texture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_exited.connect(_on_mouse_exited)
	_tex = Assets.tex(texture_path)

func set_label(text: String) -> void:
	label_text = text
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_set_down(event.pressed, true)
	elif event is InputEventScreenTouch:
		_set_down(event.pressed, true)

func _set_down(down: bool, fire_tap := false) -> void:
	if _down == down:
		return
	_down = down
	queue_redraw()
	if hold_mode:
		if down:
			hold_started.emit()
		else:
			hold_ended.emit()
	elif not down and fire_tap:
		tapped.emit()

func _on_mouse_exited() -> void:
	if _down:
		_set_down(false)

func _draw() -> void:
	if _tex != null:
		_draw_textured()
	else:
		_draw_procedural()

func _draw_textured() -> void:
	var tint := Color(0.72, 0.72, 0.72) if _down else Color.WHITE
	match texture_mode:
		"icon_left":
			var isz := size.y - 12.0
			draw_texture_rect(_tex, Rect2(Vector2(6.0, 6.0), Vector2(isz, isz)), false, tint)
			if label_text != "":
				_draw_center_text(Rect2(Vector2(isz + 14.0, 0.0), Vector2(size.x - isz - 20.0, size.y)))
		"center":
			var ts := _tex.get_size()
			var sc := minf(size.x / ts.x, size.y / ts.y) * 0.8
			var ds := ts * sc
			draw_texture_rect(_tex, Rect2((size - ds) * 0.5, ds), false, tint)
		_:
			draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false, tint)
			if label_text != "":
				_draw_center_text(Rect2(Vector2.ZERO, size))

func _draw_center_text(area: Rect2) -> void:
	var f := get_theme_default_font()
	var fs := 16
	var y := area.get_center().y + f.get_height(fs) * 0.35
	draw_string(f, area.position + Vector2(1.0, 1.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, fs, Color(0, 0, 0, 0.7))
	draw_string(f, area.position, label_text, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, fs, Color.WHITE)

func _draw_procedural() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = press_color if _down else base_color
	sb.set_corner_radius_all(int(minf(size.x, size.y) * 0.22))
	sb.set_border_width_all(2)
	sb.border_color = Color(1, 1, 1, 0.25 if _down else 0.12)
	sb.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	var mid := size * 0.5
	if texture_path.contains("left"):
		draw_colored_polygon(PackedVector2Array([mid + Vector2(9, -15), mid + Vector2(9, 15), mid + Vector2(-11, 0)]), Color.WHITE)
	elif texture_path.contains("right"):
		draw_colored_polygon(PackedVector2Array([mid + Vector2(-9, -15), mid + Vector2(-9, 15), mid + Vector2(11, 0)]), Color.WHITE)
	elif texture_path.contains("interact"):
		draw_circle(mid, size.y * 0.3, Color(1.0, 0.84, 0.25))
		draw_rect(Rect2(mid - Vector2(5, 5), Vector2(10, 10)), Color.WHITE)
	elif texture_path.contains("phone"):
		draw_rect(Rect2(mid - Vector2(9, 14), Vector2(18, 28)), Color.WHITE)
		draw_rect(Rect2(mid - Vector2(6, 11), Vector2(12, 22)), Color(0.2, 0.24, 0.3))
	if label_text != "":
		_draw_center_text(Rect2(Vector2.ZERO, size))
