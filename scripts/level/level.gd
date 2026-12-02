extends Node2D
## A playable level built from its text map (LevelData): tiles, colliders,
## enemies, pickups, moving boards, HUD, touch controls, pause and game over.

const T := 16
const SOLID := "#~BSRXYD"

var level_num := 1
var data: Dictionary
var grid: Array[String]
var cols := 0
var rows := 15
var player: Player
var camera: Camera2D
var hud: Hud
var seeds := 0
var seeds_total := 0
var cards := 0
var cards_total := 0
var found_facts: Array = []
var time_left := 0.0

var _state := "play" # play, info, paused, over, win
var _near: Pickup
var _card_ids: Array
var _start_x := 0.0
var _exit_x := 1.0
var _shake := 0.0
var _bg: Sprite2D
var _drips: Array[Area2D] = []
var _hints_left: Dictionary
var _age := 0.0 # seconds in the level; tips wait until the intro banner is gone
var _breakables := {} # Vector2i cell -> StaticBody2D
var _crates: Array[Crate] = []
var _roaches: Array[Enemy] = []
var _tiles: Node2D
var _plates: Array[Area2D] = []
var _gates: Array = [] # [StaticBody2D, Sprite2D, plate index]
var _hidden: Array = [] # nodes the grandpa can reveal by observing


var _dev_start_col := -1


func setup(args: Dictionary) -> void:
	level_num = args.get("level", 1)
	_dev_start_col = args.get("start_col", -1) # dev: start further into the level


