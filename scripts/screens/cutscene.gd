class_name Cutscene
extends Screen
## Base for scripted cinematics. Shots are drawn on a 320x180 `stage` scaled to
## fit any screen, framed by cinematic black bars. Dialogue boxes show the
## speaker's portrait. Captions advance with a tap, click, Space/Enter or by
## themselves. SALTAR skips to `next_screen`.

const W := 320.0
const H := 180.0
const BOX_H := 104.0 # space reserved for the dialogue box: speaker + three lines (base pixels)

var stage: Node2D
var next_screen := "menu"
var next_args := {}
var _caption: Label
var _speaker: Label
var _name_tag: PanelContainer
var _portrait: TextureRect
var _portrait_frame: PanelContainer
var _caption_box: PanelContainer
var _more: Label
var _advance := false
var _done := false
var _shade: ColorRect
var _bar_top: ColorRect
var _bar_bottom: ColorRect
var _holder: Control


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("0e0d18")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var holder := Control.new()

	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.clip_contents = true
	_holder = holder
	add_child(holder)
	stage = Node2D.new()
	holder.add_child(stage)

	# Vignette over the picture for a warmer, filmic look.
	var vig := TextureRect.new()
	vig.texture = Art.tex("vignette")
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)

	for i in 2:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(b)
		if i == 0:
			_bar_top = b
		else:
			_bar_bottom = b

	_shade = ColorRect.new()
	_shade.color = Color("0e0d18")
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)

	_build_box()
	var skip := Ui.button("SALTAR >>", finish, 100)
	skip.focus_mode = Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size", 12)
	add_child(skip)
	skip.anchor_left = 1.0
	skip.anchor_right = 1.0
	skip.offset_left = -112
	skip.offset_right = -8
	skip.offset_top = 6
	skip.offset_bottom = 32
	resized.connect(_fit)
	_fit()
	run()


