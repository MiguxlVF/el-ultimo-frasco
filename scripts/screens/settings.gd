extends Screen
## Settings: a recipe card with three tabs (sound, screen, controls). Volumes
## are 10-block bars, choices are segmented switches, keys are drawn as keycaps.

const CONTROLS := [
	["Moverse", ["←", "→"], "Cruceta / stick", "Flechas"],
	["Saltar / planear", ["ESPACIO"], "Botón A", "SALTO"],
	["Habilidad / mirar", ["E"], "Botón X", "ACCIÓN"],
	["Pausa", ["ESC"], "Start", "II"],
]
const ABILITIES := [
	["young", "PEPÍN", "Doble salto, rebote en paredes y carrera rápida con ACCIÓN."],
	["adult", "PEPE", "Empuja cajas, embiste paredes agrietadas y golpea el suelo en el aire."],
	["grandpa", "ABUELO", "Planea con el paraguas (mantén SALTO) y observa con ACCIÓN."],
]

var _back_target := "menu"
var _start_tab := 0
var _pages: Array[Control] = []
var _tabs: Array[Button] = []


func setup(args: Dictionary) -> void:
	_back_target = args.get("back", "menu")
	_start_tab = args.get("tab", 0)


func _ready() -> void:
	add_child(Ui.background("bg_kitchen", 0.6))
	var col := scroll_column(520)
	col.add_child(Ui.ribbon("AJUSTES", 20))

	var tabs := Ui.hbox(4)
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(tabs)
	var back := Ui.button("VOLVER", on_back, 96, "back")
	back.add_theme_font_size_override("font_size", 10)
	tabs.add_child(back)
	var p := Ui.panel()
	col.add_child(p)
	var stack := Ui.vbox(0)
	p.add_child(stack)
	for spec in [["SONIDO", "sound", _sound_page()], ["PANTALLA", "screen", _screen_page()], ["CONTROLES", "pad", _controls_page()]]:
		var i := _pages.size()
		var t := Ui.button(spec[0], _show.bind(i), 116, spec[1])
		t.toggle_mode = true
		t.add_theme_font_size_override("font_size", 10)
		tabs.add_child(t)
		_tabs.append(t)
		stack.add_child(spec[2])
		_pages.append(spec[2])
	_show(_start_tab)
	_tabs[_start_tab].call_deferred("grab_focus")


func on_back() -> void:
	Audio.sfx("ui_back")
	Game.goto(_back_target)


func _show(i: int) -> void:
	for k in _pages.size():
		_pages[k].visible = k == i
		_tabs[k].set_pressed_no_signal(k == i)


# --- Pages -------------------------------------------------------------------------

func _sound_page() -> Control:
	var v := Ui.vbox(10)
	for row in [["Volumen general", "master", "sound"], ["Música", "music", "book"], ["Efectos", "sfx", "star"]]:
		var h := Ui.hbox(8)
		v.add_child(h)
		h.add_child(Ui.texture_rect(Art.tex("ic_" + row[2]), 1.5))
		var l := Ui.ink(row[0], 13)
		l.custom_minimum_size.x = 130
		h.add_child(l)
		var bar := VolumeBar.new()
		bar.value = Game.settings[row[1]]
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pct := Ui.ink("%d%%" % roundi(bar.value * 100), 13, Color("2f7d32"), HORIZONTAL_ALIGNMENT_RIGHT)
		pct.custom_minimum_size.x = 40
		var key: String = row[1]
		bar.changed.connect(func(val: float) -> void:
			pct.text = "%d%%" % roundi(val * 100)
			Game.set_setting(key, val)
			Audio.sfx("seed", 0.8 + val * 0.6))
		h.add_child(_step_button("-", bar, -0.1))
		h.add_child(bar)
		h.add_child(_step_button("+", bar, 0.1))
		h.add_child(pct)
	v.add_child(Ui.body("Consejo: si juegas en clase, baja la música y deja los efectos.", 11))
	return v


