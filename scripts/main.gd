extends Node
## Root node: owns the current screen and the fade between screens.
## Dev flags (after "--"): --screen=NAME --arg=key:value --wait=SECONDS --shot=FILE --hold=action,action

const SCREENS := {
	"menu": preload("res://scripts/screens/main_menu.gd"),
	"settings": preload("res://scripts/screens/settings.gd"),
	"story": preload("res://scripts/screens/story.gd"),
	"credits": preload("res://scripts/screens/credits.gd"),
	"ods2": preload("res://scripts/screens/ods2.gd"),
	"intro": preload("res://scripts/screens/intro.gd"),
	"lesson": preload("res://scripts/screens/lesson.gd"),
	"level": preload("res://scripts/level/level.gd"),
	"level_end": preload("res://scripts/screens/level_end.gd"),
	"outro": preload("res://scripts/screens/outro.gd"),
	"chapter": preload("res://scripts/screens/chapter.gd"),
	"ending": preload("res://scripts/screens/ending.gd"),
}

var current: Node
var _fade: ColorRect
var _busy := false
var _iris: ShaderMaterial

## Screen transition: a pixelated circle that closes and opens like a jar lid.
const IRIS_SHADER := """
shader_type canvas_item;
uniform float radius = 1.2;
uniform float aspect = 1.7778;
void fragment() {
	vec2 uv = floor(UV * vec2(160.0, 90.0)) / vec2(160.0, 90.0);
	vec2 d = (uv - vec2(0.5)) * vec2(aspect, 1.0);
	if (length(d) < radius) { discard; }
	COLOR = vec4(0.106, 0.102, 0.18, 1.0);
}
"""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.main = self
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color("1b1a2e")
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = IRIS_SHADER
	_iris = ShaderMaterial.new()
	_iris.shader = sh
	_iris.set_shader_parameter("radius", 0.0)
	_fade.material = _iris
	layer.add_child(_fade)
	var dev := _dev_args()
	change_screen(dev.get("screen", "menu"), dev.get("args", {}))
	if dev.has("shot"):
		_dev_run(dev)


func change_screen(name: String, args: Dictionary = {}) -> void:
	if _busy:
		return
	_busy = true
	_iris.set_shader_parameter("aspect", _fade.size.x / maxf(_fade.size.y, 1.0))
	var tw := create_tween()
	tw.tween_method(_set_iris, _iris.get_shader_parameter("radius"), 0.0, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await tw.finished
	Audio.sfx("pop", 0.7)
	get_tree().paused = false
	if current:
		current.queue_free()
	current = SCREENS[name].new()
	current.process_mode = Node.PROCESS_MODE_PAUSABLE # main runs ALWAYS; gameplay must pause
	current.setup(args)
	add_child(current)
	tw = create_tween()
	tw.tween_interval(0.08)
	tw.tween_method(_set_iris, 0.0, 1.2, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_busy = false


func _set_iris(r: float) -> void:
	_iris.set_shader_parameter("radius", r)


# --- Dev automation (used to capture screenshots during development) ----------------

func _dev_args() -> Dictionary:
	var out := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		if kv.size() < 2:
			continue
		if kv[0] == "arg":
			var p := kv[1].split(":")
			out["args"] = out.get("args", {})
			out["args"][p[0]] = int(p[1]) if p[1].is_valid_int() else p[1]
		else:
			out[kv[0]] = kv[1]
	return out


func _dev_run(dev: Dictionary) -> void:
	for action in dev.get("hold", "").split(",", false):
		_dev_press(action, true)
	# --seq=action:start:end,... presses each action between two times (seconds).
	# Sent as input events, so menus and the pause key react like to a real key.
	for step in dev.get("seq", "").split(",", false):
		var p: PackedStringArray = step.split(":")
		get_tree().create_timer(float(p[1])).timeout.connect(_dev_press.bind(p[0], true))
		get_tree().create_timer(float(p[2])).timeout.connect(_dev_press.bind(p[0], false))
	await get_tree().create_timer(float(dev.get("wait", "2"))).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://dev/" + dev.shot + ".png")
	get_tree().quit()


func _dev_press(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)
