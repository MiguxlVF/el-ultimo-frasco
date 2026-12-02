class_name Hud
extends CanvasLayer
## In-level interface: character, lives, collectibles, escape track, jar timer,
## small tip toasts, the fact card (a compact recipe card shown while the
## character stops to read), pause and game-over panels. All anchored, so it
## adapts to any screen size.

signal resume
signal restart
signal quit_to_menu

const DARK := Color("3a2a1e")
const LEAF := Color("2f7d32")

## Space kept free at the bottom (touch buttons live there on phones).
var bottom_offset := 8.0

var _root: Control
var _hearts: HBoxContainer
var _seeds: Label
var _cards: Label
var _track: EscapeTrack
var _time_label: Label
var _time_bar: ProgressBar
var _tip: PanelContainer
var _tip_title: Label
var _tip_text: Label
var _tip_queue: Array = []
var _tip_busy := false
var _hint: PanelContainer
var _hint_label: Label
var _banner: Label
var _modal: Control
var _pause_cb: Callable

# Fact card state.
var _fact: PanelContainer
var _fact_kind: Label
var _fact_title: Label
var _fact_text: Label
var _fact_source: Label
var _fact_bar: ProgressBar
var _fact_hint: Label
var _reading := false
var _read_t := 0.0
var _read_total := 1.0
var _read_done: Callable


func build(character: String) -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var top := Ui.margin(5)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(top)
	var bar := Ui.hbox(6)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(bar)

	# Left plaque: portrait, name and lives.
	var left := _plaque()
	bar.add_child(left)
	var who := Ui.hbox(4)
	left.add_child(who)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _style("ui_btn", 4, 2))
	frame.add_child(Ui.texture_rect(Art.portrait(character), 1.6))
	who.add_child(frame)
	var nv := Ui.vbox(0)
	who.add_child(nv)
	nv.add_child(Ui.pixel(Ui.label(Content.CHARACTERS[character].name, 15, Ui.GREEN, HORIZONTAL_ALIGNMENT_LEFT), 15))
	_hearts = Ui.hbox(1)
	nv.add_child(_hearts)

	# Center plaque: escape track and the jar timer.
	var mid := _plaque()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(mid)
	var mv := Ui.vbox(1)
	mid.add_child(mv)
	_track = EscapeTrack.new()
	_track.portrait = Art.portrait(character)
	_track.custom_minimum_size = Vector2(80, 20)
	mv.add_child(_track)
	var trow := Ui.hbox(4)
	mv.add_child(trow)
	_time_label = Ui.pixel(Ui.label("", 10, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT), 10)
	trow.add_child(_time_label)
	_time_bar = ProgressBar.new()
	_time_bar.show_percentage = false
	_time_bar.custom_minimum_size = Vector2(30, 5)
	_time_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_time_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_time_bar.max_value = 1.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("e8b33a")
	_time_bar.add_theme_stylebox_override("fill", fill)
	trow.add_child(_time_bar)

	# Right plaque: counters and pause.
	var right := _plaque()
	bar.add_child(right)
	var rr := Ui.hbox(3)
	right.add_child(rr)
	rr.add_child(Ui.texture_rect(Art.tex("ui_seed"), 1.5))
	_seeds = Ui.pixel(Ui.label("0", 15), 15)
	rr.add_child(_seeds)
	rr.add_child(Ui.texture_rect(Art.tex("ui_card"), 1.1))
	_cards = Ui.pixel(Ui.label("0", 15), 15)
	rr.add_child(_cards)
	var pause := Button.new()
	pause.text = "II"
	pause.focus_mode = Control.FOCUS_NONE
	pause.custom_minimum_size = Vector2(30, 26)
	pause.add_theme_font_size_override("font_size", 12)
	pause.pressed.connect(_ask_pause)
	rr.add_child(pause)

	_build_tip()
	_build_fact()

	# Interaction hint on a small plaque near the bottom.
	_hint = _plaque()
	_hint_label = Ui.pixel(Ui.label("", 10, Ui.GOLD), 10)
	_hint.add_child(_hint_label)
	_root.add_child(_hint)
	_hint.visible = false

	_banner = Ui.pixel(Ui.label("", 30, Ui.GOLD), 30)
	_root.add_child(_banner)
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.modulate.a = 0.0


