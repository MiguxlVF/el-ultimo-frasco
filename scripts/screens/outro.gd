extends Cutscene
## Escape cinematic after a level. Level 1: Pepín reaches the window, jumps
## out, lands in the basil pot on the sill and calls his father. Then the
## results screen.


func setup(args: Dictionary) -> void:
	next_screen = "ending" if args.get("level", 1) == 3 else "level_end"
	next_args = args


func _ready() -> void:
	Audio.play_music("finale" if next_args.get("level", 1) == 3 else "lesson")
	super()


func run() -> void:
	match next_args.get("level", 1):
		3:
			await _level_3()
		2:
			await _level_2()
		_:
			await _level_1()
	finish()


func _level_1() -> void:
	# 1. At the kitchen window, seen up close.
	var k := bg("bg_kitchen")
	k.scale = Vector2(2, 2)
	k.position = Vector2(16, 90) # window centre (232, 85) of the picture lands mid-screen
	drift(k, Vector2(10, 92), 2.05, 5.0)
	var sun := sprite(Art.tex("glow"), Vector2(176, 60), 3.0)
	sun.modulate = Color(1.0, 0.85, 0.5, 0.35)
	var pep := pickle("young", Vector2(-20, 138), 2.0, "run")
	await fade(0.0, 0.5)
	var tw := create_tween()
	tw.tween_property(pep, "position:x", 150.0, 1.4)
	await wait(1.4)
	pep.play("idle")
	await wait(0.3)
	pep.flip_h = true
	pep.play("celebrate")
	await say("¡Lo logré! ¡La ventana está abierta!", "PEPÍN", Art.portrait("young"))
	if _done: return
	pep.flip_h = false
	pep.play("jump")
	Audio.sfx("jump")
	tw = create_tween()
	tw.tween_property(pep, "position", Vector2(196, 70), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(pep, "position", Vector2(236, 110), 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(pep, "scale", Vector2(0.8, 0.8), 0.35)
	tw.parallel().tween_property(pep, "modulate:a", 0.0, 0.35)
	await wait(0.75)
	if _done: return

	# 2. Outside: landing in the basil pot.
	await fade(1.0, 0.3)
	clear()
	bg("bg_night")
	particles("twinkle", Rect2(0, 0, 320, 70), 18)
	particles("fireflies", Rect2(20, 90, 280, 70), 8)
	var light := sprite(Art.tex("glow"), Vector2(160, 86), 3.2)
	light.modulate = Color(1.0, 0.8, 0.45, 0.4)
	var pep2 := pickle("young", Vector2(150, -30), 1.6, "fall")
	var pot := sprite(Art.tex("pot"), Vector2(150, 118))
	pot.scale = Vector2(1.4, 1.4)
	await fade(0.0, 0.4)
	tw = create_tween()
	tw.tween_property(pep2, "position:y", 122.0, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await wait(0.4)
	Audio.sfx("land")
	await wait(0.5)
	pep2.play("celebrate")
	tw = create_tween()
	tw.tween_property(pep2, "position:y", 104.0, 0.25).set_trans(Tween.TRANS_BACK)
	particles("sparkle", Rect2(130, 80, 40, 30), 12)
	Audio.sfx("checkpoint")
	await say("Pepín aterriza en la maceta de albahaca del alféizar. ¡Está a salvo!")
	if _done: return

	# 3. Calling his father through the glass.
	var jar := sprite(Art.tex("jar"), Vector2(186, 104), 0.5)
	jar.modulate = Color(1, 1, 1, 0.0)
	var dad := pickle("adult", Vector2(186, 112), 0.6)
	dad.modulate.a = 0.0
	create_tween().tween_property(jar, "modulate:a", 0.9, 0.5)
	create_tween().tween_property(dad, "modulate:a", 1.0, 0.5)
	pep2.flip_h = false
	pep2.play("interact")
	await say("¡Papá! ¡Te espero aquí afuera!", "PEPÍN", Art.portrait("young"))
	dad.play("celebrate")
	await say("¡Allá voy, hijo! Este camino pide fuerza… y no pienso rendirme.", "PEPE", Art.portrait("adult"))
	await title_card("¡NIVEL %d SUPERADO!" % next_args.get("level", 1), "Pepín escapó de la cocina")
	finish()


## Level 2: Pepe lands next to his son and both head for the garden.
func _level_2() -> void:
	bg("bg_night")
	particles("twinkle", Rect2(0, 0, 320, 70), 18)
	particles("fireflies", Rect2(20, 90, 280, 70), 8)
	var light := sprite(Art.tex("glow"), Vector2(160, 86), 3.2)
	light.modulate = Color(1.0, 0.8, 0.45, 0.4)
	var son := pickle("young", Vector2(132, 104), 1.4, "idle")
	var pot := sprite(Art.tex("pot"), Vector2(140, 118))
	pot.scale = Vector2(1.4, 1.4)
	var dad := pickle("adult", Vector2(176, -40), 1.4, "fall")
	await fade(0.0, 0.5)
	await say("Pepín espera en la maceta, mirando la ventana sin parpadear…")
	if _done: return
	Audio.sfx("jump")
	var tw := create_tween()
	tw.tween_property(dad, "position:y", 132.0, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await wait(0.45)
	Audio.sfx("stomp")
	await wait(0.4)
	son.play("celebrate")
	dad.play("celebrate")
	particles("sparkle", Rect2(120, 84, 70, 30), 16)
	Audio.sfx("checkpoint")
	await say("¡Papá! ¡Lo lograste!", "PEPÍN", Art.portrait("young"))
	await say("Te dije que no pensaba rendirme. Ahora vamos al huerto del patio: allí estaremos a salvo.", "PEPE", Art.portrait("adult"))
	son.play("idle")
	dad.play("idle")
	son.flip_h = true
	dad.flip_h = true
	await say("Desde el alféizar miran hacia el frasco. El abuelo todavía está adentro.")
	if _done: return
	son.flip_h = false
	dad.flip_h = false
	son.play("run")
	dad.play("run")
	create_tween().tween_property(son, "position", Vector2(360, 132), 2.2) # along the sill
	create_tween().tween_property(dad, "position", Vector2(340, 132), 2.4)
	await wait(2.2)
	await title_card("¡NIVEL 2 SUPERADO!", "Padre e hijo, juntos otra vez")


func _humans(mood: String) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	# Seated behind the table: only their upper bodies show over it.
	for spec in [["mom", 112, 162], ["girl", 160, 150], ["dad", 208, 162]]:
		out.append(actor(Art.human(spec[0], 0, mood), Vector2(spec[1], spec[2]), 1.4))
	return out


func _table(plate: String) -> void:
	actor(Art.tex("table_big"), Vector2(160, 180))
	for x in [112, 160, 208]:
		sprite(Art.tex(plate), Vector2(x, 138))


## Final cinematic: "Una decisión que cambia una familia". The grandpa's choice
## is told through his reasons (the family spent what little it had on the jar;
## his son and grandson have their lives ahead). The meal is shown, never eaten.
func _level_3() -> void:
	# 1. The family at the table, worried about how little food is left.
	bg("bg_dining")
	_humans("worried")
	_table("plate_empty")
	sprite(Art.tex("beanpot"), Vector2(136, 130))
	await fade(0.0, 0.8)
	await say("Esto es lo que queda hasta el viernes: un poco de arroz y unos frijoles.", "LUIS", Art.human_portrait("dad", "worried"))
	await say("Lo repartimos entre los tres. Yo como menos, no pasa nada.", "ANA", Art.human_portrait("mom", "worried"))
	await say("Mamá, tú también tienes que comer.", "SOFÍA", Art.human_portrait("girl", "worried"))
	if _done: return

	# 2. The grandpa listens from the doorway and understands.
	await fade(1.0, 0.4)
	clear()
	bg("bg_dining")
	var door_light := sprite(Art.tex("glow"), Vector2(286, 100), 2.4)
	door_light.modulate = Color(1.0, 0.85, 0.5, 0.35)
	var abuelo := pickle("grandpa", Vector2(286, 124), 2.0, "observe")
	abuelo.flip_h = true
	await fade(0.0, 0.5)
	await say("Desde la puerta, el Abuelo Pepón lo escucha todo. Esta familia compró el frasco con el poco dinero que le quedaba.")
	abuelo.play("idle")
	await say("Nos compraron para acompañar su comida, y aun así piensan en compartir lo poco que tienen.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	await say("Pepe y Pepín tienen toda la vida por delante. Yo ya hice mi viaje. Si me quedo, en esta mesa habrá un poco más.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	if _done: return

	# 3. His decision, told to his son and grandson through the window.
	await fade(1.0, 0.4)
	clear()
	bg("bg_night")
	particles("twinkle", Rect2(0, 0, 320, 70), 18)
	particles("fireflies", Rect2(20, 90, 280, 70), 8)
	var win_light := sprite(Art.tex("glow"), Vector2(160, 86), 3.2)
	win_light.modulate = Color(1.0, 0.8, 0.45, 0.4)
	var son := pickle("young", Vector2(122, 132), 1.4)
	var dad := pickle("adult", Vector2(150, 132), 1.4)
	# Inside the house, behind the glass, looking out at them.
	var abuelo2 := pickle("grandpa", Vector2(196, 126), 1.2)
	abuelo2.flip_h = true
	abuelo2.modulate = Color(0.85, 0.85, 1.0)
	await fade(0.0, 0.5)
	await say("Pepe, Pepín: sigan hacia el huerto. Yo me quedo con esta familia. Es mi decisión, y la tomo con el corazón tranquilo.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	son.play("hurt")
	await say("¡Abuelo, ven con nosotros!", "PEPÍN", Art.portrait("young"))
	son.play("idle")
	await say("Mi lugar está aquí. La comida se hizo para compartirla, y hoy me toca ayudar. Prométanme que contarán lo que aprendimos.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	dad.play("celebrate")
	await say("Lo prometemos, papá. Gracias por cuidarnos hasta el final.", "PEPE", Art.portrait("adult"))
	if _done: return

	# 4. Son and grandson escape along the sill into the night.
	abuelo2.play("celebrate")
	son.play("run")
	dad.play("run")
	son.flip_h = true
	dad.flip_h = true
	create_tween().tween_property(son, "position:x", -40.0, 2.4)
	create_tween().tween_property(dad, "position:x", -20.0, 2.6)
	await wait(1.2)
	await say("Pepe y Pepín saltan al patio y corren hacia el huerto. Están a salvo.")
	if _done: return

	# 5. The family shares the meal: the table, not the plate, tells the story.
	await fade(1.0, 0.6)
	clear()
	bg("bg_dining")
	var lamp := sprite(Art.tex("glow"), Vector2(160, 70), 5.0)
	lamp.modulate = Color(1.0, 0.85, 0.5, 0.3)
	_humans("smile")
	_table("plate_full")
	sprite(Art.tex("beanpot"), Vector2(136, 130))
	particles("sparkle", Rect2(90, 110, 140, 30), 10)
	await fade(0.0, 0.8)
	await say("Esa noche la familia comparte lo que tiene. Es una cena sencilla, pero en la mesa hay un poco más para los tres.")
	await say("Hoy alcanzó para todos. Gracias por la comida.", "SOFÍA", Art.human_portrait("girl", "smile"))
	if _done: return

	# 6. Reflection in the garden, looking back at the lit window.
	await fade(1.0, 0.8)
	clear()
	bg("bg_garden")
	particles("fireflies", Rect2(20, 90, 280, 60), 14)
	var p1 := pickle("young", Vector2(132, 151), 1.3)
	var p2 := pickle("adult", Vector2(158, 151), 1.3)
	await fade(0.0, 1.0)
	await say("En el huerto, Pepín mira la ventana iluminada de la cocina.")
	await say("¿Crees que el abuelo está bien?", "PEPÍN", Art.portrait("young"))
	p2.play("celebrate")
	await say("Está donde eligió estar. Nos enseñó que compartir también es alimentar.", "PEPE", Art.portrait("adult"))
	p1.play("celebrate")
	await wait(0.8)
	await fade(1.0, 1.2)
