extends Node2D
## Interactive furniture station. Prefers the real PNG sprite from /assets/,
## falls back to procedural pixel drawing. Also draws the pulsing goal
## highlight ring + bouncing arrow used by the intro.

const Assets := preload("res://scripts/assets.gd")

const COL_WOOD := Color8(150, 111, 74)
const COL_WOOD_DARK := Color8(112, 80, 52)
const COL_METAL := Color8(180, 190, 198)
const COL_WHITE := Color8(232, 236, 240)
const COL_GOLD := Color(1.0, 0.84, 0.25)

const SPRITE_FILES := {
	"bed": "side_apt_bed_80x48.png",
	"fridge": "side_apt_fridge_closed_48x80.png",
	"sink": "side_apt_sink_48x64.png",
	"toilet": "side_apt_toilet_40x48.png",
	"shower": "side_apt_shower_56x80.png",
	"tv": "side_apt_tv_stand_64x48.png",
}
const TV_ON_FILE := "side_apt_tv_on_64x48.png"

@export var station_id := ""
@export var display_name := ""
@export var interactive := true

var highlight := false
var watching := false

var _t := 0.0
var _sprite: Sprite2D
var _stand_tex: Texture2D
var _tv_on_tex: Texture2D
var _tv_anim_on := false

func _ready() -> void:
	_stand_tex = Assets.tex(SPRITE_FILES.get(station_id, ""))
	if station_id == "tv":
		_tv_on_tex = Assets.tex(TV_ON_FILE)
	if _stand_tex != null:
		_sprite = Sprite2D.new()
		_sprite.texture = _stand_tex
		_sprite.position = Vector2(0.0, -_stand_tex.get_height() * 0.5)
		add_child(_sprite)

func _process(delta: float) -> void:
	_t += delta
	if station_id == "tv" and _sprite != null:
		var want_anim := watching and _tv_on_tex != null
		if want_anim != _tv_anim_on:
			_tv_anim_on = want_anim
			if want_anim:
				_sprite.texture = _tv_on_tex
				_sprite.hframes = 2
			else:
				_sprite.texture = _stand_tex
				_sprite.hframes = 1
				_sprite.frame = 0
		if want_anim:
			_sprite.frame = int(_t * 3.0) % 2
	# Always repaint: cheap (6 stations) and guarantees the goal-highlight
	# ring disappears the moment `highlight` turns off.
	queue_redraw()

func bounds() -> Rect2:
	if _sprite != null and _sprite.texture != null:
		var ts := _sprite.texture.get_size()
		return Rect2(-ts.x * 0.5, -ts.y, ts.x, ts.y)
	match station_id:
		"bed": return Rect2(-44.0, -26.0, 88.0, 26.0)
		"fridge": return Rect2(-24.0, -80.0, 48.0, 80.0)
		"sink": return Rect2(-24.0, -64.0, 48.0, 64.0)
		"toilet": return Rect2(-20.0, -48.0, 40.0, 48.0)
		"shower": return Rect2(-28.0, -80.0, 56.0, 80.0)
		"tv": return Rect2(-32.0, -48.0, 64.0, 48.0)
	return Rect2(-20.0, -40.0, 40.0, 40.0)

func _draw() -> void:
	if _sprite == null:
		match station_id:
			"bed": _draw_bed()
			"fridge": _draw_fridge()
			"sink": _draw_sink()
			"toilet": _draw_toilet()
			"shower": _draw_shower()
			"tv": _draw_tv()
	if highlight:
		_draw_highlight_ring()

# --- Goal highlight (always drawn, sprite or not) -----------------------

func _draw_highlight_ring() -> void:
	var a := 0.45 + 0.35 * sin(_t * 4.5)
	var b := bounds().grow(8.0)
	draw_rect(b, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, a), false, 3.0)
	var py := b.position.y - 24.0 + sin(_t * 5.0) * 5.0
	var cx := b.get_center().x
	var pts := PackedVector2Array([Vector2(cx - 9.0, py - 14.0), Vector2(cx + 9.0, py - 14.0), Vector2(cx, py)])
	draw_colored_polygon(pts, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, a))

# --- Procedural fallbacks (only used when sprites are missing) ----------

func _draw_bed() -> void:
	draw_rect(Rect2(-72.0, -8.0, 144.0, 8.0), COL_WOOD_DARK)
	draw_rect(Rect2(-66.0, 0.0, 8.0, 2.0), COL_WOOD_DARK)
	draw_rect(Rect2(58.0, 0.0, 8.0, 2.0), COL_WOOD_DARK)
	draw_rect(Rect2(-74.0, -44.0, 10.0, 38.0), COL_WOOD)
	draw_rect(Rect2(64.0, -30.0, 8.0, 24.0), COL_WOOD)
	draw_rect(Rect2(-64.0, -24.0, 128.0, 16.0), COL_WHITE)
	draw_rect(Rect2(-34.0, -26.0, 98.0, 18.0), Color8(86, 140, 190))
	draw_rect(Rect2(-34.0, -26.0, 98.0, 5.0), Color8(104, 158, 206))
	draw_rect(Rect2(-60.0, -30.0, 30.0, 10.0), Color8(245, 248, 252))

