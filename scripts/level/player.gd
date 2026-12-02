class_name Player
extends CharacterBody2D
## Platformer controller shared by the three pickles. Each one has its own
## stats and abilities (see STATS), so every level plays differently.
## ACTION uses the character's ability: Pepín dashes, Pepe shoulder-bashes on
## the ground and pounds in the air, the grandpa observes. Origin is at the feet.

signal hp_changed(hp: int, max_hp: int)
signal died
signal fell
signal shake(amount: float)
signal pounded(at: Vector2)
signal bashed(at: Vector2) # every frame of a shoulder bash: the point in front of Pepe
signal observed(at: Vector2)

const STATS := {
	"young": {"speed": 125.0, "accel": 1000.0, "friction": 1300.0, "air_accel": 800.0, "jump": 310.0,
		"gravity": 900.0, "fall_max": 360.0, "hp": 3, "size": Vector2(8, 15),
		"double_jump": true, "wall_jump": true, "dash": true},
	"adult": {"speed": 100.0, "accel": 850.0, "friction": 1150.0, "air_accel": 640.0, "jump": 285.0,
		"gravity": 900.0, "fall_max": 380.0, "hp": 5, "size": Vector2(10, 19),
		"ground_pound": true, "push": true, "bash": true},
	"grandpa": {"speed": 74.0, "accel": 560.0, "friction": 850.0, "air_accel": 460.0, "jump": 245.0,
		"gravity": 820.0, "fall_max": 330.0, "hp": 4, "size": Vector2(10, 16),
		"glide": true, "observe": true},
}
const PUSH_SPEED := 64.0
const DASH_SPEED := 270.0
const DASH_TIME := 0.16
const BASH_SPEED := 210.0
const BASH_TIME := 0.24
const GLIDE_FALL := 38.0
const UPDRAFT := -170.0

var kind := "young"
var stats: Dictionary
var hp := 3
var max_hp := 3
var frozen := false # cutscene / win / death
var respawn_point := Vector2.ZERO
var near_object := false # set by the level: ACTION reads the object instead of using the ability

var _sprite: AnimatedSprite2D
var _hurtbox: Area2D
var _dust: CPUParticles2D
var _trail: CPUParticles2D
var _coyote := 0.0
var _buffer := 0.0
var _air_jumps := 0
var _invuln := 0.0
var _stun := 0.0
var _wall_lock := 0.0
var _interact_t := 0.0
var _celebrating := false
var _was_on_floor := true
var _facing := 1.0
var _pounding := false
var _pushing := false
var _wall_slide := false
var _gliding := false
var _can_dash := true
var _dash_t := 0.0
var _bash_t := 0.0
var _observe_t := 0.0
var _ability_cd := 0.0
var _trail_t := 0.0


func setup(character: String) -> void:
	kind = character
	stats = STATS[kind]
	max_hp = stats.hp
	hp = max_hp


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 4.0
	var size: Vector2 = stats.size
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	shape.position = Vector2(0, -size.y / 2.0)
	add_child(shape)

	_hurtbox = Area2D.new()
	_hurtbox.collision_layer = 0
	_hurtbox.collision_mask = 4
	var hs := CollisionShape2D.new()
	hs.shape = RectangleShape2D.new()
	hs.shape.size = size - Vector2(2, 3)
	hs.position = shape.position
	_hurtbox.add_child(hs)
	add_child(_hurtbox)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = Art.pickle_frames(kind)
	_sprite.offset = Vector2(0, -Art.FH / 2.0)
	_sprite.play("idle")
	add_child(_sprite)
	if stats.get("glide", false):
		Art.attach_umbrella(_sprite)

	_dust = _puffs(8, 0.35, 20.0, 50.0)
	_trail = _puffs(3, 0.3, 8.0, 20.0)
	respawn_point = global_position


