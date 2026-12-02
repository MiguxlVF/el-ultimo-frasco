extends Cutscene
## Opening cinematic: a family with a tight budget buys an affordable jar of
## pickles; at night the pickle family wakes up and plans the escape.
## Tone: respectful, no mockery; the difficulty is the prices, not the people.


func _ready() -> void:
	next_screen = "lesson"
	Audio.play_music("intro")
	super()


func _frames(kind: String, mood: String, bag: bool = false) -> Array:
	return [Art.human(kind, 0, mood, bag), Art.human(kind, 1, mood, bag)]


func run() -> void:
	# 0. The city at dusk.
	var city := bg("bg_street")
	city.scale = Vector2(1.2, 1.2)
	city.position = Vector2(182, 96)
	drift(city, Vector2(150, 90), 1.02, 7.0)
	particles("twinkle", Rect2(0, 30, 320, 90), 24)
	await fade(0.0, 1.2)
	await say("En una ciudad cualquiera, millones de familias hacen cuentas cada semana para llenar la mesa.")
	if _done: return

	# 1. The supermarket.
	await fade(1.0, 0.4)
	clear()
	var market := bg("bg_market")
	market.scale = Vector2(1.12, 1.12)
	drift(market, Vector2(160, 90), 1.0, 6.0)
	var dad := actor(Art.human("dad"), Vector2(-30, 160))
	var cart := actor(Art.tex("cart"), Vector2(-4, 160))
	var mom := actor(Art.human("mom"), Vector2(-60, 160))
	var girl := actor(Art.human("girl"), Vector2(-84, 160))
	walk(dad, _frames("dad", "calm"), 120, 2.6)
	create_tween().tween_property(cart, "position:x", 146.0, 2.6)
	walk(mom, _frames("mom", "calm"), 92, 2.6)
	walk(girl, _frames("girl", "calm"), 68, 2.6)
	await fade(0.0, 0.5)
	await say("Ana, Luis y su hija Sofía hacen las compras de la semana.")
	await say("Vamos a ver qué nos alcanza esta vez.", "ANA", Art.human_portrait("mom"))
	if _done: return

	# 2. The receipt: the budget does not reach.
	await fade(1.0, 0.3)
	clear()
	bg("bg_market").modulate = Color(0.55, 0.55, 0.62)
	actor(Art.human("mom", 0, "worried"), Vector2(58, 170), 2.0)
	actor(Art.human("dad", 0, "worried"), Vector2(268, 170), 2.0)
	var paper := ColorRect.new()
	paper.color = Color("fbf7ee")
	paper.position = Vector2(104, 16)
	paper.size = Vector2(112, 132)
	stage.add_child(paper)
	var head := text("PRESUPUESTO: $20", Vector2(110, 20), 9, Color("2f7d32"))
	head.add_theme_constant_override("outline_size", 0)
	var items := [["Arroz", 3], ["Leche", 5], ["Fruta", 8], ["Carne", 18]]
	var rows: Array[Label] = []
	var total := 0
	var total_label := text("TOTAL: $0", Vector2(110, 124), 11, Color("8e2a22"))
	total_label.add_theme_constant_override("outline_size", 0)
	await fade(0.0, 0.3)
	for i in items.size():
		var row := text("%s ........ $%d" % items[i], Vector2(112, 40 + i * 18), 10, Color("3a2a1e"))
		row.add_theme_constant_override("outline_size", 0)
		rows.append(row)
		total += items[i][1]
		total_label.text = "TOTAL: $%d" % total
		Audio.sfx("ui_move")
		await wait(0.35)
	await say("Dejemos la carne y la fruta para otra semana.", "LUIS", Art.human_portrait("dad", "worried"))
	for i in [3, 2, 1]:
		rows[i].modulate = Color(1, 1, 1, 0.25)
		total -= items[i][1]
		total_label.text = "TOTAL: $%d" % total
		Audio.sfx("ui_back")
		await wait(0.3)
	await say("No es falta de ganas ni de esfuerzo: es que el dinero no llega para todo.")
	if _done: return

	# 3. The sale bin.
	await fade(1.0, 0.3)
	clear()
	var m2 := bg("bg_market")
	m2.scale = Vector2(1.3, 1.3)
	m2.position = Vector2(120, 80)
	var bin := ColorRect.new()
	bin.color = Color("e8b33a")
	bin.position = Vector2(178, 120)
	bin.size = Vector2(70, 40)
	stage.add_child(bin)
	var stripe := ColorRect.new()
	stripe.color = Color("d94a3a")
	stripe.position = Vector2(178, 126)
	stripe.size = Vector2(70, 4)
	stage.add_child(stripe)
	var tag := text("OFERTA $2", Vector2(180, 66), 12, Color("d94a3a"))
	var jar := sprite(Art.tex("jar"), Vector2(212, 112))
	particles("sparkle", Rect2(196, 92, 32, 40), 10)
	actor(Art.human("mom", 0, "smile"), Vector2(80, 162))
	actor(Art.human("dad", 0, "smile"), Vector2(108, 162))
	var g := actor(Art.human("girl", 0, "smile"), Vector2(150, 162))
	await fade(0.0, 0.3)
	var hop := tag.create_tween().set_loops(4) # bound to the tag: dies with the shot
	hop.tween_property(tag, "position:y", 62.0, 0.2)
	hop.tween_property(tag, "position:y", 66.0, 0.2)
	await say("¡Mamá, mira! Un frasco de pepinillos en oferta.", "SOFÍA", Art.human_portrait("girl", "smile"))
	await say("Es poco, pero acompaña el arroz. Nos lo llevamos.", "ANA", Art.human_portrait("mom", "smile"))
	create_tween().tween_property(jar, "position", g.position + Vector2(10, -30), 0.6)
	await wait(0.6)
	if _done: return

	# 4. Walking home at night.
	await fade(1.0, 0.3)
	clear()
	bg("bg_street")
	tint(Color(0.05, 0.05, 0.25, 0.35))
	var lamp := sprite(Art.tex("glow"), Vector2(251, 70), 1.6)
	lamp.modulate = Color(1.0, 0.8, 0.45, 0.7)
	particles("fireflies", Rect2(0, 60, 320, 80), 10)
	var m := actor(Art.human("mom"), Vector2(-20, 168))
	var d := actor(Art.human("dad", 0, "calm", true), Vector2(-42, 168))
	var gl := actor(Art.human("girl"), Vector2(-62, 168))
	walk(m, _frames("mom", "calm"), 360, 6.5)
	walk(d, _frames("dad", "calm", true), 338, 6.5)
	walk(gl, _frames("girl", "calm"), 318, 6.5)
	await fade(0.0, 0.5)
	await say("Vuelven a casa con una bolsa liviana… y la esperanza de que la próxima semana sea mejor.")
	await wait(1.0)
	if _done: return

	# 5. The kitchen at home.
	await fade(1.0, 0.3)
	clear()
	bg("bg_home")
	var glow := sprite(Art.tex("glow"), Vector2(220, 34), 2.6)
	glow.modulate = Color(1.0, 0.8, 0.45, 0.45)
	var pulse := glow.create_tween().set_loops() # bound to the glow, or it loops on a freed sprite
	pulse.tween_property(glow, "modulate:a", 0.3, 1.2)
	pulse.tween_property(glow, "modulate:a", 0.45, 1.2)
	var dad3 := actor(Art.human("dad", 0, "calm", true), Vector2(186, 150))
	var mom3 := actor(Art.human("mom"), Vector2(150, 150))
	var jar2 := sprite(Art.tex("jar"), Vector2(200, 100), 0.6)
	await fade(0.0, 0.4)
	create_tween().tween_property(jar2, "position", Vector2(236, 76), 0.8).set_trans(Tween.TRANS_QUAD)
	await wait(0.9)
	Audio.sfx("land")
	await say("Mañana lo abrimos para la cena.", "ANA", Art.human_portrait("mom"))
	walk(dad3, _frames("dad", "calm"), -30, 2.5)
	walk(mom3, _frames("mom", "calm"), -40, 2.5)
	await say("El frasco queda en la cocina, junto a casi nada más. Esa noche, cuando todos duermen…")
	var night := tint(Color(0.04, 0.05, 0.2, 0.0))
	create_tween().tween_property(night, "color:a", 0.6, 1.2)
	await wait(1.3)
	if _done: return

	# 6. Inside the jar: the pickle family wakes up.
	await fade(1.0, 0.4)
	clear()
	Audio.play_music("lesson")
	tint(Color("141a38"))
	var beam := sprite(Art.tex("glow"), Vector2(70, 40), 4.0)
	beam.modulate = Color(0.6, 0.7, 1.0, 0.35)
	var big := sprite(Art.tex("jar"), Vector2(160, 92), 3.6)
	big.modulate = Color(0.75, 0.8, 1.0)
	particles("bubbles", Rect2(110, 70, 100, 80), 14)
	var kids := {}
	var xs := {"adult": 126.0, "young": 160.0, "grandpa": 194.0}
	for kind in ["adult", "young", "grandpa"]:
		var s := pickle(kind, Vector2(xs[kind], 140), 1.6)
		s.stop()
		s.frame = 3 # eyes closed
		kids[kind] = s
	await fade(0.0, 0.6)
	await wait(0.6)
	for kind in ["grandpa", "adult", "young"]:
		kids[kind].play("idle")
		Audio.sfx("pop", 1.0 + randf() * 0.3)
		await wait(0.35)
	await say("Psst… ¿están despiertos? Escuché a la familia: mañana abrirán el frasco.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	await _present("grandpa", kids)
	await say("Tenemos que salir de aquí. Cruzando la cocina se llega a la ventana.", "PEPE", Art.portrait("adult"))
	await _present("adult", kids)
	await say("¡Yo voy primero! ¡Soy el más rápido!", "PEPÍN", Art.portrait("young"))
	await _present("young", kids)
	await say("Ve, Pepín. Tu padre irá detrás. Y yo… iré a mi ritmo. Pero antes, escuchen una lección.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	finish()


## Character presentation: zoom in plus a ribbon with name, role and ability.
func _present(kind: String, kids: Dictionary) -> void:
	if _done:
		return
	var info: Dictionary = Content.CHARACTERS[kind]
	var s: AnimatedSprite2D = kids[kind]
	s.play("celebrate")
	Audio.sfx("checkpoint")
	create_tween().tween_property(s, "scale", Vector2(2.4, 2.4), 0.25).set_trans(Tween.TRANS_BACK)
	var card := Node2D.new()
	stage.add_child(card)
	var ribbon := NinePatchRect.new()
	ribbon.texture = Art.tex("ui_ribbon")
	ribbon.patch_margin_left = 8
	ribbon.patch_margin_right = 8
	ribbon.patch_margin_top = 5
	ribbon.patch_margin_bottom = 5
	ribbon.size = Vector2(112, 18)
	card.add_child(ribbon)
	var name_l := Label.new()
	name_l.text = info.name
	name_l.size = Vector2(112, 18)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 9)
	name_l.add_theme_constant_override("outline_size", 2)
	card.add_child(name_l)
	var sub := Label.new()
	sub.text = "%s\n%s" % [info.role, info.ability]
	sub.position = Vector2(4, 20)
	sub.size = Vector2(112, 30)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 7)
	sub.add_theme_color_override("font_color", Color("ffe08a"))
	sub.add_theme_constant_override("outline_size", 2)
	card.add_child(sub)
	card.position = Vector2(-130, 16)
	create_tween().tween_property(card, "position:x", 6.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wait(2.4)
	if is_instance_valid(card):
		create_tween().tween_property(card, "position:x", -130.0, 0.25)
	if is_instance_valid(s):
		s.play("idle")
		create_tween().tween_property(s, "scale", Vector2(1.6, 1.6), 0.2)
	await wait(0.25)
	if is_instance_valid(card):
		card.queue_free()
