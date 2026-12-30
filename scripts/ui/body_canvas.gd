extends Control
## Body silhouette with clickable dirty zones (head, torso, arms, legs) for
## the shower mini-game. Uses ui_shower_body_160x320.png as the base and
## ui_dirt_spot_32x32.png patches, with procedural fallbacks.

const Assets := preload("res://scripts/assets.gd")

signal zone_scrubbed(zone_id: String, zone_pos: Vector2)

const ZONE_MAX := {
	"head": 2,
	"torso": 3,
	"arm_l": 2,
	"arm_r": 2,
	"leg_l": 3,
	"leg_r": 3,
}

# Normalized rects inside the drawn body rect.
const ZONE_RECTS := {
	"head": Rect2(0.34, 0.04, 0.32, 0.16),
	"torso": Rect2(0.28, 0.20, 0.44, 0.27),
	"arm_l": Rect2(0.11, 0.21, 0.15, 0.27),
	"arm_r": Rect2(0.74, 0.21, 0.15, 0.27),
	"leg_l": Rect2(0.33, 0.49, 0.16, 0.45),
	"leg_r": Rect2(0.51, 0.49, 0.16, 0.45),
}

const COL_DIRT_FALLBACK := Color(0.42, 0.31, 0.21, 0.85)
const SEEDS := [0.31, 0.57, 0.83, 0.13, 0.67, 0.45]

var dirt := {}
var _body_tex: Texture2D
var _dirt_tex: Texture2D
var _body_rect := Rect2()
var _last_ms := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_body_tex = Assets.tex("ui_shower_body_160x320.png")
	_dirt_tex = Assets.tex("ui_dirt_spot_32x32.png")
	for z in ZONE_MAX:
		dirt[z] = int(ZONE_MAX[z])

func total_dirt() -> int:
	var t := 0
	for z in dirt:
		t += int(dirt[z])
	return t

func _zone_rects() -> Dictionary:
	var out := {}
	for z in ZONE_RECTS:
		var n: Rect2 = ZONE_RECTS[z]
		out[z] = Rect2(_body_rect.position + n.position * _body_rect.size, n.size * _body_rect.size)
	return out

func _draw() -> void:
	var w := minf(size.x, size.y * 0.5)
	_body_rect = Rect2(Vector2((size.x - w) * 0.5, (size.y - w * 2.0) * 0.5), Vector2(w, w * 2.0))
	if _body_tex != null:
		draw_texture_rect(_body_tex, _body_rect, false)
	else:
		var rects := _zone_rects()
		for z in ZONE_RECTS:
			draw_rect(rects[z], Color8(236, 188, 152))
		draw_circle(rects["head"].get_center(), rects["head"].size.x * 0.55, Color8(236, 188, 152))
	var rects := _zone_rects()
	for z in dirt:
		var lvl := int(dirt[z])
		if lvl <= 0:
			continue
		var r: Rect2 = rects[z]
		for i in lvl * 2:
			var fx: float = SEEDS[(i * 2) % SEEDS.size()]
			var fy: float = SEEDS[(i * 2 + 1) % SEEDS.size()]
			var p := Vector2(r.position.x + r.size.x * fx, r.position.y + r.size.y * fy)
			var dsz := 12.0 + 6.0 * fy
			if _dirt_tex != null:
				draw_texture_rect(_dirt_tex, Rect2(p - Vector2(dsz, dsz) * 0.5, Vector2(dsz, dsz)), false, Color(1, 1, 1, 0.85))
			else:
				draw_circle(p, dsz * 0.5, COL_DIRT_FALLBACK)

func _gui_input(event: InputEvent) -> void:
	var pos := Vector2.ZERO
	var hit := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		hit = true
		pos = event.position
	elif event is InputEventScreenTouch and event.pressed:
		hit = true
		pos = event.position
	if not hit:
		return
	var now := Time.get_ticks_msec()
	if now - _last_ms < 80:
		return
	_last_ms = now
	var rects := _zone_rects()
	for z in rects:
		if rects[z].has_point(pos):
			zone_scrubbed.emit(z, rects[z].get_center())
			return
