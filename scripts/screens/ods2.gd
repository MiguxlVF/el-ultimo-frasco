extends Screen
## CONOCE EL ODS 2: what SDG 2 is, sourced data, targets, a scannable QR and
## a button that opens the official UN page. Also lists the facts collected.

var _back_target := "menu"


func setup(args: Dictionary) -> void:
	_back_target = args.get("back", "menu")


func _ready() -> void:
	Audio.play_music("lesson")
	add_child(Ui.background("bg_market", 0.55))
	var col := scroll_column(620)
	col.add_child(Ui.ribbon("CONOCE EL ODS 2", 20))
	col.add_child(Ui.heading("HAMBRE CERO", 15, Ui.GREEN))

	var intro := Ui.panel()
	col.add_child(intro)
	intro.add_child(Ui.body(Content.ODS2_INTRO, 13))

	col.add_child(Ui.heading("Datos clave", 15, Ui.GOLD))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	col.add_child(grid)
	for id in Content.ODS2_DATA:
		grid.add_child(fact_card(id))

	col.add_child(Ui.heading("Metas principales", 15, Ui.GOLD))
	var tp := Ui.panel()
	col.add_child(tp)
	var tv := Ui.vbox(6)
	tp.add_child(tv)
	for t in Content.ODS2_TARGETS:
		var row := Ui.hbox(8)
		var num := Ui.body(t[0], 13)
		num.custom_minimum_size.x = 44
		num.add_theme_color_override("font_color", Color("2f7d32"))
		row.add_child(num)
		var txt := Ui.body(t[1], 12)
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(txt)
		tv.add_child(row)

	col.add_child(Ui.heading("¿Por qué importa?", 15, Ui.GOLD))
	var wp := Ui.panel()
	col.add_child(wp)
	wp.add_child(Ui.body(Content.ODS2_WHY, 13))

	# QR + official link.
	var lp := Ui.panel()
	col.add_child(lp)
	var lrow := Ui.hbox(14)
	lp.add_child(lrow)
	var qr := Ui.texture_rect(Qr.texture(Content.UN_URL, 1), 3.0)
	lrow.add_child(qr)
	var lv := Ui.vbox(8)
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lrow.add_child(lv)
	lv.add_child(Ui.body("Escanea el código con otro dispositivo o abre la página oficial de Naciones Unidas sobre el ODS 2.", 12))
	var link := Ui.body(Content.UN_URL, 10)
	link.add_theme_color_override("font_color", Color("27407a"))
	lv.add_child(link)
	var open := Ui.button("ABRIR PÁGINA DE LA ONU", func() -> void: OS.shell_open(Content.UN_URL), 220, "leaf")
	open.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lv.add_child(open)

	var found: Array = Game.progress.facts
	col.add_child(Ui.heading("Tu recetario de datos: %d encontrados" % found.size(), 15, Ui.GOLD))
	if found.is_empty():
		col.add_child(Ui.label("Juega para encontrar tarjetas de datos en la cocina.", 12))
	else:
		var fg := GridContainer.new()
		fg.columns = 2
		fg.add_theme_constant_override("h_separation", 8)
		fg.add_theme_constant_override("v_separation", 8)
		col.add_child(fg)
		for id in found:
			if Content.FACTS.has(id):
				fg.add_child(fact_card(id))

	var back := Ui.button("VOLVER", on_back, 190, "back")
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(back)
	back.call_deferred("grab_focus")


func on_back() -> void:
	Audio.sfx("ui_back")
	Game.goto(_back_target)


static func fact_card(id: String) -> PanelContainer:
	var f: Dictionary = Content.FACTS[id]
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	p.add_child(v)
	var title := Label.new()
	title.text = f.title
	title.add_theme_color_override("font_color", Color("2f7d32"))
	title.add_theme_constant_override("outline_size", 0)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	for pair in [[f.text, 12, Color("3a2a1e")], ["Fuente: " + f.source, 10, Color("7a5a3a")]]:
		var l := Label.new()
		l.text = pair[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 100
		l.add_theme_font_size_override("font_size", pair[1])
		l.add_theme_color_override("font_color", pair[2])
		l.add_theme_constant_override("outline_size", 0)
		v.add_child(l)
	return p
