extends Screen
## Main menu: animated title, the pickle family on their jar, the story path
## (one chapter after the other, never a level picker) and the menu buttons.

const CHAPTERS := [
	["young", "PEPÍN", "El desafío de la cocina"],
	["adult", "PEPE", "La prueba de resistencia"],
	["grandpa", "ABUELO", "El último viaje"],
]

var _pointer: AnimatedSprite2D
var _new_armed := false


func _ready() -> void:
	Audio.play_music("menu")
	Audio.set_ambience(false)
	add_child(Ui.background("bg_kitchen", 0.5))
	for key in ["food_tomato", "food_carrot", "food_bread", "food_beans", "ui_seed"]:
		add_child(_floating_food(key))

	var m := Ui.margin(10)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(m)
	var row := Ui.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	m.add_child(row)

	# Left: title sign, subtitle and the family on their jar.
	var left := Ui.vbox(4)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	left.add_child(_title())
	left.add_child(Ui.ribbon("Aventura entre sabores", 13))
	var show := _jar_showcase()
	show.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(show)
	var foot := Ui.label("Gratis y educativo · ODS 2: Hambre Cero", 10, Color(1, 1, 1, 0.8))
	Ui.pixel(foot, 10)
	left.add_child(foot)

	# Right: the recipe card with the story path and the buttons.
	var card := Ui.panel()
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size.x = 250
	row.add_child(card)
	var v := Ui.vbox(5)
	card.add_child(v)
	v.add_child(Ui.ink("Tu historia", 13, Color("a0663a"), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_story_path())

	var n: int = Game.progress.unlocked
	var play_text := "JUGAR"
	if n >= 2 and n <= Game.LAST_LEVEL:
		play_text = "CONTINUAR"
	elif n > Game.LAST_LEVEL:
		play_text = "JUGAR DE NUEVO"
	var play := Ui.button(play_text, Game.continue_story, 230, "play")
	play.add_theme_font_size_override("font_size", 20)
	play.custom_minimum_size.y = 34
	v.add_child(play)
	_watch(play)
	var small := Ui.hbox(6)
	if n >= 2 and n <= Game.LAST_LEVEL:
		var fresh := Ui.button("NUEVA PARTIDA", func() -> void: pass, 112, "new")
		fresh.add_theme_font_size_override("font_size", 10)
		fresh.custom_minimum_size.y = 24
		# Starting over forgets the chapter reached, so it asks for a second press.
		fresh.pressed.connect(func() -> void:
			if _new_armed:
				Game.new_game()
				return
			_new_armed = true
			fresh.text = "¿SEGURO?"
			get_tree().create_timer(3.0).timeout.connect(func() -> void:
				if is_instance_valid(fresh):
					_new_armed = false
					fresh.text = "NUEVA PARTIDA"))
		fresh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		small.add_child(fresh)
		_watch(fresh)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	v.add_child(grid)
	for item in [["ODS 2", "ods2", "leaf"], ["HISTORIA", "story", "book"], ["AJUSTES", "settings", "gear"], ["CRÉDITOS", "credits", "star"]]:
		var screen: String = item[1]
		var b := _tile(item[0], item[2], func() -> void: Game.goto(screen))
		grid.add_child(b)
		_watch(b)
	v.add_child(small)
	if not Game.is_mobile() and not OS.has_feature("web"):
		var quit := Ui.button("SALIR", func() -> void: get_tree().quit(), 80, "exit")
		quit.add_theme_font_size_override("font_size", 10)
		quit.custom_minimum_size.y = 24
		quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		small.add_child(quit)
		_watch(quit)

	# Staggered entrance of everything in the card.
	var i := 0
	for c in v.get_children():
		c.modulate.a = 0.0
		var tw := c.create_tween()
		tw.tween_interval(0.2 + i * 0.06)
		tw.tween_property(c, "modulate:a", 1.0, 0.25)
		i += 1
	play.call_deferred("grab_focus")


func on_back() -> void:
	if Game.is_mobile():
		get_tree().quit() # Android back on the main menu closes the app


func _title() -> Control:
	var title := RichTextLabel.new()
	title.bbcode_enabled = true
	title.fit_content = true
	title.scroll_active = false
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_override("normal_font", PixelFont.get_font())
	title.add_theme_font_size_override("normal_font_size", 30)
	title.add_theme_constant_override("outline_size", 0)
	title.add_theme_color_override("default_color", Color("b8e05a"))
	title.text = "[center][wave amp=30 freq=3]EL ÚLTIMO
FRASCO[/wave][/center]" # two lines: big, and room for the card
	var box := CenterContainer.new()
	var plaque := PanelContainer.new()
	var psb := StyleBoxTexture.new()
	psb.texture = Art.tex("ui_plaque")
	psb.set_texture_margin_all(4)
	psb.content_margin_left = 18
	psb.content_margin_right = 18
	psb.content_margin_top = 2
	psb.content_margin_bottom = 4
	plaque.add_theme_stylebox_override("panel", psb)
	plaque.custom_minimum_size.x = 230
	box.add_child(plaque)
	plaque.add_child(title)
	# The sign swings in from above.
	plaque.position.y = -60
	plaque.modulate.a = 0.0
	var tw := plaque.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(plaque, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(plaque, "position:y", 0.0, 0.5)
	return box


## Three chapters in a row: done ones get a leaf, the current one glows.
func _story_path() -> Control:
	var n: int = Game.progress.unlocked
	var h := Ui.hbox(0)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in CHAPTERS.size():
		var level := i + 1
		var state := "done" if level < n else ("now" if level == n else "locked")
		if i > 0:
			var dots := Ui.ink("· · ·", 12, Color("3a8f8a") if state != "locked" else Color("c9b48a"))
			dots.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			dots.custom_minimum_size.y = 34
			dots.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			h.add_child(dots)
		var v := Ui.vbox(1)
		h.add_child(v)
		var frame := PanelContainer.new()
		var sb := StyleBoxTexture.new()
		sb.texture = Art.tex("ui_btn_hover" if state == "now" else "ui_btn")
		sb.set_texture_margin_all(4)
		sb.set_content_margin_all(3)
		frame.add_theme_stylebox_override("panel", sb)
		frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var face := Ui.texture_rect(Art.portrait(CHAPTERS[i][0]), 1.6)
		frame.add_child(face)
		if state == "locked":
			frame.modulate = Color(0.35, 0.35, 0.4)
		elif state == "now":
			frame.resized.connect(func() -> void: frame.pivot_offset = frame.size / 2.0)
			var tw := frame.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			tw.tween_property(frame, "scale", Vector2(1.08, 1.08), 0.6)
			tw.tween_property(frame, "scale", Vector2.ONE, 0.6)
		v.add_child(frame)
		var who := Ui.ink(CHAPTERS[i][1] if state != "locked" else "???", 12, Color("2f7d32") if state != "locked" else Color("a08a64"), HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(who)
	var out := Ui.vbox(2)
	out.add_child(h)
	var where := "Historia completa: ¡gracias por jugar!" if n > Game.LAST_LEVEL \
		else "Capítulo %d de 3: %s" % [n, CHAPTERS[n - 1][2]]
	out.add_child(Ui.body(where, 11, HORIZONTAL_ALIGNMENT_CENTER))
	return out


## Square menu tile: icon on top, label below.
func _tile(text: String, icon: String, on_press: Callable) -> Button:
	var b := Ui.button(text, on_press, 112, icon)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 20)
	b.add_theme_font_size_override("font_size", 10)
	b.custom_minimum_size.y = 40
	return b


## A little Pepín runs to whichever button has focus.
func _watch(b: Button) -> void:
	if not _pointer:
		_pointer = AnimatedSprite2D.new()
		_pointer.sprite_frames = Art.pickle_frames("young")
		_pointer.play("idle")
		_pointer.offset.y = -Art.FH / 2.0
		_pointer.scale = Vector2(1.3, 1.3)
		_pointer.z_index = 5
		_pointer.position = Vector2(-40, -40)
		add_child(_pointer)
	var point := func() -> void:
		var target := b.global_position + Vector2(-14, b.size.y - 2)
		_pointer.flip_h = false
		_pointer.play("run")
		var pt := _pointer.create_tween()
		pt.tween_property(_pointer, "global_position", target, 0.18)
		pt.tween_callback(func() -> void: _pointer.play("idle"))
	b.focus_entered.connect(point)
	b.mouse_entered.connect(point)


func _jar_showcase() -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(170, 150)
	var shadow := Sprite2D.new()
	shadow.texture = Art.tex("glow")
	shadow.modulate = Color(1.0, 0.85, 0.5, 0.35)
	shadow.scale = Vector2(3, 3)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	shadow.material = mat
	box.add_child(shadow)
	var jar := Sprite2D.new()
	jar.texture = Art.tex("jar")
	jar.scale = Vector2(2.6, 2.6)
	box.add_child(jar)
	var pickles: Array[AnimatedSprite2D] = []
	for i in 3:
		var kind: String = ["adult", "young", "grandpa"][i]
		var s := AnimatedSprite2D.new()
		s.sprite_frames = Art.pickle_frames(kind)
		s.scale = Vector2(2, 2)
		s.play("idle")
		s.frame = i
		if i == 2:
			s.flip_h = true
			Art.attach_umbrella(s)
		box.add_child(s)
		pickles.append(s)
	var place := func() -> void:
		var c := box.size / 2.0 + Vector2(0, 30)
		jar.position = c
		shadow.position = c
		for i in 3:
			pickles[i].position = c + Vector2(-40 + i * 40, -78 + (4 if i == 1 else 0))
	box.resized.connect(place)
	# The young one hops now and then; the grandpa opens his umbrella.
	var hop := create_tween().set_loops()
	hop.tween_interval(1.6)
	hop.tween_callback(func() -> void: pickles[1].play("celebrate"))
	hop.tween_property(pickles[1], "offset:y", -6.0, 0.15)
	hop.tween_property(pickles[1], "offset:y", 0.0, 0.15)
	hop.tween_interval(0.8)
	hop.tween_callback(func() -> void:
		pickles[1].play("idle")
		pickles[2].play("glide"))
	hop.tween_interval(1.4)
	hop.tween_callback(func() -> void: pickles[2].play("idle"))
	return box


func _floating_food(key: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = Art.tex(key)
	p.amount = 5
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(360, 10)
	p.position = Vector2(320, 380)
	p.direction = Vector2(0, -1)
	p.spread = 15.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 45.0
	p.angular_velocity_min = -40.0
	p.angular_velocity_max = 40.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color = Color(1, 1, 1, 0.5)
	resized.connect(func() -> void: p.position = Vector2(size.x / 2.0, size.y + 20))
	return p
