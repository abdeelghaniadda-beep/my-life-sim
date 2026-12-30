extends "res://scripts/ui/overlay_base.gd"
## Sink mini-game: mirror close-up showing the player's face. Tapping the
## face spawns water splash particles and raises Hygiene (+4) & Energy (+2).

const Assets := preload("res://scripts/assets.gd")

const GAIN_HYGIENE := 4.0
const GAIN_ENERGY := 2.0

var _face: FaceCanvas
var _particles: CPUParticles2D
var _label: Label
var _splashes := 0

class FaceCanvas:
	extends Control

	const Assets := preload("res://scripts/assets.gd")

	signal splash_tapped

	var splashes := 0
	var _last_ms := 0
	var _mirror_tex: Texture2D
	var _face_tex: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		_mirror_tex = Assets.tex("ui_mirror_frame_256x256.png")
		_face_tex = Assets.tex("char_player_face_closeup_128x128.png")

	func _gui_input(event: InputEvent) -> void:
		var hit := false
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			hit = true
		elif event is InputEventScreenTouch and event.pressed:
			hit = true
		if not hit:
			return
		var now := Time.get_ticks_msec()
		if now - _last_ms < 80:
			return
		_last_ms = now
		splash_tapped.emit()

	func _draw() -> void:
		if _mirror_tex != null:
			draw_texture_rect(_mirror_tex, Rect2(Vector2.ZERO, size), false)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.62, 0.72, 0.80))
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.38, 0.43, 0.50), false, 10.0)
		var fsize := minf(size.x, size.y) * 0.52
		var frect := Rect2(Vector2.ZERO, Vector2(fsize, fsize))
		frect.position = (size - frect.size) * 0.5
		if _face_tex != null:
			draw_texture_rect(_face_tex, frect, false)
		else:
			draw_rect(frect, Color8(236, 188, 152))
			draw_rect(Rect2(frect.position + Vector2(-4.0, -10.0), Vector2(frect.size.x + 8.0, 16.0)), Color8(74, 52, 40))
			draw_rect(Rect2(frect.position + Vector2(frect.size.x * 0.22, frect.size.y * 0.42), Vector2(18.0, 7.0)), Color8(40, 40, 46))
			draw_rect(Rect2(frect.position + Vector2(frect.size.x * 0.62, frect.size.y * 0.42), Vector2(18.0, 7.0)), Color8(40, 40, 46))
			draw_arc(frect.position + Vector2(frect.size.x * 0.5, frect.size.y * 0.72), 14.0, 0.4, PI - 0.4, 16, Color8(150, 90, 80), 3.0)
		# residual water droplets that accumulate with each splash
		var inner := Rect2(Vector2(20.0, 20.0), size - Vector2(40.0, 40.0))
		var iw := int(inner.size.x - 20.0)
		var ih := int(inner.size.y - 30.0)
		for i in mini(splashes, 12):
			var px := inner.position.x + 10.0 + float((i * 41) % maxi(iw, 1))
			var py := inner.position.y + 16.0 + float((i * 67) % maxi(ih, 1))
			draw_circle(Vector2(px, py), 3.0 + float(i % 3), Color(0.62, 0.82, 1.0, 0.8))

func _panel_size() -> Vector2:
	return Vector2(560.0, 0.0)

func _build_content() -> void:
	add_title("Sink")
	add_note("Tap your reflection to splash water!\nHygiene +4, Energy +2 per splash.")
	add_spacer(6.0)
	var holder := HBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(holder)
	_face = FaceCanvas.new()
	_face.custom_minimum_size = Vector2(260.0, 260.0)
	holder.add_child(_face)
	_particles = CPUParticles2D.new()
	_particles.one_shot = true
	_particles.explosiveness = 1.0
	_particles.amount = 24
	_particles.lifetime = 0.55
	_particles.direction = Vector2(0.0, -1.0)
	_particles.spread = 75.0
	_particles.gravity = Vector2(0.0, 520.0)
	_particles.initial_velocity_min = 150.0
	_particles.initial_velocity_max = 260.0
	_particles.scale_amount_min = 0.35
	_particles.scale_amount_max = 0.7
	_particles.emitting = false
	var splash_tex: Texture2D = Assets.tex("ui_water_splash_32x32.png")
	if splash_tex != null:
		_particles.texture = splash_tex
	else:
		_particles.color = Color(0.65, 0.85, 1.0)
	_particles.position = Vector2(130.0, 130.0)
	_face.add_child(_particles)
	_face.splash_tapped.connect(_on_splash)
	add_spacer(6.0)
	_label = add_note("")
	_update_label()
	add_spacer(6.0)
	add_exit_button("Exit")

func _on_splash() -> void:
	_splashes += 1
	_face.splashes = _splashes
	_face.queue_redraw()
	_particles.restart()
	WorldState.add_meter("hygiene", GAIN_HYGIENE)
	WorldState.add_meter("energy", GAIN_ENERGY)
	_update_label()

func _update_label() -> void:
	_label.text = "Splashes: %d    Hygiene: %d    Energy: %d" % [_splashes, int(WorldState.get_meter("hygiene")), int(WorldState.get_meter("energy"))]
