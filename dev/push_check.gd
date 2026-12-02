extends SceneTree
## Regression check for Pepe's crate push: while he walks into the crate, the
## crate must advance every physics frame (no stop-and-go) until it hits the wall.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/push_check.gd

var _level: Node
var _crate: Node2D # untyped on purpose: this script compiles before the autoloads exist
var _frames := 0
var _xs: Array[float] = []


func _initialize() -> void:
	_level = load("res://scripts/level/level.gd").new()
	_level.setup({"level": 2})
	root.add_child(_level)


func _physics_process(_delta: float) -> bool:
	_frames += 1
	if _frames == 2: # the input map exists once the Game autoload is ready
		Input.action_press("move_right")
	if not _crate:
		for c in _level.get_children():
			if c.has_method("shove"):
				_crate = c # the first crate: at the start of the level
				break
		return false
	_xs.append(_crate.position.x)
	if _frames < 300: # five seconds
		return false
	Input.action_release("move_right")
	var start := -1
	var stalls := 0
	for i in range(1, _xs.size()):
		var dx := _xs[i] - _xs[i - 1]
		if start < 0 and dx > 0.1:
			start = i
		elif start >= 0 and dx < 0.1 and _xs[i] < 294.0:
			stalls += 1
	var moved := _xs[-1] - _xs[0]
	print("push_check: moved %.1f px, push began at frame %d, stalled frames %d" % [moved, start, stalls])
	quit(0 if start > 0 and moved > 50.0 and stalls == 0 else 1)
	return false