func _puffs(amount: int, life: float, v_min: float, v_max: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 80.0
	p.initial_velocity_min = v_min
	p.initial_velocity_max = v_max
	p.gravity = Vector2(0, 80)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color = Color(1, 1, 1, 0.7)
	p.local_coords = false
	add_child(p)
	return p


func _physics_process(delta: float) -> void:
	if frozen:
		velocity.x = move_toward(velocity.x, 0.0, stats.friction * delta)
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.fall_max)
		move_and_slide()
		_animate(is_on_floor(), delta)
		return

	for t in ["_invuln", "_stun", "_wall_lock", "_interact_t", "_ability_cd", "_observe_t"]:
		set(t, maxf(0.0, get(t) - delta))
	_sprite.modulate.a = 0.35 if _invuln > 0.0 and int(_invuln * 14) % 2 == 0 else 1.0

	var on_floor := is_on_floor()
	var dir := Input.get_axis("move_left", "move_right")
	if _stun > 0.0 or _wall_lock > 0.0 or _observe_t > 0.0:
		dir = 0.0
	if on_floor:
		_coyote = 0.1
		_air_jumps = 1 if stats.get("double_jump", false) else 0
		_can_dash = true
	else:
		_coyote -= delta
	_buffer = 0.13 if Input.is_action_just_pressed("jump") else _buffer - delta

	if Input.is_action_just_pressed("action"):
		if near_object:
			_interact_t = 0.4
		elif _ability_cd <= 0.0 and _stun <= 0.0:
			_use_ability(on_floor)

	_pushing = false
	if _dash_t > 0.0:
		_dash_t -= delta
		velocity = Vector2(_facing * DASH_SPEED, 0.0)
		_afterimage()
	elif _bash_t > 0.0:
		_bash_t -= delta
		velocity.x = _facing * BASH_SPEED
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.fall_max)
		var size: Vector2 = stats.size
		bashed.emit(global_position + Vector2(_facing * (size.x / 2.0 + 5.0), -size.y / 2.0))
		if int(_bash_t * 60.0) % 3 == 0:
			_afterimage()
	else:
		_steer(delta, on_floor, dir)

	_corner_correct(delta)
	move_and_slide()
	if _dash_t > 0.0 and is_on_wall():
		_dash_t = 0.0
	if _bash_t > 0.0 and is_on_wall():
		_bash_t = 0.0
		shake.emit(4.0)
		Audio.sfx("stomp", 0.6)

	on_floor = is_on_floor()
	if _pounding and on_floor:
		_pounding = false
		Audio.sfx("stomp", 0.8)
		shake.emit(7.0)
		_squash(Vector2(1.4, 0.7))
		_dust.restart()
		pounded.emit(global_position)
	if on_floor and not _was_on_floor:
		Audio.sfx("land")
		_squash(Vector2(1.25, 0.8))
		_dust.restart()
	_was_on_floor = on_floor
	# Little dust puffs while running fast.
	_trail_t -= delta
	if on_floor and absf(velocity.x) > stats.speed * 0.8 and _trail_t <= 0.0:
		_trail_t = 0.14
		_trail.restart()
	_check_hits()
	_animate(on_floor, delta)


## Normal movement: run, push, wall slide, jumps, pound, glide and gravity.
func _steer(delta: float, on_floor: bool, dir: float) -> void:
	var slippery := on_floor and _on_slippery()
	var accel: float = stats.accel if on_floor else stats.air_accel
	var friction: float = stats.friction if on_floor else stats.air_accel * 0.5
	if dir != 0.0 and signf(dir) != signf(velocity.x) and absf(velocity.x) > 20.0:
		accel *= 1.8 # snappy turnarounds
		if on_floor and absf(velocity.x) > 70.0 and _trail_t <= 0.0:
			_trail_t = 0.1
			_trail.restart()
	if slippery:
		accel *= 0.3
		friction *= 0.1
	var top: float = stats.speed * (1.15 if _gliding else 1.0)
	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * top, accel * delta)
		_facing = signf(dir)
	elif _wall_lock <= 0.0:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	# Pushing: Pepe moves the crate first, then follows it at the same speed,
	# so both travel together without gaps (no stop-and-go).
	if stats.get("push", false) and on_floor and dir != 0.0:
		var hit := KinematicCollision2D.new()
		if test_move(global_transform, Vector2(dir * 2.0, 0.0), hit):
			var crate := hit.get_collider() as Crate
			if crate and absf(hit.get_normal().x) > 0.7:
				_pushing = true
				velocity.x = dir * PUSH_SPEED
				crate.shove(velocity.x * delta)

	# Wall slide (young).
	_wall_slide = false
	if stats.get("wall_jump", false) and not on_floor and is_on_wall() and velocity.y > 0.0:
		var n := get_wall_normal()
		if dir != 0.0 and signf(dir) == -signf(n.x):
			_wall_slide = true
			_can_dash = true
			velocity.y = minf(velocity.y, 55.0)

	# Jumps: ground (with coyote time), wall, double.
	if _buffer > 0.0 and _stun <= 0.0:
		if _coyote > 0.0:
			_jump(stats.jump, "jump")
		elif stats.get("wall_jump", false) and is_on_wall() and not on_floor:
			var n := get_wall_normal()
			_jump(stats.jump * 0.92, "jump")
			velocity.x = n.x * stats.speed * 1.15
			_facing = signf(n.x)
			_wall_lock = 0.14
			_air_jumps = 1
		elif _air_jumps > 0:
			_air_jumps -= 1
			_jump(stats.jump * 0.85, "djump")
	if _pounding:
		velocity.x = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -stats.jump * 0.4:
		velocity.y *= 0.5

	# Glide (grandpa): hold JUMP while falling to open the umbrella. Steam lifts it.
	var updraft := _in_updraft()
	_gliding = stats.get("glide", false) and not on_floor and Input.is_action_pressed("jump") \
		and (velocity.y > 0.0 or updraft) and _stun <= 0.0
	if _gliding:
		if updraft:
			velocity.y = move_toward(velocity.y, UPDRAFT, 700.0 * delta)
		elif velocity.y > GLIDE_FALL:
			velocity.y = move_toward(velocity.y, GLIDE_FALL, 1100.0 * delta)
		else: # still rising after the steam: brake fast, then float down
			velocity.y = minf(velocity.y + stats.gravity * (1.0 if velocity.y < 0.0 else 0.3) * delta, GLIDE_FALL)
		return

	# Gravity: a soft hang at the top of the jump, faster falls for snappy arcs.
	var g: float = stats.gravity * (1.0 if velocity.y < 0.0 else 1.3)
	if not on_floor and absf(velocity.y) < 45.0 and Input.is_action_pressed("jump"):
		g *= 0.55
	if _pounding:
		g *= 2.4
	var max_fall: float = 60.0 if _wall_slide else (620.0 if _pounding else stats.fall_max)
	velocity.y = minf(velocity.y + g * delta, max_fall)


