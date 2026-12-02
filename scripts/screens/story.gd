extends Screen
## HISTORIA: animated presentation of the pickle family, plot summary and goal.


func _ready() -> void:
	add_child(Ui.background("bg_kitchen", 0.6))
	var col := scroll_column(620)
	col.add_child(Ui.ribbon("LA FAMILIA DEL FRASCO", 18))

	var cards := Ui.hbox(8)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(cards)
	var i := 0
	for kind in ["young", "adult", "grandpa"]:
		var info: Dictionary = Content.CHARACTERS[kind]
		var p := Ui.panel()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.custom_minimum_size.x = 150
		cards.add_child(p)
		var v := Ui.vbox(2)
		p.add_child(v)
		var anim: String = ["run", "celebrate", "idle"][i]
		v.add_child(Ui.sprite_box(Art.pickle_frames(kind), anim, 2.5, Vector2(60, 76)))
		v.add_child(Ui.body(info.name, 15, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(Ui.body("%s · Nivel %d" % [info.role, info.level], 11, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(Ui.body(info.desc, 11, HORIZONTAL_ALIGNMENT_CENTER))
		var ab := Ui.body("Habilidad: " + info.ability, 11, HORIZONTAL_ALIGNMENT_CENTER)
		ab.add_theme_color_override("font_color", Color("2f7d32"))
		v.add_child(ab)
		# Cards pop in one after another.
		p.modulate.a = 0.0
		var tw := p.create_tween()
		tw.tween_interval(0.2 + i * 0.2)
		tw.tween_property(p, "modulate:a", 1.0, 0.3)
		i += 1

	var sp := Ui.panel()
	col.add_child(sp)
	var sv := Ui.vbox(8)
	sp.add_child(sv)
	sv.add_child(Ui.body("La historia", 15))
	for line in Content.STORY:
		sv.add_child(Ui.body(line, 12))
	var goal := Ui.body("Objetivo: " + Content.OBJECTIVE, 12)
	goal.add_theme_color_override("font_color", Color("8e2a22"))
	sv.add_child(goal)

	var back := Ui.button("VOLVER", on_back, 190, "back")
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(back)
	back.call_deferred("grab_focus")
