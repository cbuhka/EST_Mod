extends Node
# EST Mod 1.0 для European Seafreight Tycoon 0.1.3. F1 открывает и закрывает панель.
const VER := "1.0"
var win: Window
var status: Label
var info: Label
var amount: LineEdit
var f1_down := false
var t := 0.0
var t_info := 0.0
var speed := 1.0
var inf_fuel := false
var no_wear := false
var crew_ok := false
var no_stress := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -1000
	print("[EstMod] v", VER, " loaded. F1 = menu")
	_build.call_deferred()

func m(n: String) -> Node:
	var g = get_node_or_null("/root/Global")
	if g == null or not g.has_method("get_manager"):
		return null
	var r = g.get_manager(n, true)
	return r if is_instance_valid(r) else null

func in_game() -> bool:
	var g = m("GameManager")
	return g != null and bool(g.get("is_main_game_running")) and m("FinanceManager") != null

func say(s: String) -> void:
	print("[EstMod] ", s)
	if status:
		status.text = s

func ready_or_say() -> bool:
	if in_game():
		return true
	say("Сначала загрузите или начните игру.")
	return false

# ---------- действия ----------
func add_money(x: float) -> void:
	if not ready_or_say(): return
	var f = m("FinanceManager")
	f.set_balance(f.get_balance() + x, "est_mod")
	say("Счёт фирмы: %s" % fmt(f.get_balance()))

func add_private(x: float) -> void:
	if not ready_or_say(): return
	var f = m("FinanceManager")
	f.add_private_money(x)
	say("Личный счёт: %s" % fmt(f.private_balance))

func add_custom() -> void:
	var s := amount.text.replace(" ", "").replace(",", ".")
	if not s.is_valid_float() or absf(s.to_float()) > 1e12:
		say("Введите число, например 250000 (можно с минусом).")
		return
	add_money(s.to_float())

func max_rep() -> void:
	if not ready_or_say(): return
	var r = m("ReputationManager")
	r.boost_all_company_reputations(float(r.max_value))
	say("Репутация: %d, у всех компаний тоже." % int(r.get_reputation()))

func ships() -> Array:
	var s = m("ShipManager")
	return s.ships.values() if s != null else []

func refuel_all() -> void:
	if not ready_or_say(): return
	_fill()
	say("Заправлено кораблей: %d" % ships().size())

func _fill() -> void:
	for v in ships():
		if v is Dictionary:
			v["fuel_level"] = float(v.get("fuel_capacity_t", 100.0))
			v["emergency_fuel_cost_acc"] = 0.0

func _free_refuel_stops() -> void:
	var o = m("OrderManager")
	if o == null: return
	for tr_ in o.trips.values():
		if not (tr_ is Dictionary): continue
		for seg in tr_.get("segments", []):
			if seg is Dictionary and str(seg.get("kind", "")) == "REFUEL":
				for k in ["cost", "refuel_cost"]:
					if seg.has(k): seg[k] = 0.0

func repair_all() -> void:
	if not ready_or_say(): return
	var s = m("ShipManager")
	var n := 0
	for id in s.ships:
		var v = s.ships[id]
		if not (v is Dictionary): continue
		if str(v.get("status", "")) in ["broken", "fully_broken", "repairing"]:
			v["status"] = "free"
			v["repair_progress_minutes"] = 0.0
			v["repair_target_percent"] = 0.0
		v["condition"] = 100.0
		s.emit_signal("ship_updated", str(id))
		n += 1
	say("Отремонтировано кораблей: %d" % n)

func crew_fix() -> void:
	var d = m("DriverManager")
	if d == null: return
	for x in d.drivers:
		x["fatigue"] = 100.0
		x["motivation"] = 100.0

func crew_rest() -> void:
	if not ready_or_say(): return
	crew_fix()
	var d = m("DriverManager")
	d.emit_signal("drivers_changed")
	say("Экипаж отдохнул: %d чел." % d.drivers.size())

func crew_xp() -> void:
	if not ready_or_say(): return
	var d = m("DriverManager")
	for x in d.drivers.duplicate():
		d.add_xp(x.get("id"), 5000.0)
	say("Опыт +5000: %d чел." % d.drivers.size())

func set_speed(x: float) -> void:
	speed = x
	_apply_speed()
	say("Скорость времени: x%d" % int(x))

func _apply_speed() -> void:
	var tm = m("TimeManager")
	if tm == null: return
	var base: float = 60.0 / maxf(0.001, float(tm.real_seconds_per_sim_minute_normal))
	tm._sim_seconds_per_real_second_normal = base * speed