func _ready() -> void:
	data = LevelData.LEVELS[level_num]
	grid = LevelData.grid(level_num)
	cols = grid[0].length()
	time_left = data.time
	_card_ids = Content.LEVEL_FACTS[level_num].duplicate()
	_hints_left = data.get("hints", {}).duplicate()

	_build_background()
	var tiles := TileLayer.new()
	tiles.level = self
	add_child(tiles)
	_tiles = tiles
	_build_colliders()
	_spawn_entities()
	_build_props()
	_build_camera()

	hud = Hud.new()
	add_child(hud)
	hud.build(data.character)
	hud.set_pause_callback(_toggle_pause)
	hud.resume.connect(_toggle_pause)
	hud.restart.connect(func() -> void: Game.goto("level", {"level": level_num}))
	hud.quit_to_menu.connect(func() -> void: Game.goto("menu"))
	hud.set_hp(player.hp, player.max_hp)
	hud.set_counts(seeds, seeds_total, cards, cards_total)
	hud.set_time(time_left, data.time)
	if Game.use_touch():
		add_child(TouchControls.new())
		hud.bottom_offset = 80.0

	Audio.play_music(data.music)
	Audio.set_ambience(true)
	await get_tree().create_timer(0.5).timeout
	hud.banner("NIVEL %d
%s" % [level_num, data.name.to_upper()])
	await get_tree().create_timer(1.6).timeout
	hud.banner("¡CORRE, %s!" % Content.CHARACTERS[data.character].name)
	hud.toast("Cómo jugar", (Content.HINT_TOUCH if Game.use_touch() else Content.HINT_KEYS)[data.character])


func _exit_tree() -> void:
	Audio.set_ambience(false)


## Android's back button pauses the level (and resumes it from the pause menu).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_toggle_pause()


# --- Map queries -------------------------------------------------------------------

func cell(c: int, r: int) -> String:
	if r < 0 or r >= rows or c < 0 or c >= cols:
		return "."
	return grid[r][c]


func is_solid(c: int, r: int) -> bool:
	return cell(c, r) in SOLID


func is_solid_at(p: Vector2) -> bool:
	return is_solid(floori(p.x / T), floori(p.y / T))


# --- Building -----------------------------------------------------------------------

func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -5
	add_child(layer)
	_bg = Sprite2D.new()
	_bg.texture = Art.tex(data.get("backdrop", "bg_wall"))
	_bg.centered = false
	_bg.region_enabled = true
	_bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	layer.add_child(_bg)


## One static body per horizontal run of equal solid tiles; shelves are one-way.
func _build_colliders() -> void:
	for r in rows:
		var c := 0
		while c < cols:
			var ch := cell(c, r)
			if ch in SOLID or ch == "=":
				var start := c
				while ch != "X" and cell(c + 1, r) == ch:
					c += 1
				var w := (c - start + 1) * T
				var body := StaticBody2D.new()
				var cs := CollisionShape2D.new()
				var rect := RectangleShape2D.new()
				if ch == "=":
					rect.size = Vector2(w, 4)
					cs.position = Vector2(start * T + w / 2.0, r * T + 2)
					cs.one_way_collision = true
				else:
					rect.size = Vector2(w, T)
					cs.position = Vector2(start * T + w / 2.0, r * T + T / 2.0)
				if ch == "~":
					body.set_meta("slippery", true)
				if ch == "X":
					_breakables[Vector2i(c, r)] = body
				cs.shape = rect
				body.add_child(cs)
				add_child(body)
			c += 1


func _spawn_entities() -> void:
	var player_pos := Vector2(40, 100)
	for c in cols: # column order: fact cards are numbered in the order the player meets them
		for r in rows:
			var ch := cell(c, r)
			var bottom := Vector2(c * T + T / 2.0, (r + 1) * T)
			var center := bottom - Vector2(0, T / 2.0)
			match ch:
				"P":
					player_pos = bottom
				"J":
					_decor("jar", bottom)
				"j":
					_decor("d_jar", bottom)
				"b":
					_decor("d_bottle", bottom)
				"p":
					_decor("d_plant", bottom)
				"a", "f", "q", "z":
					var e := Enemy.new()
					e.kind = {"a": "ant", "f": "fly", "q": "roach", "z": "wasp"}[ch]
					e.position = bottom if ch in "aq" else center
					if ch == "q":
						_roaches.append(e)
					if ch in "aq":
						var lo := c
						while is_solid(lo - 1, r + 1) and not is_solid(lo - 1, r):
							lo -= 1
						var hi := c
						while is_solid(hi + 1, r + 1) and not is_solid(hi + 1, r):
							hi += 1
						e.min_x = lo * T + 8.0
						e.max_x = hi * T + 8.0
					add_child(e)
				"d":
					_drip_tap(center)
				"o":
					seeds_total += 1
					_pickup("seed", center)
				"c", "i":
					var p := _pickup("card", center)
					p.fact_id = _card_ids[cards_total % _card_ids.size()]
					cards_total += 1
					if ch == "i": # hidden until the grandpa observes around
						_hide(p)
				"h":
					_pickup("apple", center)
				"k":
					_pickup("flag", bottom)
				"E":
					var ex := _pickup("exit", bottom, data.get("exit_tex", "exit"))
					ex.z_index = -1
					_exit_x = bottom.x
				"C":
					var crate := Crate.new()
					crate.position = bottom
					crate.death_y = rows * T + 40.0
					add_child(crate)
					_crates.append(crate)
				"T":
					_toaster(bottom)
				"F":
					_burner(bottom, c)
				"Y":
					_sponge(Vector2(c * T + T / 2.0, r * T))
				"L":
					_plate(bottom)
				"G":
					_gate(c, r)
				"U":
					_kettle(bottom)
				"g":
					_ghost_shelf(c, r)
				"n":
					var sn := Enemy.new()
					sn.kind = "snail"
					sn.position = bottom
					var lo := c
					while is_solid(lo - 1, r + 1) and not is_solid(lo - 1, r):
						lo -= 1
					var hi := c
					while is_solid(hi + 1, r + 1) and not is_solid(hi + 1, r):
						hi += 1
					sn.min_x = lo * T + 8.0
					sn.max_x = hi * T + 8.0
					add_child(sn)
				"1", "2", "3", "4", "5", "6":
					var o := Pickup.new()
					o.kind = "object"
					o.fact_id = Content.OBJECT_FACTS[ch]
					o.position = bottom
					o.touched.connect(_on_touched)
					o.left.connect(_on_left)
					add_child(o)
				"M", "V":
					_mover(ch, Vector2(c * T + T, r * T + 12))
				"^":
					var a := Area2D.new()
					a.collision_layer = 4
					a.collision_mask = 0
					a.add_to_group("hazard")
					var cs := CollisionShape2D.new()
					cs.shape = RectangleShape2D.new()
					cs.shape.size = Vector2(14, 8)
					cs.position = Vector2(c * T + 8, r * T + 11)
					a.add_child(cs)
					add_child(a)
	if _dev_start_col >= 0:
		player_pos = Vector2(_dev_start_col * T + 8, 0)
	player = Player.new()
	player.setup(data.character)
	player.position = player_pos
	add_child(player)
	player.respawn_point = player_pos
	_start_x = player_pos.x
	player.hp_changed.connect(func(hp: int, mx: int) -> void: hud.set_hp(hp, mx))
	player.died.connect(_on_died)
	player.fell.connect(func() -> void: hud.banner("¡CUIDADO!"))
	player.shake.connect(func(a: float) -> void: _shake = maxf(_shake, a))
	player.pounded.connect(_on_pounded)
	player.bashed.connect(_on_bashed)
	player.observed.connect(_on_observed)
	for g in _gates:
		g[2] = _nearest_plate(g[0].position.x)
	for e in _roaches:
		e.target = player


func _decor(key: String, bottom: Vector2, z: int = 0) -> void:
	var s := Sprite2D.new()
	s.z_index = z
	s.texture = Art.tex(key)
	s.position = bottom
	s.offset.y = -s.texture.get_height() / 2.0
	add_child(s)


func _pickup(kind: String, pos: Vector2, tex_key: String = "") -> Pickup:
	var p := Pickup.new()
	p.kind = kind
	p.tex_key = tex_key
	p.position = pos
	p.touched.connect(_on_touched)
	add_child(p)
	return p


func _mover(kind: String, pos: Vector2) -> void:
	var body := AnimatableBody2D.new()
	body.sync_to_physics = true
	body.position = pos
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(32, 6)
	cs.one_way_collision = true
	body.add_child(cs)
	var s := Sprite2D.new()
	s.texture = Art.tex("t_board")
	s.position.y = 1
	body.add_child(s)
	add_child(body)
	var tw := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if kind == "M":
		tw.tween_property(body, "position:x", pos.x + 96.0, 2.4)
		tw.tween_property(body, "position:x", pos.x, 2.4)
	else:
		tw.tween_property(body, "position:y", pos.y - 72.0, 2.2)
		tw.tween_property(body, "position:y", pos.y, 2.2)


func _drip_tap(pos: Vector2) -> void:
	var timer := Timer.new()
	timer.wait_time = 1.6
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(func() -> void:
		var d := Area2D.new()
		d.collision_layer = 4
		d.collision_mask = 0
		d.add_to_group("hazard")
		d.position = pos + Vector2(0, 8)
		d.set_meta("vy", 0.0)
		var cs := CollisionShape2D.new()
		cs.shape = CircleShape2D.new()
		cs.shape.radius = 3.0
		d.add_child(cs)
		var s := AnimatedSprite2D.new()
		s.sprite_frames = Art.frames("drip")
		d.add_child(s)
		add_child(d)
		_drips.append(d))


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.zoom = Vector2(2, 2)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = cols * T
	camera.limit_bottom = rows * T
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.position = Vector2(0, -20)
	player.add_child(camera)
	# Warm dust motes floating in the kitchen light.
	var motes := CPUParticles2D.new()
	motes.amount = 24
	motes.lifetime = 6.0
	motes.preprocess = 6.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(220, 120)
	motes.gravity = Vector2(0, -3)
	motes.direction = Vector2(1, 0)
	motes.spread = 180.0
	motes.initial_velocity_min = 2.0
	motes.initial_velocity_max = 8.0
	motes.color = Color(1.0, 0.9, 0.6, 0.35)
	motes.local_coords = false
	camera.add_child(motes)


# --- Loop -----------------------------------------------------------------------

func _process(delta: float) -> void:
	# Background parallax, scaled to always cover the screen.
	var vp := get_viewport().get_visible_rect().size
	var k := vp.y / 180.0
	_bg.scale = Vector2(k, k)
	_bg.region_rect = Rect2(camera.get_screen_center_position().x * 0.25, 0, vp.x / k + 1.0, 180)

	# Look-ahead and screen shake.
	_shake = move_toward(_shake, 0.0, 20.0 * delta)
	var look := clampf(player.velocity.x * 0.25, -30.0, 30.0)
	camera.offset = Vector2(lerpf(camera.offset.x, look, 3.0 * delta), -20.0) \
		+ Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	if _state != "play":
		return
	time_left -= delta
	hud.set_time(time_left, data.time)
	hud.set_progress(clampf((player.position.x - _start_x) / (_exit_x - _start_x), 0.0, 1.0))
	_age += delta
	var col := int(player.position.x / T)
	for hc in (_hints_left.keys() if _age > 3.5 else []):
		if col >= hc and col < hc + 12:
			hud.toast("Consejo", _hints_left[hc])
			_hints_left.erase(hc)
	if time_left <= 0.0:
		_game_over("¡La familia abrió el frasco! Inténtalo de nuevo, esta vez un poco más rápido.")


func _physics_process(delta: float) -> void:
	if not _plates.is_empty():
		_update_plates(delta)
	for d in _drips.duplicate():
		var vy: float = d.get_meta("vy") + 420.0 * delta
		d.set_meta("vy", vy)
		d.position.y += vy * delta
		var below: Vector2 = d.position + Vector2(0, 3)
		if is_solid_at(below) or cell(floori(below.x / T), floori(below.y / T)) == "W" or d.position.y > rows * T + 20:
			_drips.erase(d)
			if d.position.y < rows * T:
				Audio.sfx("drip", randf_range(0.9, 1.2))
				_splash(d.position)
			d.queue_free()
	if _state == "play":
		var feet := player.position + Vector2(0, -3)
		if player.position.y > rows * T + 30.0:
			player.fall_out()
		elif cell(floori(feet.x / T), floori(feet.y / T)) == "W":
			Audio.sfx("drip", 0.6)
			_splash(feet)
			player.fall_out()
		if Input.is_action_just_pressed("action") and _near and not _near.used:
			_open_object(_near)


func _splash(p: Vector2) -> void:
	var s := CPUParticles2D.new()
	s.position = p
	s.one_shot = true
	s.explosiveness = 1.0
	s.amount = 6
	s.lifetime = 0.3
	s.direction = Vector2(0, -1)
	s.spread = 70.0
	s.initial_velocity_min = 30.0
	s.initial_velocity_max = 60.0
	s.gravity = Vector2(0, 300)
	s.color = Color("9ad7f0")
	s.emitting = true
	add_child(s)
	get_tree().create_timer(0.6).timeout.connect(s.queue_free)


# --- Events ---------------------------------------------------------------------

func _on_touched(p: Pickup) -> void:
	if p.used or _state != "play":
		return
	match p.kind:
		"seed":
			p.collect()
			seeds += 1
			Audio.sfx("seed", 1.0 + (seeds % 5) * 0.05)
			hud.set_counts(seeds, seeds_total, cards, cards_total)
		"card":
			p.collect()
			cards += 1
			found_facts.append(p.fact_id)
			Game.unlock_fact(p.fact_id)
			Audio.sfx("card")
			hud.set_counts(seeds, seeds_total, cards, cards_total)
			_read(p.fact_id, "TARJETA DE DATO %d DE %d" % [cards, cards_total])
		"apple":
			if player.heal():
				p.collect()
				Audio.sfx("checkpoint")
		"flag":
			p.activate_flag()
			player.respawn_point = p.global_position
			Audio.sfx("checkpoint")
			hud.banner("¡PUNTO DE CONTROL!")
		"exit":
			p.used = true
			_win()
		"object":
			_near = p
			player.near_object = true
			p.show_bubble(true)
			hud.set_hint("Toca ACCIÓN para mirar" if Game.use_touch() else "Pulsa E para mirar")


func _on_left(p: Pickup) -> void:
	if _near == p:
		_near = null
		player.near_object = false
	p.show_bubble(false)
	hud.set_hint("")


func _open_object(p: Pickup) -> void:
	Audio.sfx("interact")
	if not p.fact_id in found_facts:
		found_facts.append(p.fact_id)
	Game.unlock_fact(p.fact_id)
	_read(p.fact_id, "EN LA COCINA")


## The world freezes and the character stops to read the card.
func _read(fact_id: String, kind: String) -> void:
	_state = "info"
	get_tree().paused = true
	player.start_reading()
	hud.show_fact(Content.FACTS[fact_id], kind, func() -> void:
		player.stop_reading()
		get_tree().paused = false
		_state = "play")


func _toggle_pause() -> void:
	if _state == "play":
		_state = "paused"
		get_tree().paused = true
		hud.show_pause(found_facts)
	elif _state == "paused":
		hud.close_modal()
		get_tree().paused = false
		_state = "play"


func _on_died() -> void:
	_state = "dying" # no cards, pause, exit or timer while the game-over panel comes up
	await get_tree().create_timer(1.0).timeout
	_game_over("%s se quedó sin energía. ¡Vuelve a intentarlo!" % Content.CHARACTERS[data.character].name.capitalize())


func _game_over(reason: String) -> void:
	if _state == "over" or _state == "win":
		return
	_state = "over"
	Audio.stop_music()
	Audio.sfx("lose")
	get_tree().paused = true
	hud.show_game_over(reason, data.character)


func _win() -> void:
	_state = "win"
	player.celebrate()
	Audio.stop_music()
	Audio.sfx("win")
	hud.banner("¡%s ESCAPÓ!" % Content.CHARACTERS[data.character].name)
	Game.complete_level(level_num, seeds)
	await get_tree().create_timer(2.6).timeout
	Game.goto("outro", {"level": level_num, "seeds": seeds, "seeds_total": seeds_total,
		"cards": cards, "cards_total": cards_total, "time": int(data.time - time_left)})


## Draws every tile once; Godot caches the result.
class TileLayer extends Node2D:
	var level: Node2D

	func _draw() -> void:
		for r in level.rows:
			for c in level.cols:
				var ch: String = level.cell(c, r)
				var key := ""
				var above_solid: bool = level.is_solid(c, r - 1)
				match ch:
					"#":
						key = "t_counter" if not above_solid else ("t_cabinet_h" if c % 2 == 1 else "t_cabinet")
					"~":
						key = "t_steel" if not above_solid else "t_cabinet"
					"B":
						key = "t_box"
					"S":
						key = "t_stove" if not above_solid else "t_oven"
					"R":
						key = "t_fridge_top" if level.cell(c, r - 1) != "R" else "t_fridge"
					"X":
						key = "t_cracked"
					"Y":
						key = "t_sponge"
					"D":
						key = "t_table"
					"=":
						key = "t_shelf"
					"^":
						key = "t_grater"
					"d":
						# Tap: pipe from the top of the screen and a spout.
						var x: float = c * 16.0
						draw_rect(Rect2(x + 6, 0, 4, r * 16 + 6), Color("9aa6b2"))
						draw_rect(Rect2(x + 7, 0, 1, r * 16 + 6), Color("d4dde5"))
						draw_rect(Rect2(x + 2, r * 16 + 4, 12, 5), Color("9aa6b2"))
						draw_rect(Rect2(x + 6, r * 16 + 9, 4, 3), Color("5b6675"))
				if key != "":
					draw_texture(Art.tex(key), Vector2(c * 16, r * 16))
				elif ch == "W":
					# Deeper water below the animated surface.
					if level.cell(c, r - 1) == "W":
						draw_rect(Rect2(c * 16, r * 16, 16, 16), Color(0.25, 0.5, 0.72, 0.85))
				elif r >= 10 and ch == ".":
					# Drops between counters read as dark gaps, deeper further down.
					draw_rect(Rect2(c * 16, r * 16, 16, 16), Color(0.08, 0.06, 0.12, 0.55 + (r - 10) * 0.1))


# --- Props, water and lights ----------------------------------------------------------

## Background props (behind tiles), sink water surface, lamp light and a warm tint.
func _build_props() -> void:
	var tint := CanvasModulate.new()
	tint.color = data.get("tint", Color(0.9, 0.86, 0.84))
	add_child(tint)
	if data.get("night", false):
		# A warm lantern glow follows the grandpa through the dark room.
		var lamp := Sprite2D.new()
		lamp.texture = Art.tex("glow")
		lamp.scale = Vector2(3.2, 3.2)
		lamp.position = Vector2(0, -10)
		lamp.modulate = Color(1.0, 0.85, 0.55, 0.45)
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		lamp.material = mat
		lamp.z_index = 2
		player.add_child(lamp)
	for p in data.get("props", []):
		var bottom := Vector2(p[1] * T + T / 2.0, (p[2] + 1) * T)
		match p[0]:
			"w":
				_decor("wall_window", bottom, -1)
				_light(bottom - Vector2(0, 24), 2.2, Color(1.0, 0.75, 0.45, 0.35))
			"s":
				_decor("spices", bottom, -1)
			"r":
				_decor("rack", bottom, -1)
			"u":
				_decor("rail", bottom, -1)
			"m":
				_decor("microwave", bottom, -1)
			"n":
				_decor("moon_window", bottom, -1)
				_light(bottom - Vector2(0, 24), 2.6, Color(0.6, 0.75, 1.0, 0.35))
			"c":
				_decor("clock", bottom, -1)
			"l":
				var cable := Line2D.new()
				cable.points = PackedVector2Array([Vector2(bottom.x, -40), Vector2(bottom.x, bottom.y - 14)])
				cable.width = 1.0
				cable.default_color = Color("2e2f4a")
				cable.z_index = -1
				add_child(cable)
				_decor("lamp", bottom, 1)
				_light(bottom + Vector2(0, 26), 3.0, Color(1.0, 0.82, 0.5, 0.4))
	# Animated surface of the sink water.
	for r in rows:
		for c in cols:
			if cell(c, r) == "W" and cell(c, r - 1) != "W":
				var w := AnimatedSprite2D.new()
				w.sprite_frames = Art.frames("water")
				w.speed_scale = 0.4
				w.centered = false
				w.position = Vector2(c * T, r * T)
				w.frame = c % 2
				w.play()
				add_child(w)
	_light(Vector2(_exit_x, 9.5 * T), 3.5, Color(1.0, 0.8, 0.5, 0.5))


## Additive glow sprite: cheap warm light that works on every renderer.
func _light(pos: Vector2, scale: float, color: Color) -> void:
	var s := Sprite2D.new()
	s.texture = Art.tex("glow")
	s.position = pos
	s.scale = Vector2(scale, scale)
	s.modulate = color
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	s.z_index = 2
	add_child(s)
	var tw := s.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(s, "modulate:a", color.a * 0.75, 1.5 + randf())
	tw.tween_property(s, "modulate:a", color.a, 1.5 + randf())


# --- Level 2 mechanics ------------------------------------------------------------

## Toaster spring: landing on it launches the player up with a popping toast.
func _toaster(bottom: Vector2) -> void:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	a.position = bottom
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(16, 6)
	cs.position.y = -14
	a.add_child(cs)
	var s := AnimatedSprite2D.new()
	s.sprite_frames = Art.frames("toaster")
	s.offset.y = -11
	s.stop()
	a.add_child(s)
	add_child(a)
	a.body_entered.connect(func(b: Node2D) -> void:
		if b == player and player.velocity.y >= -10.0:
			player.launch(560.0)
			Audio.sfx("boing")
			s.frame = 1
			get_tree().create_timer(0.4).timeout.connect(func() -> void: s.frame = 0))


## Burner on the stove: flame on for a while, then off. Neighbours alternate.
func _burner(bottom: Vector2, col: int) -> void:
	var a := Area2D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	a.add_to_group("hazard")
	a.position = bottom
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(10, 12)
	cs.position.y = -6
	a.add_child(cs)
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = Art.frames("flame")
	flame.speed_scale = 3.0
	flame.offset.y = -8
	flame.play()
	a.add_child(flame)
	add_child(a)
	var on := func(state: bool) -> void:
		a.set_deferred("monitorable", state)
		var tw := flame.create_tween()
		tw.tween_property(flame, "scale", Vector2.ONE if state else Vector2(0.4, 0.15), 0.2)
		if state:
			Audio.sfx("drip", 0.5)
	var tw := create_tween().set_loops()
	tw.tween_interval(fmod(col * 0.7, 2.8))
	tw.tween_callback(on.bind(false))
	tw.tween_interval(1.5)
	tw.tween_callback(on.bind(true))
	tw.tween_interval(1.4)


## Ground pound: breaks cracked crackers under the feet and stuns nearby pests.
func _on_pounded(at: Vector2) -> void:
	var r := floori((at.y + 2.0) / T)
	for x in [at.x - 6.0, at.x, at.x + 6.0]:
		var c := floori(x / T)
		if cell(c, r) == "X":
			_break_tile(c, r)
			# Cracks spread to the neighbours for a satisfying hole.
			for n in [c - 1, c + 1]:
				if cell(n, r) == "X":
					_break_tile(n, r)
	for e in get_children():
		if e is Enemy and e.global_position.distance_to(at) < 56.0:
			e.stomp()


func _break_tile(c: int, r: int) -> void:
	var key := Vector2i(c, r)
	if not _breakables.has(key):
		return
	_breakables[key].queue_free()
	_breakables.erase(key)
	var row := grid[r]
	row[c] = "."
	grid[r] = row
	_tiles.queue_redraw()
	Audio.sfx("break")
	var p := CPUParticles2D.new()
	p.position = Vector2(c * T + 8, r * T + 8)
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.7
	p.direction = Vector2(0, -1)
	p.spread = 80.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.gravity = Vector2(0, 400)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color("e0b060")
	p.emitting = true
	add_child(p)
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


# --- New interactions: sponges, plates and gates, steam, hidden paths -------------------

## Kitchen sponge: landing on it bounces you high.
func _sponge(top_center: Vector2) -> void:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	a.position = top_center
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(14, 4)
	cs.position.y = -2
	a.add_child(cs)
	add_child(a)
	a.body_entered.connect(func(b: Node2D) -> void:
		if b == player and player.velocity.y >= -10.0:
			player.launch(470.0)
			Audio.sfx("boing", 1.3)
			_splash(top_center))


## Pressure plate: held down by the player or a crate, it opens the nearest gate.
func _plate(bottom: Vector2) -> void:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 3
	a.position = bottom
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(14, 6)
	cs.position.y = -4
	a.add_child(cs)
	var s := AnimatedSprite2D.new()
	s.sprite_frames = Art.frames("plate")
	s.stop()
	s.offset.y = -4
	a.add_child(s)
	a.set_meta("sprite", s)
	a.set_meta("hold", 0.0)
	add_child(a)
	_plates.append(a)


## One cell of a dish-rack gate (solid until its plate is pressed).
func _gate(c: int, r: int) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(c * T, r * T)
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(T, T)
	cs.position = Vector2(T, T) / 2.0
	body.add_child(cs)
	var s := Sprite2D.new()
	s.texture = Art.tex("t_gate")
	s.centered = false
	body.add_child(s)
	add_child(body)
	_gates.append([body, s, -1])
	body.set_meta("open", false)


func _nearest_plate(x: float) -> int:
	var best := -1
	for i in _plates.size():
		if best < 0 or absf(_plates[i].position.x - x) < absf(_plates[best].position.x - x):
			best = i
	return best


## Plates stay "on" 3 s after release, so Pepe can step off and run through.
func _update_plates(delta: float) -> void:
	var open: Array[bool] = []
	for a in _plates:
		var pressed := false
		for b in a.get_overlapping_bodies():
			if b is Player or b is Crate:
				pressed = true
		var hold: float = 3.0 if pressed else maxf(0.0, a.get_meta("hold") - delta)
		if pressed and a.get_meta("hold") <= 0.0:
			Audio.sfx("checkpoint", 0.8)
		a.set_meta("hold", hold)
		(a.get_meta("sprite") as AnimatedSprite2D).frame = 1 if pressed else 0
		open.append(hold > 0.0)
	var blockers: Array[Rect2] = [Rect2(player.position - Vector2(6, 20), Vector2(12, 20))]
	for crate in _crates:
		blockers.append(Rect2(crate.position - Vector2(8, 16), Vector2(16, 16)))
	for g in _gates:
		var body: StaticBody2D = g[0]
		var want: bool = g[2] >= 0 and open[g[2]]
		var cell_rect := Rect2(body.position, Vector2(T, T))
		for b in blockers:
			if b.intersects(cell_rect):
				want = want or body.get_meta("open") # never close on top of the player or a crate
		if want == body.get_meta("open"):
			continue
		body.set_meta("open", want)
		(body.get_child(0) as CollisionShape2D).set_deferred("disabled", want)
		var s: Sprite2D = g[1]
		s.create_tween().tween_property(s, "scale:y", 0.12 if want else 1.0, 0.25).set_trans(Tween.TRANS_QUAD)
		if not want:
			Audio.sfx("stomp", 1.4)


## Kettle: its column of steam lifts the grandpa while his umbrella is open.
func _kettle(bottom: Vector2) -> void:
	_decor("kettle", bottom)
	var a := Area2D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	a.add_to_group("updraft")
	a.position = bottom + Vector2(0, -64)
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(22, 100)
	a.add_child(cs)
	add_child(a)
	var steam := CPUParticles2D.new()
	steam.position = bottom + Vector2(0, -16)
	steam.amount = 18
	steam.lifetime = 1.6
	steam.direction = Vector2(0, -1)
	steam.spread = 8.0
	steam.gravity = Vector2.ZERO
	steam.initial_velocity_min = 50.0
	steam.initial_velocity_max = 70.0
	steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	steam.emission_rect_extents = Vector2(5, 2)
	steam.scale_amount_min = 2.0
	steam.scale_amount_max = 4.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.55))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	steam.color_ramp = ramp
	add_child(steam)


