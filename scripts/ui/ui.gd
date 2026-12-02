extends Node
## Retro kitchen UI kit: global theme plus small widget factories.

const INK := Color("1b1a2e")
const TEXT_DARK := Color("3a2a1e")
const GOLD := Color("ffe08a")
const GREEN := Color("b8e05a")


func _ready() -> void:
	# Merge into the engine default theme so every Control uses it, even under
	# Node2D or CanvasLayer parents (those break normal theme inheritance).
	ThemeDB.get_default_theme().merge_with(_build_theme())


func _sbt(key: String, margin: int, content: Vector4) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = Art.tex(key)
	sb.set_texture_margin_all(margin)
	sb.content_margin_left = content.x
	sb.content_margin_top = content.y
	sb.content_margin_right = content.z
	sb.content_margin_bottom = content.w
	return sb


func _build_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	var btn_m := Vector4(16, 6, 16, 9)
	for type in ["Button", "OptionButton"]:
		t.set_stylebox("normal", type, _sbt("ui_btn", 5, btn_m))
		t.set_stylebox("hover", type, _sbt("ui_btn_hover", 5, btn_m))
		t.set_stylebox("pressed", type, _sbt("ui_btn_pressed", 5, btn_m))
		t.set_stylebox("focus", type, _sbt("ui_btn_hover", 5, btn_m))
		var dis := _sbt("ui_btn", 5, btn_m)
		dis.modulate_color = Color(0.6, 0.6, 0.6, 0.8)
		t.set_stylebox("disabled", type, dis)
		for c in ["font_color", "font_focus_color"]:
			t.set_color(c, type, Color.WHITE)
		for c in ["font_hover_color", "font_hover_pressed_color", "font_pressed_color"]:
			t.set_color(c, type, GOLD)
		t.set_color("font_outline_color", type, INK)
		t.set_constant("outline_size", type, 0)
		t.set_font("font", type, PixelFont.get_font())
		t.set_font_size("font_size", type, 15)

	t.set_color("font_color", "Label", Color.WHITE)
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", 4)

	# Panels look like recipe cards: checkered strip and a pin on top.
	var card := _sbt("ui_card_panel", 8, Vector4(14, 16, 14, 12))
	card.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE # keep the checker and stitches even
	card.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	t.set_stylebox("panel", "PanelContainer", card)
	t.set_stylebox("panel", "Panel", _sbt("ui_panel", 6, Vector4(14, 12, 14, 12)))

	var track := StyleBoxFlat.new()
	track.bg_color = Color("5a3420")
	track.set_corner_radius_all(2)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	var fill := track.duplicate()
	fill.bg_color = Color("3a8f8a")
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", Art.tex("ui_seed"))
	t.set_icon("grabber_highlight", "HSlider", Art.tex("ui_seed"))

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.1, 0.1, 0.18, 0.8)
	bar_bg.border_color = INK
	bar_bg.set_border_width_all(1)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("6abf3b")
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", bar_fill)
	t.set_constant("outline_size", "ProgressBar", 0)
	t.set_font_size("font_size", "ProgressBar", 1)

	# Scrollbar: without content margins a flat stylebox is 0 px wide, the bar
	# disappears and long pages look cut off. 8 px makes "there is more" visible.
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.06, 0.04, 0.55)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color("e8b33a")
	grab.set_corner_radius_all(3)
	grab.content_margin_left = 4
	grab.content_margin_right = 4
	grab.content_margin_top = 12
	grab.content_margin_bottom = 12
	t.set_stylebox("scroll", "VScrollBar", sb)
	t.set_stylebox("grabber", "VScrollBar", grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", grab)
	t.set_stylebox("grabber_pressed", "VScrollBar", grab)
	return t


# --- Widget factories -----------------------------------------------------------

## Animated button: grows on hover/focus, plays menu sounds.
func button(text: String, on_press: Callable, min_width: float = 190.0, icon: String = "") -> Button:
	var b := Button.new()
	b.text = text
	if icon != "":
		b.icon = Art.tex("ic_" + icon)
		b.add_theme_constant_override("h_separation", 8)
	b.custom_minimum_size = Vector2(min_width, 30)
	b.focus_mode = Control.FOCUS_ALL
	b.resized.connect(func() -> void: b.pivot_offset = b.size / 2.0)
	var grow := func(on: bool) -> void:
		if on:
			Audio.sfx("ui_move")
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE * (1.06 if on else 1.0), 0.12).set_trans(Tween.TRANS_BACK)
	b.mouse_entered.connect(grow.bind(true))
	b.mouse_exited.connect(grow.bind(false))
	b.focus_entered.connect(grow.bind(true))
	b.focus_exited.connect(grow.bind(false))
	b.pressed.connect(func() -> void:
		Audio.sfx("ui_ok")
		# Quick squish so the press feels physical.
		b.scale = Vector2(0.92, 0.92)
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK)
		on_press.call())
	return b


