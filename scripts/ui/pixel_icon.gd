extends Control
## Tiny HUD icon. Prefers the matching PNG from /assets/, falls back to a
## procedural pixel glyph. Optionally draws a warning ring when its linked
## meter drops below 25%.

const Assets := preload("res://scripts/assets.gd")

const ICON_FILES := {
	"hunger": "ui_icon_hunger_24x24.png",
	"thirst": "ui_icon_thirst_24x24.png",
	"energy": "ui_icon_energy_24x24.png",
	"hygiene": "ui_icon_hygiene_24x24.png",
	"bladder": "ui_icon_bladder_24x24.png",
	"cash": "ui_icon_cash_24x24.png",
	"card": "ui_icon_card_24x24.png",
}

@export var kind := "hunger"
@export var icon_color := Color.WHITE
@export var meter_link := ""

var _tex: Texture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = Assets.tex(ICON_FILES.get(kind, ""))
	if meter_link != "":
		WorldState.meter_changed.connect(_on_meter_changed)

func _on_meter_changed(_m: String, _v: float) -> void:
	queue_redraw()

func _draw() -> void:
	var mid := Vector2(size.x * 0.5, size.y * 0.5)
	var s := minf(size.x, size.y)
	if _tex != null:
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
	else:
		_draw_glyph(mid, s)
	if meter_link != "" and WorldState.get_meter(meter_link) < 25.0:
		draw_arc(mid, s * 0.62, 0.0, TAU, 24, Color(0.95, 0.25, 0.25, 0.9), 2.0)

func _draw_glyph(mid: Vector2, s: float) -> void:
	var c := icon_color
	match kind:
		"hunger":
			for dx in [-3.0, 0.0, 3.0]:
				draw_line(Vector2(mid.x + dx, mid.y - s * 0.42), Vector2(mid.x + dx, mid.y - s * 0.05), c, 2.0)
			draw_line(Vector2(mid.x - 3.0, mid.y - s * 0.05), Vector2(mid.x + 3.0, mid.y - s * 0.05), c, 2.0)
			draw_line(Vector2(mid.x, mid.y - s * 0.05), Vector2(mid.x, mid.y + s * 0.42), c, 2.0)
		"thirst":
			draw_circle(Vector2(mid.x, mid.y - s * 0.12), s * 0.26, c)
			var pts := PackedVector2Array([Vector2(mid.x - s * 0.26, mid.y - s * 0.02), Vector2(mid.x + s * 0.26, mid.y - s * 0.02), Vector2(mid.x, mid.y + s * 0.42)])
			draw_colored_polygon(pts, c)
		"energy":
			var pts := PackedVector2Array([
				Vector2(mid.x + s * 0.15, mid.y - s * 0.45),
				Vector2(mid.x - s * 0.25, mid.y + s * 0.08),
				Vector2(mid.x - s * 0.02, mid.y + s * 0.08),
				Vector2(mid.x - s * 0.15, mid.y + s * 0.45),
				Vector2(mid.x + s * 0.25, mid.y - s * 0.10),
				Vector2(mid.x + s * 0.02, mid.y - s * 0.10),
			])
			draw_colored_polygon(pts, c)
		"hygiene":
			draw_rect(Rect2(mid.x - s * 0.34, mid.y + s * 0.02, s * 0.68, s * 0.30), c)
			draw_circle(Vector2(mid.x - s * 0.15, mid.y - s * 0.20), s * 0.12, c)
			draw_circle(Vector2(mid.x + s * 0.18, mid.y - s * 0.28), s * 0.09, c)
		"bladder":
			draw_rect(Rect2(mid.x - s * 0.30, mid.y - s * 0.30, s * 0.60, s * 0.48), c)
			draw_rect(Rect2(mid.x - s * 0.18, mid.y + s * 0.18, s * 0.36, s * 0.12), c)
		"cash":
			draw_rect(Rect2(mid.x - s * 0.45, mid.y - s * 0.28, s * 0.90, s * 0.56), c)
			draw_string(get_theme_default_font(), Vector2(mid.x - 8.0, mid.y + 5.0), "$", HORIZONTAL_ALIGNMENT_CENTER, 16.0, 11, Color(0.08, 0.30, 0.14))
		"card":
			draw_rect(Rect2(mid.x - s * 0.45, mid.y - s * 0.32, s * 0.90, s * 0.62), c)
			draw_rect(Rect2(mid.x - s * 0.45, mid.y - s * 0.18, s * 0.90, s * 0.12), Color(0.10, 0.18, 0.28))
			draw_rect(Rect2(mid.x - s * 0.30, mid.y + s * 0.06, s * 0.22, s * 0.12), Color(0.95, 0.85, 0.4))
		_:
			draw_circle(mid, s * 0.3, c)