## A shelf only the grandpa's eye can find: faint until he observes nearby.
func _ghost_shelf(c: int, r: int) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(c * T, r * T)
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(T, 4)
	cs.position = Vector2(T / 2.0, 2)
	cs.one_way_collision = true
	cs.disabled = true
	body.add_child(cs)
	var s := Sprite2D.new()
	s.texture = Art.tex("t_shelf")
	s.centered = false
	s.modulate = Color(0.8, 0.9, 1.0, 0.12)
	body.add_child(s)
	add_child(body)
	_hidden.append(body)


func _hide(p: Pickup) -> void:
	p.visible = false
	p.set_deferred("monitoring", false)
	_hidden.append(p)


## The grandpa looks around: hidden shelves and cards close to him appear.
func _on_observed(at: Vector2) -> void:
	var ring := Sprite2D.new()
	ring.texture = Art.tex("glow")
	ring.position = at
	ring.modulate = Color(0.7, 0.9, 1.0, 0.5)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ring.material = mat
	ring.scale = Vector2(0.5, 0.5)
	add_child(ring)
	var tw := ring.create_tween()
	tw.tween_property(ring, "scale", Vector2(6, 6), 0.6).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(ring, "modulate:a", 0.0, 0.6)
	tw.tween_callback(ring.queue_free)
	var found := 0
	for n in _hidden.duplicate():
		if not is_instance_valid(n) or n.position.distance_to(at) > 150.0:
			continue
		_hidden.erase(n)
		found += 1
		if n is Pickup:
			n.visible = true
			n.set_deferred("monitoring", true)
			n.modulate.a = 0.0
			n.create_tween().tween_property(n, "modulate:a", 1.0, 0.5)
		else:
			(n.get_child(0) as CollisionShape2D).set_deferred("disabled", false)
			var s: Sprite2D = n.get_child(1)
			s.create_tween().tween_property(s, "modulate", Color.WHITE, 0.5)
		_splash(n.position + Vector2(8, 0))
	Audio.sfx("card" if found > 0 else "ui_move", 0.8)
	if found > 0:
		hud.banner("¡CAMINO DESCUBIERTO!")


## Pepe's shoulder bash breaks cracked crackers in front of him. The blow also
## carries one tile further, so a crate pushed against the wall cannot block it.
func _on_bashed(at: Vector2) -> void:
	var dir := signf(at.x - player.position.x)
	var r := floori(at.y / T)
	for x in [at.x, at.x + dir * T]:
		var c := floori(x / T)
		for row in [r - 1, r, r + 1]:
			if cell(c, row) == "X":
				_break_tile(c, row)
				_shake = maxf(_shake, 4.0)
