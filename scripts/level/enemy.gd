class_name Enemy
extends Node2D
## Kitchen pests. "ant": walks its platform and turns at edges. "fly": hovers
## in a figure-eight. "roach": patrols and charges when it sees the player.
## "wasp": rises and falls in a column. "snail": crawls very slowly. All can be stomped.

var kind := "ant"
var min_x := 0.0
var max_x := 0.0
var speed := 32.0
var target: Node2D
var _dir := 1.0
var _t := 0.0
var _home := Vector2.ZERO
var _sprite: AnimatedSprite2D
var _area: Area2D
var _dead := false
var _charge := 0.0


func _ready() -> void:
	_home = position
	_t = randf() * TAU
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = Art.frames(kind)
	_sprite.play()
	_sprite.speed_scale = {"ant": 1.5, "roach": 2.5, "snail": 0.6}.get(kind, 3.0)
	add_child(_sprite)
	_area = Area2D.new()
	_area.collision_layer = 4
	_area.collision_mask = 0
	_area.add_to_group("enemy")
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = {"ant": Vector2(14, 8), "roach": Vector2(14, 7), "snail": Vector2(14, 9)}.get(kind, Vector2(12, 10))
	_area.add_child(cs)
	add_child(_area)
	if kind in ["ant", "roach", "snail"]:
		_sprite.offset.y = -5
		_area.position.y = -5
	if kind == "roach":
		speed = 40.0
	elif kind == "snail":
		speed = 12.0


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_t += delta
	match kind:
		"ant", "roach", "snail":
			var v := speed
			if kind == "roach" and target and is_instance_valid(target):
				# Sees the player on its level and close ahead: charge!
				var d := target.global_position - global_position
				if absf(d.y) < 20.0 and absf(d.x) < 90.0 and signf(d.x) == _dir:
					_charge = 0.6
				_charge = maxf(0.0, _charge - delta)
				if _charge > 0.0:
					v = 115.0
			if kind == "roach":
				_sprite.speed_scale = 5.0 if v > 100.0 else 2.5
			position.x += _dir * v * delta
			if position.x > max_x:
				position.x = max_x
				_dir = -1.0
			elif position.x < min_x:
				position.x = min_x
				_dir = 1.0
			_sprite.flip_h = _dir < 0.0
		"wasp":
			position = _home + Vector2(sin(_t * 0.7) * 10.0, sin(_t * 1.6) * 34.0)
			_sprite.flip_h = cos(_t * 0.7) < 0.0
		_:
			var prev := position.x
			position = _home + Vector2(sin(_t * 0.9) * 40.0, sin(_t * 1.8) * 12.0)
			_sprite.flip_h = position.x < prev


func stomp() -> void:
	if _dead:
		return
	_dead = true
	_area.set_deferred("monitorable", false)
	Audio.sfx("stomp")
	_sprite.stop()
	_sprite.flip_v = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y - 12.0, 0.15)
	tw.tween_property(self, "position:y", position.y + 120.0, 0.5)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)
