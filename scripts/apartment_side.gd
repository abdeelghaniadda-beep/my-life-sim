extends Node2D
## Side-view apartment vertical slice: room visuals, stations, player,
## camera, HUD wiring and the station overlays / mini-games.

const Assets := preload("res://scripts/assets.gd")
const StationScript := preload("res://scripts/station.gd")
const PlayerScript := preload("res://scripts/player.gd")
const FridgeOverlay := preload("res://scripts/ui/fridge_overlay.gd")
const SinkOverlay := preload("res://scripts/ui/sink_overlay.gd")
const ShowerOverlay := preload("res://scripts/ui/shower_overlay.gd")
const ToiletOverlay := preload("res://scripts/ui/toilet_overlay.gd")
const PhoneOverlay := preload("res://scripts/ui/phone_overlay.gd")
const HudScene := preload("res://scenes/hud.tscn")

const ROOM_W := 1600.0
const ROOM_H := 720.0
const FLOOR_TOP := 600.0   # wall/floor seam
const BASE_Y := 648.0      # feet / furniture baseline
const INTERACT_RADIUS := 95.0
const BATH_X0 := 780.0
const BATH_X1 := 1250.0

const STATION_DEFS := [
	{"id": "bed", "name": "Bed", "x": 280.0, "interactive": false},
	{"id": "fridge", "name": "Fridge", "x": 470.0, "interactive": true},
	{"id": "sink", "name": "Sink", "x": 870.0, "interactive": true},
	{"id": "toilet", "name": "Toilet", "x": 1010.0, "interactive": true},
	{"id": "shower", "name": "Shower", "x": 1150.0, "interactive": true},
	{"id": "tv", "name": "TV", "x": 1390.0, "interactive": true},
]

var player
var hud
var camera: Camera2D
var stations := {}
var _overlay_layer: CanvasLayer
var _active_overlay
var _nearest = null
var _tv_busy := false
var _prev_interact_key := false
var _left_held := false
var _right_held := false

func _ready() -> void:
	_build_room_collision()
	_build_room_visuals()
	_build_stations()
	_build_player()
	_build_camera()
	_build_hud()
	_build_overlay_layer()
	_start_intro()

func _draw() -> void:
	# Fallback backdrop colors (visible only if the tile textures are missing).
	draw_rect(Rect2(0.0, 0.0, ROOM_W, FLOOR_TOP), Color8(230, 211, 179))
	draw_rect(Rect2(0.0, FLOOR_TOP, ROOM_W, ROOM_H - FLOOR_TOP), Color8(138, 106, 74))

# --- Room ----------------------------------------------------------------

func _build_room_collision() -> void:
	var body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(ROOM_W + 400.0, 60.0)
	floor_shape.shape = rect
	floor_shape.position = Vector2(ROOM_W * 0.5, BASE_Y + 30.0)
	body.add_child(floor_shape)
	add_child(body)

func _build_room_visuals() -> void:
	_add_wall_segment("side_apt_wall_bg_64x64.png", 0.0, BATH_X0)
	_add_wall_segment("side_apt_bathroom_wall_64x64.png", BATH_X0, BATH_X1 - BATH_X0)
	_add_wall_segment("side_apt_wall_bg_64x64.png", BATH_X1, ROOM_W - BATH_X1)

	var floor_tex: Texture2D = Assets.tex("side_apt_floor_64x32.png")
	if floor_tex != null:
		var s := Sprite2D.new()
		s.texture = floor_tex
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(0.0, 0.0, ROOM_W, ROOM_H - FLOOR_TOP)
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.position = Vector2(0.0, FLOOR_TOP)
		add_child(s)

	# Baseboard + rug (drawn above the tiled surfaces).
	var baseboard := ColorRect.new()
	baseboard.color = Color8(62, 50, 42)
	baseboard.position = Vector2(0.0, FLOOR_TOP - 6.0)
	baseboard.size = Vector2(ROOM_W, 10.0)
	baseboard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(baseboard)
	var rug := ColorRect.new()
	rug.color = Color8(150, 72, 72)
	rug.position = Vector2(560.0, 636.0)
	rug.size = Vector2(210.0, 50.0)
	rug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rug)
	var rug_inner := ColorRect.new()
	rug_inner.color = Color8(176, 92, 92)
	rug_inner.position = Vector2(574.0, 644.0)
	rug_inner.size = Vector2(182.0, 34.0)
	rug_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rug_inner)

	_add_decor_sprite("side_apt_window_64x64.png", Vector2(300.0, 132.0))
	_add_decor_sprite("side_apt_wall_decor_32x32.png", Vector2(640.0, 136.0))
	_add_decor_sprite("side_apt_door_48x80.png", Vector2(1540.0, BASE_Y), true)

func _add_wall_segment(file_name: String, x0: float, width: float) -> void:
	var t: Texture2D = Assets.tex(file_name)
	if t == null:
		return
	var s := Sprite2D.new()
	s.texture = t
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(0.0, 0.0, width, FLOOR_TOP)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.position = Vector2(x0, 0.0)
	add_child(s)

func _add_decor_sprite(file_name: String, pos: Vector2, bottom_aligned := false) -> void:
	var t: Texture2D = Assets.tex(file_name)
	if t == null:
		return
	var s := Sprite2D.new()
	s.texture = t
	if bottom_aligned:
		s.position = Vector2(pos.x, pos.y - t.get_height() * 0.5)
	else:
		s.position = pos
	add_child(s)