func label(text: String, size: int = 14, color: Color = Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


## Wrapped dark text for cream panels.
func body(text: String, size: int = 13, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := label(text, size, TEXT_DARK, align)
	l.add_theme_constant_override("outline_size", 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	return l


func panel() -> PanelContainer:
	return PanelContainer.new()


func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


func hbox(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


func margin(all: int) -> MarginContainer:
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, all)
	return m


## Full-screen pixel-art background that covers any aspect ratio.
func background(key: String, dim: float = 0.0) -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = Art.tex(key)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr)
	# Slow "breathing" zoom so menus never look frozen.
	tr.resized.connect(func() -> void: tr.pivot_offset = tr.size / 2.0)
	var tw := tr.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(tr, "scale", Vector2(1.06, 1.06), 9.0)
	tw.tween_property(tr, "scale", Vector2.ONE, 9.0)
	if dim > 0.0:
		var cr := ColorRect.new()
		cr.color = Color(0.06, 0.05, 0.12, dim)
		cr.set_anchors_preset(Control.PRESET_FULL_RECT)
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(cr)
	var vig := TextureRect.new()
	vig.texture = Art.tex("vignette")
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vig)
	root.clip_contents = true
	return root


func texture_rect(tex: Texture2D, scale: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = tex.get_size() * scale
	return tr


## Looping animated sprite usable inside containers.
func sprite_box(frames: SpriteFrames, anim: String, scale: float, box: Vector2) -> Control:
	var c := Control.new()
	c.custom_minimum_size = box
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.scale = Vector2.ONE * scale
	s.play(anim)
	c.add_child(s)
	c.resized.connect(func() -> void: s.position = c.size / 2.0)
	return c


## Screen title on a red ribbon banner.
func ribbon(text: String, size: int = 20) -> Control:
	var center := CenterContainer.new()
	var p := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = Art.tex("ui_ribbon")
	sb.texture_margin_left = 8
	sb.texture_margin_right = 8
	sb.texture_margin_top = 5
	sb.texture_margin_bottom = 5
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 3
	sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	p.add_child(pixel(label(text, size, Color.WHITE), 15 if size < 18 else 20))
	center.add_child(p)
	# Small drop-in when the screen opens.
	p.modulate.a = 0.0
	p.resized.connect(func() -> void: p.pivot_offset = p.size / 2.0)
	var tw := p.create_tween()
	p.scale = Vector2(0.7, 0.7)
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	return center


## Switches a Label to the pixel font. Sizes 10, 15, 20, 30 stay crisp.
func pixel(l: Label, size: int = 15) -> Label:
	l.add_theme_font_override("font", PixelFont.get_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 0)
	return l


## Pixel-font heading. Light colors only: the pixel font has a baked dark
## outline, so dark pixel text turns into blobs. Use `ink` on cream panels.
func heading(text: String, size: int = 15, color: Color = Color.WHITE) -> Label:
	return pixel(label(text, size, color), size)


## One-line dark text for cream panels (regular font, no outline, no wrap).
func ink(text: String, size: int = 12, color: Color = TEXT_DARK, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := label(text, size, color, align)
	l.add_theme_constant_override("outline_size", 0)
	return l
