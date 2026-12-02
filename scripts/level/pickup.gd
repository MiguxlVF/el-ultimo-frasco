class_name Pickup
extends Area2D
## Anything the player touches once: seed, fact card, apple, checkpoint, exit,
## or an interactive kitchen object (fruit bowl, salt shaker, bin).

signal touched(pickup: Pickup)
signal left(pickup: Pickup)

var kind := "seed"
var fact_id := ""
var tex_key := "" # optional texture override (the level 3 doorway)
var used := false
var sprite: Node2D
var _bubble: Sprite2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	add_child(cs)
	match kind:
		"seed", "card", "flag":
			var a := AnimatedSprite2D.new()
			a.sprite_frames = Art.frames(kind)
			a.speed_scale = 0.6
			a.frame = randi() % 2
			a.play()
			sprite = a
			cs.shape.size = Vector2(10, 10) if kind == "seed" else Vector2(14, 16)
			if kind == "flag":
				a.stop()
				a.frame = 0
				a.offset.y = -14
				cs.shape.size = Vector2(12, 28)
				cs.position.y = -14
		"apple":
			sprite = _tex_sprite("apple")
			cs.shape.size = Vector2(10, 10)
		"exit":
			sprite = _tex_sprite(tex_key if tex_key != "" else "exit")
			sprite.offset.y = -22
			cs.shape.size = Vector2(20, 40)
			cs.position.y = -20
		"object":
			sprite = _tex_sprite(fact_id_texture())
			sprite.offset.y = -sprite.texture.get_height() / 2.0
			cs.shape.size = Vector2(36, 24)
			cs.position.y = -12
			_bubble = Sprite2D.new()
			_bubble.texture = Art.tex("bubble")
			_bubble.position.y = -sprite.texture.get_height() - 10
			_bubble.visible = false
			add_child(_bubble)
	add_child(sprite)
	move_child(sprite, 0)
	if kind in ["seed", "card", "apple"]:
		# Gentle bob so collectibles read as collectibles.
		var tw := create_tween().set_loops()
		tw.tween_property(sprite, "position:y", -2.0, 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(sprite, "position:y", 2.0, 0.6).set_trans(Tween.TRANS_SINE)
	body_entered.connect(func(_b: Node2D) -> void: touched.emit(self))
	body_exited.connect(func(_b: Node2D) -> void: left.emit(self))


func fact_id_texture() -> String:
	return {"variety": "bowl", "sodium": "salt", "home_waste": "bin", "storage": "minifridge", "legumes": "beanpot", "ugly_fruit": "ugly_fruit"}.get(fact_id, "bowl")


func _tex_sprite(key: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Art.tex(key)
	return s


func show_bubble(on: bool) -> void:
	if _bubble:
		_bubble.visible = on and not used


## Collect animation: pop up and fade, then free.
func collect() -> void:
	used = true
	set_deferred("monitoring", false)
	var tw := create_tween()
	tw.tween_property(sprite, "position:y", sprite.position.y - 14.0, 0.25).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sprite, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)


func activate_flag() -> void:
	used = true
	(sprite as AnimatedSprite2D).frame = 1
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.1)
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.2)
