extends Node
## WorldState - the single source of truth for the whole game (GDD section 2).
## Every scene/perspective (side-view apartment, future top-down city) reads
## and writes game state only through this autoload.

signal meter_changed(meter: String, value: float)
signal money_changed
signal clock_changed
signal fridge_changed
signal intro_goal_changed

const DAY_NAMES: Array[String] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
const MONTH_NAMES: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const MONTH_DAYS: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

## Real-time pacing: one real second equals one in-game minute.
const REAL_SECONDS_PER_GAME_MINUTE := 1.0

## Passive stat drain per in-game minute (tunable in one place).
const DECAY_PER_GAME_MINUTE := {
	"hunger": 0.15,
	"thirst": 0.20,
	"energy": 0.08,
	"hygiene": 0.05,
	"bladder": 0.25,
}

const START_CASH := 120
const START_CARD := 300

var meters := {
	"hunger": 70.0,
	"thirst": 65.0,
	"energy": 78.0,
	"hygiene": 55.0,
	"bladder": 62.0,
}

var day_index := 0          # 0 -> Monday, Jan 1
var time_minutes := 8 * 60  # 08:00 AM

var cash := START_CASH
var card := START_CARD

var fridge_items: Array = []

var time_paused := false
var intro_goal_active := true

var _tick_accum := 0.0

func _ready() -> void:
	_reset_fridge()

func _process(delta: float) -> void:
	if time_paused:
		return
	_tick_accum += delta
	while _tick_accum >= REAL_SECONDS_PER_GAME_MINUTE:
		_tick_accum -= REAL_SECONDS_PER_GAME_MINUTE
		_advance_one_minute()

func set_time_paused(paused: bool) -> void:
	time_paused = paused

func advance_minutes(count: int) -> void:
	for i in count:
		_advance_one_minute()

func _advance_one_minute() -> void:
	time_minutes += 1
	if time_minutes >= 1440:
		time_minutes -= 1440
		day_index += 1
	for m in DECAY_PER_GAME_MINUTE:
		add_meter(m, -float(DECAY_PER_GAME_MINUTE[m]))
	clock_changed.emit()

# --- Meters -------------------------------------------------------------

func get_meter(meter: String) -> float:
	return float(meters.get(meter, 0.0))

func add_meter(meter: String, amount: float) -> void:
	if not meters.has(meter):
		return
	meters[meter] = clampf(float(meters[meter]) + amount, 0.0, 100.0)
	meter_changed.emit(meter, meters[meter])

func set_meter(meter: String, value: float) -> void:
	if not meters.has(meter):
		return
	meters[meter] = clampf(value, 0.0, 100.0)
	meter_changed.emit(meter, meters[meter])

# --- Money --------------------------------------------------------------

func add_cash(amount: int) -> void:
	cash += amount
	money_changed.emit()

func add_card(amount: int) -> void:
	card += amount
	money_changed.emit()

func spend_cash(amount: int) -> bool:
	if cash < amount:
		return false
	cash -= amount
	money_changed.emit()
	return true

func spend_card(amount: int) -> bool:
	if card < amount:
		return false
	card -= amount
	money_changed.emit()
	return true

# --- Fridge -------------------------------------------------------------

func _reset_fridge() -> void:
	fridge_items = [
		{"id": "water", "name": "Water Bottle", "kind": "drink", "icon": "item_drink_water_32x32.png", "hunger": 0, "thirst": 40, "energy": 0},
		{"id": "apple", "name": "Apple", "kind": "food", "icon": "item_food_apple_32x32.png", "hunger": 15, "thirst": 0, "energy": 0},
		{"id": "sandwich", "name": "Sandwich", "kind": "food", "icon": "item_food_sandwich_32x32.png", "hunger": 30, "thirst": 0, "energy": 0},
		{"id": "leftovers", "name": "Takeout Leftovers", "kind": "food", "icon": "item_food_leftovers_32x32.png", "hunger": 45, "thirst": 0, "energy": 0},
		{"id": "juice", "name": "Juice Carton", "kind": "drink", "icon": "item_drink_juice_32x32.png", "hunger": 0, "thirst": 30, "energy": 10},
	]
	fridge_changed.emit()

func consume_fridge_item(item_id: String) -> bool:
	for i in fridge_items.size():
		var item: Dictionary = fridge_items[i]
		if item["id"] == item_id:
			add_meter("hunger", float(item.get("hunger", 0)))
			add_meter("thirst", float(item.get("thirst", 0)))
			add_meter("energy", float(item.get("energy", 0)))
			fridge_items.remove_at(i)
			fridge_changed.emit()
			return true
	return false

# --- Calendar / clock ---------------------------------------------------

func date_string() -> String:
	return "%s, %s %d" % [DAY_NAMES[day_index % DAY_NAMES.size()], MONTH_NAMES[month_index()], month_day()]

func time_string() -> String:
	var h := int(time_minutes / 60.0)
	var m := time_minutes % 60
	var ampm := "AM" if h < 12 else "PM"
	var h12 := h % 12
	if h12 == 0:
		h12 = 12
	return "%02d:%02d %s" % [h12, m, ampm]

func month_index() -> int:
	var d := day_index
	for i in MONTH_DAYS.size():
		if d < MONTH_DAYS[i]:
			return i
		d -= MONTH_DAYS[i]
	return 0

func month_day() -> int:
	var d := day_index
	for i in MONTH_DAYS.size():
		if d < MONTH_DAYS[i]:
			return d + 1
		d -= MONTH_DAYS[i]
	return 1

# --- Intro goal ---------------------------------------------------------

func complete_intro_goal() -> void:
	if intro_goal_active:
		intro_goal_active = false
		intro_goal_changed.emit()