func _build_box() -> void:
	_caption_box = PanelContainer.new()
	_caption_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxTexture.new()
	sb.texture = Art.tex("ui_toast")
	sb.set_texture_margin_all(8)
	sb.set_content_margin_all(10)
	sb.content_margin_top = 14
	_caption_box.add_theme_stylebox_override("panel", sb)
	add_child(_caption_box)
	var row := Ui.hbox(10)
	_caption_box.add_child(row)
	_portrait_frame = PanelContainer.new()
	var pf := StyleBoxTexture.new()
	pf.texture = Art.tex("ui_btn")
	pf.set_texture_margin_all(4)
	pf.set_content_margin_all(3)
	_portrait_frame.add_theme_stylebox_override("panel", pf)
	_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_portrait_frame)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(44, 44)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_frame.add_child(_portrait)
	var cv := Ui.vbox(2)
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(cv)
	# The speaker's name sits on a wooden tag over the top edge of the box.
	_name_tag = PanelContainer.new()
	_name_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := StyleBoxTexture.new()
	tag.texture = Art.tex("ui_plaque")
	tag.set_texture_margin_all(4)
	tag.content_margin_left = 10
	tag.content_margin_right = 10
	tag.content_margin_top = 3
	tag.content_margin_bottom = 4
	_name_tag.add_theme_stylebox_override("panel", tag)
	add_child(_name_tag)
	_speaker = Ui.pixel(Ui.label("", 15, Ui.GOLD, HORIZONTAL_ALIGNMENT_LEFT), 15)
	_name_tag.add_child(_speaker)
	_caption = Ui.label("", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_child(_caption)
	_more = Ui.label(">>", 12, Ui.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	cv.add_child(_more)
	_caption_box.modulate.a = 0.0


func _fit() -> void:
	var avail := Vector2(size.x, size.y - BOX_H)
	var s := minf(avail.x / W, avail.y / H)
	stage.scale = Vector2(s, s)
	stage.position = Vector2.ZERO
	_holder.position = (avail - Vector2(W, H) * s) / 2.0
	_holder.size = Vector2(W, H) * s
	var bar_h := 10.0 * s
	_bar_top.position = Vector2(0, _holder.position.y)
	_bar_top.size = Vector2(size.x, bar_h)
	_bar_bottom.position = Vector2(0, _holder.position.y + H * s - bar_h)
	_bar_bottom.size = Vector2(size.x, bar_h)
	_caption_box.position = Vector2(10, size.y - BOX_H + 2)
	_caption_box.size = Vector2(size.x - 20, BOX_H - 8)


## Override with the scripted sequence (use `await`).
func run() -> void:
	pass


func finish() -> void:
	if _done:
		return
	_done = true
	Game.goto(next_screen, next_args)


func on_back() -> void:
	finish()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_advance = true


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		_advance = true


func _process(_delta: float) -> void:
	_more.modulate.a = 1.0 if int(Time.get_ticks_msec() / 400) % 2 == 0 else 0.2
	# Long lines on narrow screens make the box taller: grow it upward, never off screen.
	_caption_box.position.y = size.y - _caption_box.size.y - 6.0
	_name_tag.visible = _speaker.text != "" and _caption_box.modulate.a > 0.0
	_name_tag.position = _caption_box.position + Vector2(_portrait_frame.size.x + 26.0 if _portrait_frame.visible else 14.0, -_name_tag.size.y + 8.0)


# --- Helpers for shots ----------------------------------------------------------

func clear() -> void:
	hide_caption()
	for c in stage.get_children():
		c.queue_free()


func bg(key: String) -> Sprite2D:
	return sprite(Art.tex(key), Vector2(W, H) / 2.0)


func sprite(tex: Texture2D, pos: Vector2, scale: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = pos
	s.scale = Vector2(scale, scale)
	stage.add_child(s)
	return s


## Human or pickle that stands with its feet at `pos`.
func actor(tex: Texture2D, pos: Vector2, scale: float = 1.0) -> Sprite2D:
	var s := sprite(tex, pos, scale)
	s.offset = Vector2(0, -tex.get_height() / 2.0)
	return s


## Animated pickle with its feet at `pos`.
func pickle(kind: String, pos: Vector2, scale: float = 1.0, anim: String = "idle") -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = Art.pickle_frames(kind)
	s.offset = Vector2(0, -Art.FH / 2.0)
	s.position = pos
	s.scale = Vector2(scale, scale)
	s.play(anim)
	stage.add_child(s)
	if kind == "grandpa":
		Art.attach_umbrella(s)
	return s


func text(t: String, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 3)
	stage.add_child(l)
	return l


## Moves an actor to x while alternating its two walk frames.
func walk(s: Sprite2D, frames: Array, to_x: float, dur: float) -> void:
	s.create_tween().tween_property(s, "position:x", to_x, dur)
	# Steps run on a tween owned by the actor, so skipping the scene stops them too.
	var steps := s.create_tween()
	for i in int(dur / 0.18):
		steps.tween_callback(func() -> void:
			s.texture = frames[i % 2]
			s.offset.y = -s.texture.get_height() / 2.0 - (1 if i % 2 == 0 else 0))
		steps.tween_interval(0.18)
	s.flip_h = to_x < s.position.x


## Slow camera move over a picture (Ken Burns): pans and zooms a sprite.
func drift(s: Node2D, to_pos: Vector2, to_scale: float, dur: float) -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(s, "position", to_pos, dur)
	tw.parallel().tween_property(s, "scale", Vector2(to_scale, to_scale), dur)


## Particles helper: twinkles, bubbles, sparkles or fireflies inside a rectangle.
func particles(kind: String, rect: Rect2, amount: int = 16) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = rect.get_center()
	p.amount = amount
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = rect.size / 2.0
	p.gravity = Vector2.ZERO
	p.lifetime = 2.0
	p.preprocess = 2.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	match kind:
		"bubbles":
			p.direction = Vector2(0, -1)
			p.spread = 10.0
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 14.0
			p.color = Color(0.85, 1.0, 0.8, 0.7)
		"sparkle":
			p.lifetime = 0.8
			p.spread = 180.0
			p.initial_velocity_min = 5.0
			p.initial_velocity_max = 15.0
			p.color = Color(1.0, 0.95, 0.6, 1.0)
		"fireflies":
			p.lifetime = 4.0
			p.spread = 180.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 6.0
			p.color = Color(1.0, 0.85, 0.4, 0.8)
		_: # twinkle (stars, city lights)
			p.lifetime = 1.5
			p.initial_velocity_max = 0.0
			p.color = Color(1, 1, 0.9, 0.9)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0))
	ramp.add_point(0.3, Color(1, 1, 1, 1))
	ramp.set_color(ramp.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = ramp
	stage.add_child(p)
	return p


## Big centered title on black, e.g. chapter names.
func title_card(title: String, subtitle: String = "") -> void:
	if _done:
		return
	clear()
	var t := text(title, Vector2(0, 62), 20, Ui.GREEN)
	Ui.pixel(t, 20)
	t.size = Vector2(W, 20)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var s := text(subtitle, Vector2(0, 90), 10, Ui.GOLD)
	Ui.pixel(s, 10)
	s.size = Vector2(W, 14)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.modulate.a = 0.0
	s.modulate.a = 0.0
	await fade(0.0, 0.2)
	var tw := create_tween()
	tw.tween_property(t, "modulate:a", 1.0, 0.6)
	tw.tween_property(s, "modulate:a", 1.0, 0.5)
	await wait(2.2)
	await fade(1.0, 0.4)


func fade(to_alpha: float, dur: float = 0.5) -> void:
	var tw := create_tween()
	tw.tween_property(_shade, "color:a", to_alpha, dur)
	await tw.finished


## Brief tint over the whole picture (night, lamp light...).
func tint(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.size = Vector2(W, H)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(r)
	return r


func wait(t: float) -> void:
	if not _done:
		await get_tree().create_timer(t).timeout


## Dialogue box with typewriter text. `portrait` shows the speaker's face.
func say(t: String, speaker: String = "", portrait: Texture2D = null) -> void:
	if _done:
		return
	_speaker.text = speaker
	_portrait.texture = portrait
	_portrait_frame.visible = portrait != null
	_caption.text = t
	_caption.visible_ratio = 0.0
	_caption_box.modulate.a = 1.0
	var type_time := t.length() * 0.025
	var tw := create_tween()
	tw.tween_property(_caption, "visible_ratio", 1.0, type_time)
	_advance = false
	var limit := type_time + 1.8 + t.length() * 0.035
	var elapsed := 0.0
	while elapsed < limit and not _done:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if _advance:
			_advance = false
			if _caption.visible_ratio < 1.0:
				tw.kill()
				_caption.visible_ratio = 1.0
			else:
				break
	Audio.sfx("ui_move")


func hide_caption() -> void:
	_caption_box.modulate.a = 0.0
