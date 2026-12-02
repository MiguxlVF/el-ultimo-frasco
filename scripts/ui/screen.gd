class_name Screen
extends Control
## Base for every full-screen menu: fills the viewport and handles "back".


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Called before the screen enters the tree, with the args of Game.goto().
func setup(_args: Dictionary) -> void:
	pass


## Override to react to Esc / B button. Default: return to the main menu.
func on_back() -> void:
	Audio.sfx("ui_back")
	Game.goto("menu")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		on_back()


## Android's back button goes back a screen instead of closing the app.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		on_back()


## Scrollable centered column that never overflows small screens.
func scroll_column(max_width: float = 560.0) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	var center := HBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	sc.add_child(center)
	var m := Ui.margin(14)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.custom_minimum_size.x = 0
	center.add_child(m)
	var col := Ui.vbox(10)
	col.custom_minimum_size.x = 0
	m.add_child(col)
	# Limit the column width on wide screens, fill on narrow ones.
	var fit := func() -> void:
		m.custom_minimum_size.x = minf(max_width, sc.size.x)
		m.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if sc.size.x > max_width else Control.SIZE_EXPAND_FILL
	sc.resized.connect(fit)
	return col