func _use_ability(on_floor: bool) -> void:
	if stats.get("dash", false):
		if not _can_dash:
			return
		_can_dash = false
		_dash_t = DASH_TIME
		_ability_cd = 0.3
		Audio.sfx("djump", 1.4)
		_squash(Vector2(1.35, 0.8))
		_dust.restart()
	elif stats.get("ground_pound", false) and not on_floor:
		if _pounding:
			return
		_pounding = true
		velocity = Vector2(0, -90)
		Audio.sfx("djump", 0.7)
		_squash(Vector2(1.2, 0.85))
	elif stats.get("bash", false) and on_floor:
		_bash_t = BASH_TIME
		_ability_cd = 0.55
		Audio.sfx("djump", 0.55)
		_squash(Vector2(1.3, 0.85))
		_dust.restart()
	elif stats.get("observe", false) and on_floor:
		_observe_t = 0.8
		_ability_cd = 1.0
		velocity.x = 0.0
		observed.emit(global_position + Vector2(0, -10))


func is_bashing() -> bool:
	return _bash_t > 0.0


## Jumping into a ceiling corner by a few pixels slides you around it.
func _corner_correct(delta: float) -> void:
	if velocity.y >= 0.0:
		return
	var up := Vector2(0, velocity.y * delta)
	if not test_move(global_transform, up):
		return
	for off in [1.0, 2.0, 3.0, 4.0]:
		for s in [-1.0, 1.0]:
			var side := Vector2(off * s, 0)
			if not test_move(global_transform, side) and not test_move(global_transform.translated(side), up):
				global_position += side
				return


func _in_updraft() -> bool:
	for a in _hurtbox.get_overlapping_areas():
		if a.is_in_group("updraft"):
			return true
	return false


func _afterimage() -> void:
	var g := Sprite2D.new()
	g.texture = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	g.global_position = global_position
	g.offset = _sprite.offset
	g.flip_h = _sprite.flip_h
	g.rotation = _sprite.rotation
	g.modulate = Color(0.75, 1.0, 0.6, 0.5)
	get_parent().add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.22)
	tw.tween_callback(g.queue_free)


func _jump(force: float, sound: String) -> void:
	velocity.y = -force
	_coyote = 0.0
	_buffer = 0.0
	Audio.sfx(sound)
	_squash(Vector2(0.75, 1.3))
	_dust.restart()


func _squash(s: Vector2) -> void:
	_sprite.scale = s
	create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_slippery() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y < -0.7 and c.get_collider() and c.get_collider().has_meta("slippery"):
			return true
	return false


