extends Cutscene
## Short cinematic before a level (from level 2 on): who goes next and why.

var _level := 2


func setup(args: Dictionary) -> void:
	_level = args.get("level", 2)
	next_screen = "level"
	next_args = {"level": _level}


func _ready() -> void:
	Audio.play_music("intro")
	super()


func run() -> void:
	match _level:
		2:
			await _level_2()
		3:
			await _level_3()
	finish()


func _level_2() -> void:
	tint(Color("141a38"))
	var beam := sprite(Art.tex("glow"), Vector2(70, 40), 4.0)
	beam.modulate = Color(0.6, 0.7, 1.0, 0.35)
	var big := sprite(Art.tex("jar"), Vector2(160, 92), 3.6)
	big.modulate = Color(0.75, 0.8, 1.0)
	particles("bubbles", Rect2(110, 70, 100, 80), 14)
	var dad := pickle("adult", Vector2(140, 140), 1.6)
	var abuelo := pickle("grandpa", Vector2(184, 140), 1.6)
	abuelo.flip_h = true
	await fade(0.0, 0.6)
	await say("Pepín ya está afuera. Ahora te toca a ti, hijo.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	dad.play("celebrate")
	await say("Mis brazos son fuertes: puedo empujar cajas y romper lo que me cierre el paso.", "PEPE", Art.portrait("adult"))
	dad.play("idle")
	await say("Usa esa fuerza con cabeza. Y si encuentras algo que enseñar, apréndelo bien.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	if _done: return
	# Pepe climbs out of the jar and lands with a ground pound.
	dad.play("jump")
	Audio.sfx("jump")
	var tw := create_tween()
	tw.tween_property(dad, "position", Vector2(170, 20), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(dad, "position", Vector2(250, 166), 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await wait(0.5)
	dad.play("pound")
	await wait(0.35)
	Audio.sfx("stomp")
	dad.play("celebrate")
	particles("sparkle", Rect2(236, 150, 30, 16), 10)
	await wait(0.8)
	await title_card("NIVEL 2", "Pepe: la prueba de resistencia")


## Level 3: the grandpa, alone in the jar, hears the family and goes to see them.
func _level_3() -> void:
	tint(Color("141a38"))
	var beam := sprite(Art.tex("glow"), Vector2(270, 60), 5.0)
	beam.modulate = Color(1.0, 0.8, 0.45, 0.3) # light from the dining room
	var big := sprite(Art.tex("jar"), Vector2(140, 92), 3.6)
	big.modulate = Color(0.75, 0.8, 1.0)
	particles("bubbles", Rect2(90, 70, 100, 80), 10)
	var abuelo := pickle("grandpa", Vector2(140, 140), 1.6)
	await fade(0.0, 0.6)
	await say("El frasco quedó en silencio. Pepe y Pepín ya están afuera, a salvo.")
	abuelo.play("observe")
	await say("Desde el comedor llegan voces. La familia habla de lo poco que queda en la alacena.", "", null)
	abuelo.play("idle")
	await say("Mis piernas ya no saltan como antes, pero mis ojos ven lo que otros no ven. Quiero conocer a esa familia.", "ABUELO PEPÓN", Art.portrait("grandpa"))
	if _done: return
	# He climbs to the rim and floats down with his umbrella.
	abuelo.play("jump")
	Audio.sfx("jump", 0.8)
	var tw := create_tween()
	tw.tween_property(abuelo, "position", Vector2(160, 30), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await wait(0.6)
	abuelo.play("glide")
	tw = create_tween()
	tw.tween_property(abuelo, "position", Vector2(250, 168), 2.2).set_trans(Tween.TRANS_SINE)
	particles("sparkle", Rect2(150, 30, 100, 120), 8)
	await wait(2.2)
	abuelo.play("idle")
	await wait(0.4)
	await title_card("NIVEL 3", "El Abuelo Pepón: el último viaje")
