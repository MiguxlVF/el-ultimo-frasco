extends Screen
## "La lección del abuelo": animated slides about the pickle (water, energy,
## vitamins, sodium) and why a varied diet matters. Leads into level 1.

var _i := 0
var _visual: LessonVisual
var _title: Label
var _text: Label
var _dots: Label
var _next: Button
var _prev: Button


func _ready() -> void:
	Audio.play_music("lesson")
	add_child(Ui.background("bg_kitchen", 0.55))
	var col := scroll_column(640)
	col.add_child(Ui.ribbon("LA LECCIÓN DEL ABUELO PEPÓN", 16))

	var row := Ui.hbox(10)
	col.add_child(row)
	var teacher := Ui.sprite_box(Art.pickle_frames("grandpa"), "interact", 3.0, Vector2(80, 100))
	teacher.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(teacher)
	var p := Ui.panel()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(p)
	var pv := Ui.hbox(10)
	p.add_child(pv)
	_visual = LessonVisual.new()
	_visual.custom_minimum_size = Vector2(190, 150)
	pv.add_child(_visual)
	var tv := Ui.vbox(6)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_child(tv)
	_title = Ui.body("", 17)
	_title.add_theme_color_override("font_color", Color("2f7d32"))
	tv.add_child(_title)
	_text = Ui.body("", 13)
	tv.add_child(_text)

	var nav := Ui.hbox(10)
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(nav)
	_prev = Ui.button("< ANTERIOR", func() -> void: _show(_i - 1), 140)
	nav.add_child(_prev)
	_dots = Ui.label("", 16, Ui.GOLD)
	nav.add_child(_dots)
	_next = Ui.button("SIGUIENTE >", _on_next, 160)
	nav.add_child(_next)
	var note := Ui.label(Content.LESSON_NOTE, 10, Color(1, 1, 1, 0.8))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(note)
	_show(0)
	_next.call_deferred("grab_focus")


func _on_next() -> void:
	if _i < Content.LESSON.size() - 1:
		_show(_i + 1)
	else:
		Game.goto("level", {"level": 1})


func _show(i: int) -> void:
	_i = clampi(i, 0, Content.LESSON.size() - 1)
	var slide: Dictionary = Content.LESSON[_i]
	_title.text = slide.title
	_text.text = slide.text
	_text.visible_ratio = 0.0
	create_tween().tween_property(_text, "visible_ratio", 1.0, slide.text.length() * 0.012)
	_visual.show_slide(slide.visual)
	_prev.disabled = _i == 0
	_next.text = "¡A JUGAR!" if _i == Content.LESSON.size() - 1 else "SIGUIENTE >"
	_dots.text = "%d / %d" % [_i + 1, Content.LESSON.size()]

func on_back() -> void:
	Audio.sfx("ui_back")
	if _i > 0:
		_show(_i - 1)
	else:
		Game.goto("menu")