func _draw_fridge() -> void:
	draw_rect(Rect2(-22.0, -78.0, 44.0, 78.0), COL_WHITE)
	draw_rect(Rect2(-22.0, -78.0, 44.0, 4.0), Color8(210, 216, 222))
	draw_rect(Rect2(-22.0, -46.0, 44.0, 2.0), Color8(200, 206, 214))
	draw_line(Vector2(0.0, -78.0), Vector2(0.0, 0.0), Color8(205, 211, 219), 2.0)
	draw_rect(Rect2(6.0, -70.0, 4.0, 14.0), COL_METAL)
	draw_rect(Rect2(6.0, -40.0, 4.0, 18.0), COL_METAL)
	draw_circle(Vector2(-10.0, -60.0), 3.0, Color8(226, 106, 106))
	draw_circle(Vector2(-10.0, -34.0), 3.0, Color8(106, 170, 226))
	draw_rect(Rect2(-15.0, -24.0, 10.0, 7.0), Color8(255, 236, 160))

func _draw_sink() -> void:
	draw_rect(Rect2(-24.0, -104.0, 48.0, 36.0), Color8(96, 118, 134))
	draw_rect(Rect2(-20.0, -100.0, 40.0, 28.0), Color8(168, 208, 230))
	draw_line(Vector2(-20.0, -100.0), Vector2(-6.0, -100.0), Color(1, 1, 1, 0.45), 3.0)
	draw_rect(Rect2(-30.0, -36.0, 60.0, 10.0), Color8(96, 118, 134))
	draw_rect(Rect2(-26.0, -26.0, 52.0, 26.0), Color8(122, 90, 60))
	draw_rect(Rect2(-6.0, -20.0, 12.0, 8.0), COL_METAL)
	draw_rect(Rect2(-22.0, -34.0, 44.0, 6.0), Color8(70, 88, 102))
	draw_rect(Rect2(-3.0, -44.0, 6.0, 10.0), COL_METAL)
	draw_rect(Rect2(-10.0, -46.0, 16.0, 4.0), COL_METAL)

func _draw_toilet() -> void:
	draw_rect(Rect2(-16.0, -36.0, 14.0, 26.0), COL_WHITE)
	draw_rect(Rect2(-14.0, -34.0, 10.0, 8.0), Color8(205, 212, 220))
	draw_rect(Rect2(-12.0, -40.0, 6.0, 4.0), COL_METAL)
	draw_rect(Rect2(-12.0, -12.0, 10.0, 12.0), COL_WHITE)
	draw_set_transform(Vector2(-2.0, -12.0), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 12.0, COL_WHITE)
	draw_circle(Vector2.ZERO, 7.0, Color8(198, 210, 222))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_shower() -> void:
	draw_rect(Rect2(-28.0, -8.0, 56.0, 8.0), Color8(214, 222, 228))
	draw_rect(Rect2(-28.0, -84.0, 56.0, 76.0), Color(0.72, 0.8, 0.86, 0.30))
	draw_line(Vector2(-28.0, -84.0), Vector2(-28.0, -8.0), Color8(150, 190, 205), 2.0)
	draw_line(Vector2(28.0, -84.0), Vector2(28.0, -8.0), Color8(150, 190, 205), 2.0)
	draw_line(Vector2(-28.0, -84.0), Vector2(28.0, -84.0), Color8(150, 190, 205), 2.0)
	draw_line(Vector2(-28.0, -46.0), Vector2(28.0, -46.0), Color(150.0 / 255.0, 190.0 / 255.0, 205.0 / 255.0, 0.47), 1.0)
	draw_rect(Rect2(-2.0, -92.0, 4.0, 12.0), COL_METAL)
	draw_rect(Rect2(-14.0, -94.0, 20.0, 6.0), COL_METAL)
	draw_circle(Vector2(0.0, -4.0), 2.5, Color8(140, 150, 158))

func _draw_tv() -> void:
	draw_rect(Rect2(-38.0, -22.0, 76.0, 22.0), COL_WOOD)
	draw_rect(Rect2(-38.0, -22.0, 76.0, 4.0), COL_WOOD_DARK)
	draw_rect(Rect2(-32.0, -56.0, 64.0, 34.0), Color8(38, 42, 50))
	var screen_col := Color8(28, 34, 44)
	if watching:
		var anim := _t * 3.0
		screen_col = Color(0.45 + 0.2 * sin(anim), 0.6 + 0.15 * sin(anim + 2.1), 0.85 + 0.15 * sin(anim + 4.2))
	draw_rect(Rect2(-27.0, -51.0, 54.0, 24.0), screen_col)
	if watching:
		var y := fposmod(_t * 40.0, 24.0)
		draw_rect(Rect2(-27.0, -51.0 + y, 54.0, 3.0), Color(1, 1, 1, 0.18))
	draw_circle(Vector2(26.0, -25.0), 1.5, Color8(96, 220, 120) if watching else Color8(220, 90, 80))