func _check_hits() -> void:
	for area in _hurtbox.get_overlapping_areas():
		if area.is_in_group("enemy"):
			var enemy: Node = area.get_parent()
			if _bash_t > 0.0: # Pepe's shoulder bash knocks pests away
				enemy.stomp()
				shake.emit(3.0)
			elif velocity.y > 20.0 and global_position.y < area.global_position.y:
				enemy.stomp()
				velocity.y = -stats.jump * 0.75
				_air_jumps = 1 if stats.get("double_jump", false) else 0
				_can_dash = true
				shake.emit(2.0)
			else:
				hurt(area.global_position)
		elif area.is_in_group("hazard"):
			hurt(area.global_position)


func hurt(from: Vector2) -> void:
	if _invuln > 0.0 or frozen:
		return
	hp -= 1
	_pounding = false
	_dash_t = 0.0
	_bash_t = 0.0
	hp_changed.emit(hp, max_hp)
	Audio.sfx("hurt")
	shake.emit(5.0)
	if hp <= 0:
		_die()
		return
	_invuln = 1.3
	_stun = 0.3
	var k: float = 0.55 if kind == "adult" else 1.0 # Pepe barely flinches
	velocity = Vector2(signf(global_position.x - from.x + 0.01) * 150.0 * k, -230.0 * k)


func heal() -> bool:
	if hp >= max_hp:
		return false
	hp += 1
	hp_changed.emit(hp, max_hp)
	return true


## Fell off the counter: lose a life and return to the last checkpoint.
func fall_out() -> void:
	if frozen:
		return
	hp -= 1
	hp_changed.emit(hp, max_hp)
	Audio.sfx("hurt")
	if hp <= 0:
		_die()
		return
	fell.emit()
	global_position = respawn_point
	velocity = Vector2.ZERO
	_dash_t = 0.0
	_bash_t = 0.0
	_pounding = false
	_invuln = 1.5


func _die() -> void:
	frozen = true
	velocity = Vector2(0, -260)
	_sprite.play("hurt")
	died.emit()


## Stops in place holding the card while the world is paused.
func start_reading() -> void:
	velocity = Vector2.ZERO
	_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	_sprite.modulate.a = 1.0
	_sprite.rotation = 0.0
	_sprite.play("read")


func stop_reading() -> void:
	_sprite.process_mode = Node.PROCESS_MODE_INHERIT
	_interact_t = 0.0
	_buffer = 0.0


func celebrate() -> void:
	frozen = true
	_celebrating = true
	_sprite.modulate.a = 1.0


func _animate(on_floor: bool, delta: float) -> void:
	var anim := "idle"
	if _celebrating:
		anim = "celebrate"
	elif hp <= 0 or _stun > 0.0:
		anim = "hurt"
	elif _dash_t > 0.0:
		anim = "dash"
	elif _bash_t > 0.0:
		anim = "bash"
	elif _pounding:
		anim = "pound"
	elif _observe_t > 0.0:
		anim = "observe"
	elif _pushing:
		anim = "push"
	elif _interact_t > 0.0 and on_floor:
		anim = "interact"
	elif _wall_slide:
		anim = "wall"
	elif _gliding:
		anim = "glide"
	elif not on_floor:
		anim = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > stats.speed * 0.7:
		anim = "run"
	elif absf(velocity.x) > 8.0:
		anim = "walk"
	if _sprite.animation != anim:
		_sprite.play(anim)
	# Walk speed follows the real speed, so feet do not slide.
	_sprite.speed_scale = clampf(absf(velocity.x) / stats.speed, 0.6, 1.3) if anim in ["walk", "run"] else 1.0
	_sprite.flip_h = _facing < 0.0
	if _wall_slide:
		_sprite.flip_h = get_wall_normal().x > 0.0
	# Lean into the movement (pivot at the feet).
	var lean := 0.0
	if not frozen and anim in ["walk", "run", "jump", "fall", "glide"]:
		lean = clampf(velocity.x / stats.speed, -1.0, 1.0) * (0.08 if on_floor else 0.05)
	_sprite.rotation = lerpf(_sprite.rotation, lean, minf(1.0, 14.0 * delta))


## Toaster or sponge: shoots the character upward.
func launch(speed: float) -> void:
	velocity.y = -speed
	_pounding = false
	_dash_t = 0.0
	_coyote = 0.0
	_air_jumps = 1 if stats.get("double_jump", false) else 0
	_can_dash = true
	_squash(Vector2(0.7, 1.35))
	_dust.restart()