func _screen_page() -> Control:
	var v := Ui.vbox(10)
	if not Game.is_mobile() and not OS.has_feature("web"):
		v.add_child(Ui.ink("Pantalla completa", 13))
		v.add_child(_segmented([["NO", false], ["SÍ", true]], Game.settings.fullscreen,
			func(val: Variant) -> void: Game.set_setting("fullscreen", val)))
	v.add_child(Ui.ink("Controles táctiles", 13))
	v.add_child(_segmented([["AUTOMÁTICO", "auto"], ["SIEMPRE", "on"], ["NUNCA", "off"]], Game.settings.touch,
		func(val: Variant) -> void: Game.set_setting("touch", val)))
	v.add_child(Ui.body("En automático, los botones en pantalla aparecen solo en teléfonos y tabletas.", 11))
	return v


func _controls_page() -> Control:
	var v := Ui.vbox(6)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 5)
	v.add_child(grid)
	for h in ["", "Teclado", "Mando", "Táctil"]:
		grid.add_child(Ui.ink(h, 12, Color("a0663a")))
	for row in CONTROLS:
		var name_l := Ui.ink(row[0], 13)
		name_l.custom_minimum_size.x = 120
		grid.add_child(name_l)
		var keys := Ui.hbox(3)
		for k in row[1]:
			keys.add_child(_keycap(k))
		grid.add_child(keys)
		grid.add_child(Ui.ink(row[2], 13))
		grid.add_child(_keycap(row[3]))
	# Each pickle uses ACTION its own way: three short columns.
	var row3 := Ui.hbox(10)
	v.add_child(row3)
	for a in ABILITIES:
		var c := Ui.vbox(2)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row3.add_child(c)
		var head := Ui.hbox(4)
		c.add_child(head)
		head.add_child(Ui.texture_rect(Art.portrait(a[0]), 1.25))
		head.add_child(Ui.ink(a[1], 13, Color("2f7d32")))
		var t := Ui.body(a[2], 11)
		t.custom_minimum_size.x = 0
		c.add_child(t)
	return v


# --- Widgets -----------------------------------------------------------------------

func _step_button(text: String, bar: VolumeBar, step: float) -> Button:
	var b := Ui.button(text, func() -> void: bar.set_value_snapped(bar.value + step), 26)
	b.custom_minimum_size.y = 24
	b.add_theme_font_size_override("font_size", 15)
	return b


## Row of toggle buttons; exactly one is pressed.
func _segmented(options: Array, current: Variant, on_pick: Callable) -> Control:
	var h := Ui.hbox(4)
	var group := ButtonGroup.new()
	for o in options:
		var val: Variant = o[1]
		var b := Ui.button(o[0], func() -> void: on_pick.call(val), 100)
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = val == current
		b.add_theme_font_size_override("font_size", 10)
		h.add_child(b)
	return h


func _keycap(text: String) -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("2e2f4a")
	sb.border_color = Color("1b1a2e")
	sb.set_border_width_all(1)
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_child(Ui.heading(text, 10, Color.WHITE))
	return p


## Ten pickle-green blocks. Click or drag to set; left/right when focused.
class VolumeBar extends Control:
	signal changed(value: float)
	var value := 1.0

	func _init() -> void:
		custom_minimum_size = Vector2(110, 16)
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func set_value_snapped(v: float) -> void:
		var snapped_v := clampf(snappedf(v, 0.1), 0.0, 1.0)
		if is_equal_approx(snapped_v, value):
			return
		value = snapped_v
		queue_redraw()
		changed.emit(value)

	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
				or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			set_value_snapped(ceilf(e.position.x / size.x * 10.0) / 10.0)
			accept_event()
		elif e.is_action_pressed("ui_left"):
			set_value_snapped(value - 0.1)
			accept_event()
		elif e.is_action_pressed("ui_right"):
			set_value_snapped(value + 0.1)
			accept_event()

	func _draw() -> void:
		var w := size.x / 10.0
		for i in 10:
			var on := i < roundi(value * 10.0)
			var r := Rect2(i * w + 1, 1, w - 2, size.y - 2)
			draw_rect(r, Color("2f7d32") if on else Color("c9b48a"))
			if on:
				draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color("6abf3b"))
			draw_rect(r, Color("3a2a1e"), false, 1.0)
		if has_focus():
			draw_rect(Rect2(Vector2.ZERO, size), Color("e8b33a"), false, 2.0)