# --- Stations / player / camera -----------------------------------------

func _build_stations() -> void:
	for def in STATION_DEFS:
		var st := StationScript.new()
		st.station_id = def["id"]
		st.display_name = def["name"]
		st.interactive = def["interactive"]
		st.position = Vector2(def["x"], BASE_Y)
		add_child(st)
		stations[def["id"]] = st
	WorldState.intro_goal_changed.connect(_on_intro_goal_changed)
	stations["fridge"].highlight = WorldState.intro_goal_active

func _build_player() -> void:
	player = PlayerScript.new()
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20.0, 46.0)
	cs.shape = shape
	cs.position = Vector2(0.0, -23.0)
	player.add_child(cs)
	player.position = Vector2(STATION_DEFS[0]["x"], BASE_Y)
	player.z_index = 5
	add_child(player)

func _build_camera() -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(ROOM_W)
	camera.limit_top = 0
	camera.limit_bottom = int(ROOM_H)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	hud = HudScene.instantiate()
	add_child(hud)
	hud.move_left_changed.connect(_on_move_left)
	hud.move_right_changed.connect(_on_move_right)
	hud.interact_pressed.connect(_try_interact)
	hud.phone_requested.connect(_open_phone)
	hud.intro_dismissed.connect(_on_intro_dismissed)

func _build_overlay_layer() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 15
	add_child(_overlay_layer)

# --- Intro ---------------------------------------------------------------

func _start_intro() -> void:
	player.pose = "sleep"
	player.position = Vector2(STATION_DEFS[0]["x"] + 6.0, BASE_Y)
	WorldState.set_time_paused(true)

func _on_intro_dismissed() -> void:
	player.pose = "stand"
	WorldState.set_time_paused(false)
	player.position.x = STATION_DEFS[0]["x"] + 96.0
	_spawn_floater("Good morning! Check the Fridge.", player.position + Vector2(0.0, -78.0))

func _on_intro_goal_changed() -> void:
	stations["fridge"].highlight = WorldState.intro_goal_active

# --- Input / proximity ---------------------------------------------------

func _process(_delta: float) -> void:
	var key_pressed := Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE)
	if key_pressed and not _prev_interact_key:
		_try_interact()
	_prev_interact_key = key_pressed
	_update_proximity()

func _update_proximity() -> void:
	if _active_overlay != null or player.busy or player.pose != "stand":
		hud.set_interact(false)
		_nearest = null
		return
	var best = null
	var best_d := INTERACT_RADIUS
	for id in stations:
		var st = stations[id]
		if not st.interactive:
			continue
		var d := absf(player.position.x - st.position.x)
		if d <= best_d:
			best_d = d
			best = st
	_nearest = best
	if best != null:
		hud.set_interact(true, best.display_name)
	else:
		hud.set_interact(false)

func _try_interact() -> void:
	if _active_overlay != null or player.busy or player.pose != "stand":
		return
	if _nearest == null:
		return
	match _nearest.station_id:
		"fridge":
			WorldState.complete_intro_goal()
			_open_overlay(FridgeOverlay.new())
		"sink":
			_open_overlay(SinkOverlay.new())
		"toilet":
			_open_overlay(ToiletOverlay.new())
		"shower":
			_open_overlay(ShowerOverlay.new())
		"tv":
			_start_tv()

func _on_move_left(pressed: bool) -> void:
	_left_held = pressed
	_update_move_dir()

func _on_move_right(pressed: bool) -> void:
	_right_held = pressed
	_update_move_dir()

func _update_move_dir() -> void:
	player.move_dir = (1 if _right_held else 0) - (1 if _left_held else 0)

# --- Overlays ------------------------------------------------------------

func _open_overlay(overlay) -> void:
	_active_overlay = overlay
	WorldState.set_time_paused(true)
	player.busy = true
	overlay.closed.connect(_on_overlay_closed, CONNECT_ONE_SHOT)
	_overlay_layer.add_child(overlay)

func _on_overlay_closed() -> void:
	_active_overlay = null
	player.busy = false
	WorldState.set_time_paused(false)

func _open_phone() -> void:
	if _active_overlay != null:
		return
	_open_overlay(PhoneOverlay.new())

# --- TV ------------------------------------------------------------------

func _start_tv() -> void:
	if _tv_busy:
		return
	_tv_busy = true
	player.busy = true
	var tv = stations["tv"]
	tv.watching = true
	player.facing = 1 if tv.position.x > player.position.x else -1
	_spawn_floater("Watching TV...", player.position + Vector2(0.0, -78.0))
	await get_tree().create_timer(5.0).timeout
	if not is_instance_valid(tv):
		return
	tv.watching = false
	WorldState.add_meter("energy", 12.0)
	WorldState.advance_minutes(30)
	_spawn_floater("+12 Energy", player.position + Vector2(0.0, -78.0))
	player.busy = false
	_tv_busy = false

# --- Floating labels -----------------------------------------------------

func _spawn_floater(text: String, world_pos: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 5)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = world_pos + Vector2(-110.0, 0.0)
	l.size = Vector2(220.0, 26.0)
	l.z_index = 50
	add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", world_pos.y - 40.0, 1.5).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 1.5).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(l.queue_free)