## Animated drawing for each slide; `t` grows from 0 to 1 when a slide opens.
class LessonVisual extends Control:
	var kind := "jar"
	var t := 0.0
	var _time := 0.0

	func show_slide(k: String) -> void:
		kind = k
		t = 0.0
		create_tween().tween_property(self, "t", 1.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _txt(s: String, pos: Vector2, fsize: int, col: Color, width: float = -1, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
		var f := ThemeDB.fallback_font
		if width > 0:
			draw_string(f, pos - Vector2(width / 2.0, 0), s, align, width, fsize, col)
		else:
			draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)

	func _draw() -> void:
		var c := size / 2.0
		var ink := Color("3a2a1e")
		match kind:
			"jar":
				var jar := Art.tex("jar")
				draw_texture_rect(jar, Rect2(c + Vector2(-70, -66), jar.get_size() * 2.8), false)
				var p := Art.pickle_pose("young", "celebrate", int(_time * 4) % 2)
				draw_texture_rect(p, Rect2(c + Vector2(22, -40 - sin(_time * 4) * 3), p.get_size() * 2.8), false)
			"water":
				var r := Rect2(c + Vector2(-40, -60), Vector2(80, 110))
				var level := r.size.y * 0.95 * t
				draw_rect(Rect2(r.position + Vector2(0, r.size.y - level), Vector2(r.size.x, level)), Color("5aaee8"))
				var wave := sin(_time * 3) * 2
				draw_rect(Rect2(r.position + Vector2(0, r.size.y - level - 2 + wave), Vector2(r.size.x, 3)), Color("9ad7f0"))
				draw_rect(r, Color("1b1a2e"), false, 3.0)
				_txt("%d %% agua" % roundi(95 * t), c + Vector2(0, 70), 16, ink, 180)
			"energy":
				var foods := [["Pepinillo", 15.0, Color("6abf3b")], ["Arroz cocido", 130.0, Color("e9d8b4")], ["Pan blanco", 265.0, Color("c98d55")]]
				for k in foods.size():
					var y := c.y - 48 + k * 40
					var w: float = 150.0 * foods[k][1] / 265.0 * t
					draw_rect(Rect2(c.x - 75, y + 12, 150, 14), Color(0, 0, 0, 0.12))
					draw_rect(Rect2(c.x - 75, y + 12, maxf(w, 3.0), 14), foods[k][2])
					draw_rect(Rect2(c.x - 75, y + 12, maxf(w, 3.0), 14), Color("1b1a2e"), false, 1.0)
					_txt("%s: %d kcal" % [foods[k][0], roundi(foods[k][1] * t)], Vector2(c.x - 75, y + 8), 12, ink)
				_txt("Energía por cada 100 g", c + Vector2(0, 74), 11, ink, 190)
			"vitamins":
				var items := [["Vit. K", Color("2f7d32")], ["Potasio", Color("3f6fc4")], ["Vit. C", Color("f28b30")]]
				for k in items.size():
					var pos := c + Vector2(-60 + k * 60, sin(_time * 3 + k) * 5)
					var rad := 26.0 * minf(1.0, t * 1.5 - k * 0.2)
					if rad > 1:
						draw_circle(pos, rad, items[k][1])
						draw_circle(pos, rad, Color("1b1a2e"), false, 2.0)
						_txt(items[k][0], pos + Vector2(0, 5), 12, Color.WHITE, 60)
			"salt":
				var bar := Rect2(c + Vector2(-80, -10), Vector2(160, 22))
				draw_rect(bar, Color(0, 0, 0, 0.12))
				draw_rect(Rect2(bar.position, Vector2(bar.size.x * 0.4 * t, bar.size.y)), Color("d94a3a"))
				draw_rect(bar, Color("1b1a2e"), false, 2.0)
				_txt("100 g de pepinillos: unos %d mg de sodio" % roundi(800 * t), c + Vector2(0, -26), 12, ink, 190)
				_txt("Máximo diario (OMS): 2000 mg", c + Vector2(0, 34), 11, ink, 190)
				var shaker := Art.tex("salt")
				draw_texture_rect(shaker, Rect2(c + Vector2(-14, -80 + sin(_time * 5) * 3), shaker.get_size() * 2.4), false)
			"plate":
				var groups := [["Verduras", Color("2f7d32")], ["Frutas", Color("d94a3a")], ["Cereales", Color("e8b33a")], ["Legumbres", Color("8a5530")], ["Proteínas", Color("6b3a6e")]]
				var rad := 56.0
				draw_circle(c, rad + 6, Color("fbf7ee"))
				for k in groups.size():
					var a0 := TAU * k / groups.size() - PI / 2
					var a1 := a0 + TAU / groups.size() * t
					var pts := PackedVector2Array([c])
					for s in 12:
						pts.append(c + Vector2.from_angle(lerpf(a0, a1, s / 11.0)) * rad)
					if t > 0.05:
						draw_colored_polygon(pts, groups[k][1])
					var mid := c + Vector2.from_angle(a0 + TAU / groups.size() / 2) * (rad + 22)
					_txt(groups[k][0], mid + Vector2(0, 4), 10, ink, 70)
				draw_circle(c, rad + 6, Color("1b1a2e"), false, 2.0)