func _style(key: String, margin: int, content: int) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = Art.tex(key)
	if key == "ui_card_panel":
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.set_texture_margin_all(margin)
	sb.set_content_margin_all(content)
	return sb


func _plaque() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _style("ui_plaque", 4, 5))
	return p


func set_pause_callback(cb: Callable) -> void:
	_pause_cb = cb


func _ask_pause() -> void:
	if _pause_cb.is_valid() and not _reading:
		_pause_cb.call()


func _unhandled_input(event: InputEvent) -> void:
	if _reading:
		var tap: bool = (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed)
		if tap or event.is_action_pressed("jump") or event.is_action_pressed("action") or event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			if _read_t >= _min_read():
				_close_fact()
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_ask_pause()


func _process(delta: float) -> void:
	if not _reading:
		return
	_read_t += delta
	_fact_bar.value = _read_t / _read_total
	if _read_t >= _min_read():
		_fact_hint.text = "Toca para seguir" if Game.use_touch() else "SALTAR o clic para seguir"
	if _read_t >= _read_total:
		_close_fact()


# --- Counters --------------------------------------------------------------------

func set_hp(hp: int, max_hp: int) -> void:
	var before := _hearts.get_child_count()
	for c in _hearts.get_children():
		c.queue_free()
	for i in max_hp:
		var h := Ui.texture_rect(Art.tex("ui_heart" if i < hp else "ui_heart_empty"), 1.2)
		_hearts.add_child(h)
		if i == hp and before > 0:
			# The heart just lost pops and shakes.
			h.pivot_offset = h.custom_minimum_size / 2.0
			h.scale = Vector2(1.6, 1.6)
			h.create_tween().tween_property(h, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)


func set_counts(seeds: int, seeds_total: int, cards: int, cards_total: int) -> void:
	_seeds.text = "%d/%d" % [seeds, seeds_total]
	_cards.text = "%d/%d" % [cards, cards_total]
	for l in [_seeds, _cards]:
		l.pivot_offset = l.size / 2.0
		var tw: Tween = l.create_tween()
		tw.tween_property(l, "scale", Vector2(1.3, 1.3), 0.06)
		tw.tween_property(l, "scale", Vector2.ONE, 0.12)


func set_progress(ratio: float) -> void:
	_track.ratio = ratio


func set_time(left: float, total: float) -> void:
	var s := maxi(0, ceili(left))
	_time_label.text = "Abren el frasco en %d:%02d" % [s / 60, s % 60]
	_time_bar.value = left / total
	_time_label.add_theme_color_override("font_color", Color("f08a6a") if left < 30.0 else Color.WHITE)


func set_hint(text: String) -> void:
	_hint_label.text = text
	_hint.visible = text != ""
	if _hint.visible:
		_hint.reset_size()
		var vp := _root.size
		_hint.position = Vector2((vp.x - _hint.size.x) / 2.0, vp.y - _hint.size.y - bottom_offset - 6.0)


