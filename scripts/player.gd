extends CharacterBody2D
## Player character. Uses the real PNG sprites from /assets/ (idle, 4-frame
## walk sheet, sleep-in-bed) and falls back to a procedural pixel drawing if
## the files are missing.

const Assets := preload("res://scripts/assets.gd")

const SPEED := 230.0
const GRAVITY := 1500.0

# Fallback palette (procedural drawing only).
const COL_SKIN := Color8(236, 188, 152)
const COL_HAIR := Color8(74, 52, 40)
const COL_SHIRT := Color8(64, 132, 190)
const COL_PANTS := Color8(52, 62, 78)
const COL_SHOE := Color8(38, 40, 46)
const COL_SHADOW := Color(0.0, 0.0, 0.0, 0.25)

var move_dir := 0
var busy := false
var pose := "stand"   # "stand" | "sleep"
var facing := 1

var _walk_phase := 0.0
var _sprite: Sprite2D
var _idle_tex: Texture2D
var _walk_tex: Texture2D
var _sleep_tex: Texture2D
var _vis_key := ""

func _ready() -> void:
	_idle_tex = Assets.tex("char_player_idle_48x64.png")
	_walk_tex = Assets.tex("char_player_walk_48x64.png")
	_sleep_tex = Assets.tex("char_player_sleep_64x48.png")
	if _idle_tex != null:
		_sprite = Sprite2D.new()
		_sprite.texture = _idle_tex
		_sprite.position = Vector2(0.0, -32.0)  # feet at the node origin
		add_child(_sprite)

func _physics_process(delta: float) -> void:
	var can_move := pose == "stand" and not busy
	var dir := 0
	if can_move:
		if move_dir != 0:
			dir = move_dir
		else:
			if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
				dir -= 1
			if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
				dir += 1
	velocity.x = dir * SPEED if can_move else 0.0
	if dir != 0:
		facing = dir
		_walk_phase += delta * 9.0
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y += GRAVITY * delta
	move_and_slide()
	_update_visual(dir != 0)
	if _sprite == null:
		queue_redraw()

func _update_visual(walking: bool) -> void:
	if _sprite == null:
		return
	var key := "%s_%s_%s" % [pose, str(walking), str(facing)]
	if pose != "sleep":
		key += "_" + str(int(_walk_phase) % 4)
	if key == _vis_key:
		return
	_vis_key = key
	if pose == "sleep":
		_sprite.texture = _sleep_tex
		_sprite.hframes = 1
		_sprite.frame = 0
		_sprite.position = Vector2(4.0, -20.0)
		_sprite.flip_h = false
		return
	_sprite.position = Vector2(0.0, -32.0)
	_sprite.flip_h = facing < 0
	if walking and _walk_tex != null:
		_sprite.texture = _walk_tex
		_sprite.hframes = 4
		_sprite.frame = int(_walk_phase) % 4
	else:
		_sprite.texture = _idle_tex
		_sprite.hframes = 1
		_sprite.frame = 0

# --- Procedural fallback drawing (only used when sprites are missing) ---

func _draw() -> void:
	if _sprite != null:
		return
	if pose == "sleep":
		_draw_sleeping()
		return
	var moving := absf(velocity.x) > 1.0
	draw_set_transform(Vector2(0.0, -1.0), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, 12.0, COL_SHADOW)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var swing: float = sin(_walk_phase) * 0.45 if moving else 0.0
	for side in [-1.0, 1.0]:
		var ang: float = swing * side
		draw_set_transform(Vector2(side * 3.5, -17.0), ang, Vector2.ONE)
		draw_rect(Rect2(-2.0, 0.0, 4.0, 13.0), COL_PANTS)
		draw_rect(Rect2(-2.5, 13.0, 5.0, 4.0), COL_SHOE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-8.0, -34.0, 16.0, 18.0), COL_SHIRT)
	var arm_swing: float = -swing * 0.6 if moving else 0.0
	for side in [-1.0, 1.0]:
		var ang2: float = arm_swing * side
		draw_set_transform(Vector2(side * 8.0, -32.0), ang2, Vector2.ONE)
		draw_rect(Rect2(-2.0, 0.0, 4.0, 13.0), COL_SHIRT)
		draw_rect(Rect2(-1.5, 12.0, 3.0, 4.0), COL_SKIN)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-6.0, -48.0, 12.0, 13.0), COL_SKIN)
	draw_rect(Rect2(-7.0, -50.0, 14.0, 6.0), COL_HAIR)
	draw_rect(Rect2(-7.0, -46.0, 3.0, 6.0), COL_HAIR)
	var ex := facing * 2.0
	draw_rect(Rect2(ex - 3.0, -43.0, 2.0, 2.0), Color8(40, 40, 46))
	draw_rect(Rect2(ex + 2.0, -43.0, 2.0, 2.0), Color8(40, 40, 46))
	draw_rect(Rect2(ex - 2.0, -39.0, 5.0, 1.0), Color8(150, 90, 80))

func _draw_sleeping() -> void:
	draw_set_transform(Vector2(0.0, -10.0), 0.0, Vector2.ONE)
	draw_rect(Rect2(-26.0, -6.0, 34.0, 10.0), COL_SHIRT)
	draw_rect(Rect2(-38.0, -6.0, 12.0, 6.0), COL_PANTS)
	draw_rect(Rect2(8.0, -8.0, 9.0, 9.0), COL_SKIN)
	draw_rect(Rect2(7.0, -11.0, 11.0, 5.0), COL_HAIR)
	draw_rect(Rect2(-40.0, -8.0, 6.0, 4.0), COL_SHOE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var t := Time.get_ticks_msec() / 1000.0
	var a := 0.5 + 0.4 * sin(t * 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(14.0, -18.0 - 4.0 * sin(t * 2.0)), "z", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(1, 1, 1, a))
	draw_string(ThemeDB.fallback_font, Vector2(22.0, -28.0 - 4.0 * sin(t * 2.0 + 1.0)), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, Color(1, 1, 1, a * 0.8))