# ---------- цикл ----------
func _process(dt: float) -> void:
	var k := Input.is_physical_key_pressed(KEY_F1)
	if k and not f1_down and win:
		toggle()
	f1_down = k
	t += dt
	if t < 0.1: return
	t_info += t
	t = 0.0
	if win and win.visible and t_info > 0.5:
		t_info = 0.0
		_refresh()
	if not in_game(): return
	_apply_speed()
	if inf_fuel:
		_fill()
		_free_refuel_stops()
	if no_wear:
		for v in ships():
			if v is Dictionary and not (str(v.get("status", "")) in ["broken", "fully_broken", "repairing"]):
				v["condition"] = 100.0
	if crew_ok: crew_fix()
	if no_stress:
		var h = m("HomeManager")
		if h != null: h.ceo_stress = 0.0

func _refresh() -> void:
	if not in_game():
		info.text = "Игра не загружена"
		return
	info.text = "Фирма: %s   Личный: %s\nРепутация: %d   Кораблей: %d   Экипаж: %d" % [
		fmt(m("FinanceManager").get_balance()), fmt(m("FinanceManager").private_balance),
		int(m("ReputationManager").get_reputation()), ships().size(), m("DriverManager").drivers.size()]

func fmt(x: float) -> String:
	var s := str(int(absf(x)))
	var r := ""
	while s.length() > 3:
		r = " " + s.right(3) + r
		s = s.left(-3)
	return ("-" if x < 0 else "") + s + r + " €"

func toggle() -> void:
	if win.visible:
		win.hide()
	else:
		win.popup_centered()
		_refresh()

# ---------- окно ----------
func _btn(p: Node, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	p.add_child(b)

func _chk(p: Node, text: String, cb: Callable) -> void:
	var c := Button.new()
	c.toggle_mode = true
	c.text = "ВЫКЛ   " + text
	c.alignment = HORIZONTAL_ALIGNMENT_LEFT
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(func(on: bool):
		cb.call(on)
		c.text = ("ВКЛ     " if on else "ВЫКЛ   ") + text)
	p.add_child(c)

func _box(col: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = col
	b.set_corner_radius_all(4)
	b.set_content_margin_all(6)
	return b

func _row(p: Node, title: String) -> HBoxContainer:
	var l := Label.new()
	l.text = title
	p.add_child(l)
	var h := HBoxContainer.new()
	p.add_child(h)
	return h

func _build() -> void:
	win = Window.new()
	win.name = "EstModWindow"
	win.title = "EST Mod %s  (F1)" % VER
	win.visible = false
	win.always_on_top = true
	win.unresizable = true
	win.size = Vector2i(560, 640)
	win.close_requested.connect(win.hide)
	add_child(win)
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.12, 0.17)
	bg.add_theme_stylebox_override("panel", sb)
	win.add_child(bg)
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	for s in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + s, 14)
	win.add_child(mc)
	var th := Theme.new()
	th.default_font_size = 16
	th.set_color("font_color", "Label", Color(0.92, 0.95, 1.0))
	th.set_color("font_color", "Button", Color(0.92, 0.95, 1.0))
	th.set_stylebox("normal", "Button", _box(Color(0.20, 0.28, 0.40)))
	th.set_stylebox("hover", "Button", _box(Color(0.27, 0.38, 0.54)))
	th.set_stylebox("pressed", "Button", _box(Color(0.13, 0.50, 0.33)))
	th.set_stylebox("hover_pressed", "Button", _box(Color(0.16, 0.58, 0.39)))
	th.set_stylebox("normal", "LineEdit", _box(Color(0.03, 0.05, 0.08)))
	mc.theme = th
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	mc.add_child(v)
	info = Label.new()
	v.add_child(info)
	var h := _row(v, "Деньги фирмы")
	_btn(h, "+100 тыс.", add_money.bind(1e5))
	_btn(h, "+1 млн", add_money.bind(1e6))
	_btn(h, "+10 млн", add_money.bind(1e7))
	h = HBoxContainer.new()
	v.add_child(h)
	amount = LineEdit.new()
	amount.placeholder_text = "своя сумма"
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount.text_submitted.connect(func(_s): add_custom())
	h.add_child(amount)
	_btn(h, "Добавить", add_custom)
	_btn(h, "Личный счёт +100 тыс.", add_private.bind(1e5))
	h = _row(v, "Флот")
	_btn(h, "Заправить всех", refuel_all)
	_btn(h, "Починить всех", repair_all)
	_chk(v, "Бесконечное топливо", func(on): inf_fuel = on)
	_chk(v, "Корабли не изнашиваются", func(on): no_wear = on)
	h = _row(v, "Экипаж и репутация")
	_btn(h, "Отдых", crew_rest)
	_btn(h, "Опыт +5000", crew_xp)
	_btn(h, "Репутация макс.", max_rep)
	_chk(v, "Экипаж не устаёт и всегда доволен", func(on): crew_ok = on)
	_chk(v, "Директор без стресса", func(on): no_stress = on)
	h = _row(v, "Скорость времени")
	for x in [1.0, 2.0, 5.0, 10.0]:
		_btn(h, "x%d" % int(x), set_speed.bind(x))
	status = Label.new()
	status.text = "Готов."
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status)