## Floating message in the middle of the screen.
func banner(text: String) -> void:
	_banner.text = text
	_banner.pivot_offset = _banner.size / 2.0
	var tw := create_tween()
	_banner.scale = Vector2(0.6, 0.6)
	tw.tween_property(_banner, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(_banner, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(1.2)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.4)


# --- Small tips (non-blocking, top-left) -------------------------------------------

func _build_tip() -> void:
	_tip = PanelContainer.new()
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.add_theme_stylebox_override("panel", _style("ui_toast", 8, 9))
	_root.add_child(_tip)
	var tv := Ui.vbox(1)
	_tip.add_child(tv)
	var th := Ui.hbox(4)
	tv.add_child(th)
	th.add_child(Ui.texture_rect(Art.tex("ic_star"), 1.0))
	_tip_title = Ui.pixel(Ui.label("", 10, Ui.GOLD, HORIZONTAL_ALIGNMENT_LEFT), 10)
	th.add_child(_tip_title)
	_tip_text = Ui.label("", 10, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_tip_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(_tip_text)
	_tip.visible = false


## Short gameplay tip; queued so tips never overlap.
func toast(title: String, text: String) -> void:
	_tip_queue.append([title, text])
	if not _tip_busy:
		_next_tip()


func _next_tip() -> void:
	if _tip_queue.is_empty():
		_tip_busy = false
		return
	_tip_busy = true
	var t: Array = _tip_queue.pop_front()
	_tip_title.text = t[0]
	_tip_text.text = t[1]
	var w := minf(230.0, _root.size.x * 0.42)
	_tip_text.custom_minimum_size.x = w - 14.0
	_tip.custom_minimum_size.x = w
	_tip.position = Vector2(-w - 40.0, 52)
	await _fit(_tip, w)
	var shown := Vector2(6, 52)
	_tip.position = shown - Vector2(w + 20.0, 0)
	var tw := create_tween()
	tw.tween_property(_tip, "position", shown, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.5 + t[1].length() * 0.04)
	tw.tween_property(_tip, "position:x", -w - 20.0, 0.3)
	tw.tween_callback(func() -> void:
		_tip.visible = false
		_next_tip())


# --- Fact card: the character stops and reads ----------------------------------------

func _build_fact() -> void:
	_fact = PanelContainer.new()
	_fact.add_theme_stylebox_override("panel", _style("ui_card_panel", 8, 0))
	var sb: StyleBoxTexture = _fact.get_theme_stylebox("panel")
	sb.content_margin_top = 12
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_bottom = 8
	_root.add_child(_fact)
	var v := Ui.vbox(3)
	_fact.add_child(v)
	var head := Ui.hbox(6)
	v.add_child(head)
	head.add_child(Ui.texture_rect(Art.tex("ui_card"), 1.6))
	var hv := Ui.vbox(0)
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hv)
	_fact_kind = Ui.ink("", 10)
	_fact_kind.add_theme_color_override("font_color", Color("a0663a"))
	hv.add_child(_fact_kind)
	_fact_title = Ui.body("", 13)
	_fact_title.add_theme_color_override("font_color", LEAF)
	hv.add_child(_fact_title)
	_fact_text = Ui.body("", 10)
	v.add_child(_fact_text)
	_fact_source = Ui.body("", 9)
	_fact_source.add_theme_color_override("font_color", Color("7a5a3a"))
	v.add_child(_fact_source)
	var brow := Ui.hbox(6)
	v.add_child(brow)
	_fact_bar = ProgressBar.new()
	_fact_bar.show_percentage = false
	_fact_bar.max_value = 1.0
	_fact_bar.custom_minimum_size = Vector2(40, 4)
	_fact_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fact_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(_fact_bar)
	_fact_hint = Ui.body("", 9)
	_fact_hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	_fact_hint.custom_minimum_size.x = 0
	brow.add_child(_fact_hint)
	_fact.gui_input.connect(func(e: InputEvent) -> void:
		if _reading and e is InputEventMouseButton and e.pressed and _read_t >= _min_read():
			_close_fact())
	_fact.visible = false


func _min_read() -> float:
	return minf(2.0, _read_total)


## Shows a compact recipe card under the top bar. Reading time grows with the
## text; it can be skipped after 2 s. `on_done` runs when the card closes.
func show_fact(fact: Dictionary, kind: String, on_done: Callable) -> void:
	_fact_kind.text = kind
	_fact_title.text = fact.title
	_fact_text.text = fact.text
	_fact_source.text = "Fuente: " + fact.source
	_fact_hint.text = "Leyendo..."
	_read_total = clampf(fact.text.length() / 14.0, 4.0, 12.0)
	_read_t = 0.0
	_read_done = on_done
	_reading = true
	var w := minf(262.0, _root.size.x * 0.45) # top-right: the reading character stays visible in the middle
	for l in [_fact_title, _fact_text, _fact_source]:
		l.custom_minimum_size.x = w - 60.0 if l == _fact_title else w - 22.0
	_fact.modulate.a = 0.0
	_tip.modulate.a = 0.0 # keep the screen clean while reading
	_fact.scale = Vector2.ONE
	await _fit(_fact, w)
	_fact.position = Vector2(_root.size.x - _fact.size.x - 6.0, 50.0)
	_fact.pivot_offset = Vector2(_fact.size.x, 0)
	_fact.scale = Vector2(0.4, 0.4)
	_fact_text.visible_ratio = 0.0
	var tw := create_tween()
	tw.tween_property(_fact, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_fact, "modulate:a", 1.0, 0.15)
	tw.tween_property(_fact_text, "visible_ratio", 1.0, fact.text.length() * 0.012)


func _close_fact() -> void:
	if not _reading:
		return
	_reading = false
	Audio.sfx("ui_move")
	var tw := create_tween()
	tw.tween_property(_fact, "scale", Vector2(0.6, 0.6), 0.15)
	tw.parallel().tween_property(_fact, "modulate:a", 0.0, 0.15)
	tw.tween_callback(func() -> void:
		_fact.visible = false
		_tip.modulate.a = 1.0)
	# Small delay so the key that closed the card does not also make the player jump.
	tw.tween_interval(0.1)
	tw.tween_callback(_read_done)


# --- Modal panels (pause / game over) ------------------------------------------------

func _open_modal(title: String, build_body: Callable, buttons: Array) -> void:
	close_modal()
	_modal = Control.new()
	_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_modal)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.04, 0.1, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal.add_child(center)
	var p := PanelContainer.new()
	var sb := _style("ui_card_panel", 8, 12)
	sb.content_margin_top = 16
	p.add_theme_stylebox_override("panel", sb)
	center.add_child(p)
	var v := Ui.vbox(6)
	v.custom_minimum_size.x = minf(320.0, _root.size.x - 40.0)
	p.add_child(v)
	var tl := Ui.body(title, 18, HORIZONTAL_ALIGNMENT_CENTER)
	tl.add_theme_color_override("font_color", LEAF)
	v.add_child(tl)
	build_body.call(v)
	var row := Ui.hbox(6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for b in buttons:
		row.add_child(Ui.button(b[0], b[1], 96))
	(row.get_child(0) as Button).call_deferred("grab_focus")
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.8, 0.8)
	p.create_tween().tween_property(p, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


func close_modal() -> void:
	if _modal:
		_modal.queue_free()
		_modal = null


func show_pause(facts: Array) -> void:
	var body := func(v: VBoxContainer) -> void:
		v.add_child(Ui.body("Datos encontrados en este nivel: %d" % facts.size(), 12, HORIZONTAL_ALIGNMENT_CENTER))
		for id in facts:
			v.add_child(Ui.body("- " + Content.FACTS[id].title, 11, HORIZONTAL_ALIGNMENT_CENTER))
	_open_modal("PAUSA", body, [["SEGUIR", resume.emit], ["REINICIAR", restart.emit], ["MENÚ", quit_to_menu.emit]])


func show_game_over(reason: String, character: String) -> void:
	var body := func(v: VBoxContainer) -> void:
		v.add_child(Ui.sprite_box(Art.pickle_frames(character), "hurt", 2.5, Vector2(60, 70)))
		v.add_child(Ui.body(reason, 12, HORIZONTAL_ALIGNMENT_CENTER))
	_open_modal("¡OH, NO!", body, [["REINTENTAR", restart.emit], ["MENÚ", quit_to_menu.emit]])


## Wooden rail from the jar to the window, with the character's face moving along.
class EscapeTrack extends Control:
	var ratio := 0.0:
		set(v):
			ratio = v
			queue_redraw()
	var portrait: Texture2D

	func _draw() -> void:
		var y := size.y / 2.0
		var x0 := 16.0
		var x1 := size.x - 16.0
		draw_rect(Rect2(x0, y - 2, x1 - x0, 4), Color("3a2418"))
		draw_rect(Rect2(x0, y - 2, (x1 - x0) * ratio, 4), Color("b8e05a"))
		for i in 9:
			draw_rect(Rect2(lerpf(x0, x1, i / 8.0) - 0.5, y - 3, 1, 6), Color(1, 1, 1, 0.25))
		var jar := Art.tex("jar")
		draw_texture_rect(jar, Rect2(0, y - 9, 14, 18), false)
		var ex := Art.tex("exit")
		draw_texture_rect(ex, Rect2(size.x - 14, y - 9, 14, 18), false)
		if portrait:
			draw_texture_rect(portrait, Rect2(lerpf(x0, x1, ratio) - 8, y - 9, 16, 16), false)


## Sizes a panel that holds wrapped text: give it the width, let the labels
## wrap for one frame, then shrink it to the real height. Without this the
## labels measure themselves at zero width and the panel fills the screen.
func _fit(panel: Control, w: float) -> void:
	panel.custom_minimum_size.x = w
	panel.size = Vector2(w, 0)
	panel.visible = true
	for i in 4: # labels settle their wrapped height over a couple of layout passes
		await get_tree().process_frame
		panel.reset_size()
