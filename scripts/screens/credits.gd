extends Screen
## CRÉDITOS: slowly scrolling credits; scroll by hand or skip with VOLVER.

const SPEED := 16.0 # base pixels per second, the same on any monitor

var _scroll: ScrollContainer
var _auto := true
var _pos := 0.0 # fractional scroll: 1 px per frame would be 144 px/s at 144 Hz


func _ready() -> void:
	add_child(Ui.background("bg_street", 0.5))
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_scroll)
	var col := Ui.vbox(6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(col)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 300
	col.add_child(spacer)
	col.add_child(Ui.label("EL ÚLTIMO FRASCO", 28, Ui.GREEN))
	col.add_child(Ui.label("Aventura entre sabores", 14, Ui.GOLD))
	col.add_child(Ui.sprite_box(Art.pickle_frames("young"), "celebrate", 2.0, Vector2(60, 64)))
	for section in Content.CREDITS:
		var gap := Control.new()
		gap.custom_minimum_size.y = 14
		col.add_child(gap)
		col.add_child(Ui.heading(section[0], 15, Ui.GOLD))
		for line in section[1]:
			var l := Ui.label(line, 15)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(l)
	var end := Control.new()
	end.custom_minimum_size.y = 260
	col.add_child(end)

	var back := Ui.button("VOLVER", on_back, 120, "back")
	add_child(back)
	back.anchor_left = 1.0
	back.anchor_top = 1.0
	back.anchor_right = 1.0
	back.anchor_bottom = 1.0
	back.offset_left = -134
	back.offset_top = -46
	back.offset_right = -12
	back.offset_bottom = -12
	back.call_deferred("grab_focus")
	_scroll.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton or e is InputEventScreenDrag:
			_auto = false)


func _process(delta: float) -> void:
	if _auto:
		_pos += SPEED * delta
		_scroll.scroll_vertical = int(_pos)
