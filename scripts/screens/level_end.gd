extends Screen
## End of a level: celebration, results, a rating and the way to the next chapter.

const OUTRO := {
	1: ["Pepín salta por la ventana entreabierta y aterriza sano y salvo en la maceta del alféizar.",
		"Desde allí mira hacia la cocina: ahora le toca a su papá cruzar entre los electrodomésticos."],
	2: ["Pepe cruza fogones, tostadoras y neveras, y aterriza junto a su hijo.",
		"Padre e hijo siguen hacia el huerto del patio. En el frasco, el abuelo todavía tiene un último viaje por delante."],
}
const NEXT := {1: "Capítulo 2: Pepe, la prueba de resistencia", 2: "Capítulo 3: el Abuelo Pepón y el último viaje"}

var _a: Dictionary


func setup(args: Dictionary) -> void:
	_a = args


func _ready() -> void:
	var level: int = _a.get("level", 1)
	var character: String = LevelData.LEVELS[level].character
	Audio.play_music("menu")
	add_child(Ui.background("bg_street", 0.35))
	var col := scroll_column(540)
	col.add_child(Ui.ribbon("¡NIVEL %d COMPLETADO!" % level, 20))

	var p := Ui.panel()
	col.add_child(p)
	var row := Ui.hbox(12)
	p.add_child(row)
	row.add_child(Ui.sprite_box(Art.pickle_frames(character), "celebrate", 3.0, Vector2(80, 96)))
	var v := Ui.vbox(4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	for line in OUTRO.get(level, []):
		v.add_child(Ui.body(line, 12))

	# Results with a three-star rating: escape, half the seeds, every fact card.
	var seeds: int = _a.get("seeds", 0)
	var seeds_total: int = maxi(1, _a.get("seeds_total", 1))
	var cards: int = _a.get("cards", 0)
	var cards_total: int = maxi(1, _a.get("cards_total", 1))
	var stars := 1 + int(seeds * 2 >= seeds_total) + int(cards >= cards_total)
	var sr := Ui.hbox(4)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(sr)
	for i in 3:
		var st := Ui.texture_rect(Art.tex("ic_star"), 2.0)
		st.modulate = Color.WHITE if i < stars else Color(0.3, 0.25, 0.25, 0.6)
		st.pivot_offset = st.custom_minimum_size / 2.0
		st.scale = Vector2.ZERO
		var tw := st.create_tween()
		tw.tween_interval(0.4 + i * 0.25)
		tw.tween_property(st, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
		if i < stars:
			tw.tween_callback(Audio.sfx.bind("seed", 1.0 + i * 0.2))
		sr.add_child(st)
	var t: int = _a.get("time", 0)
	v.add_child(Ui.body("Semillas: %d de %d" % [seeds, seeds_total], 13))
	v.add_child(Ui.body("Tarjetas de datos: %d de %d" % [cards, cards_total], 13))
	v.add_child(Ui.body("Tiempo: %d:%02d" % [t / 60, t % 60], 13))
	col.add_child(Ui.heading("Sigue: " + NEXT.get(level, ""), 10, Ui.GOLD))

	# The story goes on in order: the only way forward is the next chapter.
	var buttons := Ui.hbox(8)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(buttons)
	var next := Ui.button("CONTINUAR LA HISTORIA", func() -> void: Game.goto("chapter", {"level": level + 1}), 230, "play")
	buttons.add_child(next)
	buttons.add_child(Ui.button("REPETIR NIVEL", func() -> void: Game.goto("level", {"level": level}), 150))
	buttons.add_child(Ui.button("MENÚ", func() -> void: Game.goto("menu"), 96))
	next.call_deferred("grab_focus")
	Audio.sfx("win")
