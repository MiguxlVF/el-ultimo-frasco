extends Screen
## The end of the story: the final message, what the player learned and the way
## to the SDG 2 page.

var _a: Dictionary


func setup(args: Dictionary) -> void:
	_a = args


func _ready() -> void:
	Audio.play_music("finale")
	add_child(Ui.background("bg_night", 0.35))
	var col := scroll_column(560)
	col.add_child(Ui.ribbon("UNA DECISIÓN QUE CAMBIA UNA FAMILIA", 15))

	var p := Ui.panel()
	col.add_child(p)
	var v := Ui.vbox(8)
	p.add_child(v)
	var row := Ui.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for kind in ["young", "adult", "grandpa"]:
		row.add_child(Ui.sprite_box(Art.pickle_frames(kind), "celebrate" if kind != "grandpa" else "idle", 2.0, Vector2(48, 58)))
	# The final message, word for word, revealed slowly.
	var msg := Ui.body("«%s»." % Content.FINAL_MESSAGE, 15, HORIZONTAL_ALIGNMENT_CENTER)
	msg.add_theme_color_override("font_color", Color("2f5a2a"))
	msg.visible_ratio = 0.0
	v.add_child(msg)
	create_tween().tween_property(msg, "visible_ratio", 1.0, Content.FINAL_MESSAGE.length() * 0.035).set_delay(0.6)

	var found: int = Game.progress.facts.size()
	v.add_child(Ui.body("Tu recetario guarda %d datos sobre la alimentación y el hambre. Puedes repasarlos en CONOCE EL ODS 2." % found, 12, HORIZONTAL_ALIGNMENT_CENTER))

	var buttons := Ui.hbox(8)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(buttons)
	var ods := Ui.button("CONOCE EL ODS 2", func() -> void: Game.goto("ods2"), 190, "leaf")
	buttons.add_child(ods)
	buttons.add_child(Ui.button("CRÉDITOS", func() -> void: Game.goto("credits"), 130, "star"))
	buttons.add_child(Ui.button("MENÚ", func() -> void: Game.goto("menu"), 96))
	ods.call_deferred("grab_focus")


func on_back() -> void:
	Game.goto("menu")
