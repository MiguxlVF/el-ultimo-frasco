class_name TouchControls
extends CanvasLayer
## On-screen buttons for phones and tablets. They press the same input
## actions as the keyboard, so gameplay code does not know the difference.
## Buttons re-anchor to the corners whenever the screen size changes.

const SCALE := 1.45

var _buttons := {}


func _ready() -> void:
	layer = 20
	for spec in [["left", "move_left"], ["right", "move_right"], ["jump", "jump"], ["action", "action"]]:
		var b := TouchScreenButton.new()
		b.texture_normal = Art.tex("touch_" + spec[0])
		b.action = spec[1]
		b.passby_press = spec[0] in ["left", "right"] # slide a thumb between arrows
		b.scale = Vector2(SCALE, SCALE)
		var shape := CircleShape2D.new()
		shape.radius = 24.0 # a bit larger than the art: easier to hit
		b.shape = shape
		b.shape_centered = true
		add_child(b)
		_buttons[spec[0]] = b
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var s := 40.0 * SCALE
	var pad := 14.0
	var y := vp.y - s - pad
	_buttons.left.position = Vector2(pad, y)
	_buttons.right.position = Vector2(pad + s + 10.0, y)
	_buttons.jump.position = Vector2(vp.x - s - pad, y - 8.0)
	_buttons.action.position = Vector2(vp.x - s * 2.0 - pad - 10.0, y + 4.0)
