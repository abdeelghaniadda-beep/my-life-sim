extends "res://scripts/ui/overlay_base.gd"
## Shower mini-game: tap/rub the dirty zones on the 2D body silhouette.
## Soap bubbles burst on every scrub (+4 Hygiene); finishing all zones sets
## Hygiene to 100.

const Assets := preload("res://scripts/assets.gd")
const BodyCanvas := preload("res://scripts/ui/body_canvas.gd")

var _body
var _bubbles: CPUParticles2D
var _status: Label

func _panel_size() -> Vector2:
	return Vector2(520.0, 0.0)

func _build_content() -> void:
	add_title("Shower")
	add_note("Tap the dirty spots to scrub them off with soap bubbles!")
	add_spacer(4.0)
	var holder := HBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(holder)
	_body = BodyCanvas.new()
	_body.custom_minimum_size = Vector2(240.0, 380.0)
	holder.add_child(_body)
	_bubbles = CPUParticles2D.new()
	_bubbles.one_shot = true
	_bubbles.explosiveness = 1.0
	_bubbles.amount = 18
	_bubbles.lifetime = 0.7
	_bubbles.direction = Vector2(0.0, -1.0)
	_bubbles.spread = 85.0
	_bubbles.gravity = Vector2(0.0, -80.0)
	_bubbles.initial_velocity_min = 50.0
	_bubbles.initial_velocity_max = 130.0
	_bubbles.scale_amount_min = 0.4
	_bubbles.scale_amount_max = 0.9
	_bubbles.emitting = false
	var bubble_tex: Texture2D = Assets.tex("ui_soap_bubble_24x24.png")
	if bubble_tex != null:
		_bubbles.texture = bubble_tex
	else:
		_bubbles.color = Color(0.75, 0.90, 1.0, 0.9)
	_body.add_child(_bubbles)
	_body.zone_scrubbed.connect(_on_zone_scrubbed)
	add_spacer(4.0)
	_status = add_note("")
	_update_status()
	add_spacer(4.0)
	add_exit_button("Exit")

func _on_zone_scrubbed(zone_id: String, zone_pos: Vector2) -> void:
	if int(_body.dirt.get(zone_id, 0)) <= 0:
		return
	_body.dirt[zone_id] = int(_body.dirt[zone_id]) - 1
	_body.queue_redraw()
	_bubbles.position = zone_pos
	_bubbles.restart()
	WorldState.add_meter("hygiene", 4.0)
	if _body.total_dirt() == 0:
		WorldState.set_meter("hygiene", 100.0)
	_update_status()

func _update_status() -> void:
	var left: int = _body.total_dirt()
	if left == 0:
		_status.text = "Squeaky clean! Hygiene: 100"
	else:
		_status.text = "Dirt spots left: %d    Hygiene: %d" % [left, int(WorldState.get_meter("hygiene"))]
