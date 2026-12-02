extends SceneTree
## Opens a screen and reports wrapped labels whose box is shorter than their text
## (the last lines get cut off). Run with a window size, for example:
## tools/Godot_v4.7.2-stable_win64_console.exe --path . --resolution 960x720 -s dev/label_fit_check.gd -- --screen=story

var _screen: Node
var _frames := 0


func _initialize() -> void:
	var name := "story"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screen="):
			name = a.trim_prefix("--screen=")
	_screen = load("res://scripts/screens/%s.gd" % name).new()
	_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	if _screen.has_method("setup"):
		_screen.setup({})
	root.add_child(_screen)


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 20:
		return false
	var bad := 0
	for l in _labels(_screen):
		if l.autowrap_mode == TextServer.AUTOWRAP_OFF or not l.is_visible_in_tree() or l.text == "":
			continue
		var need := l.get_line_count()
		var shown := l.get_visible_line_count()
		if shown < need:
			bad += 1
			print("CUT %d/%d lines  size=%s min=%s  '%s'" % [shown, need, l.size, l.get_minimum_size(), l.text.left(40)])
	if OS.get_cmdline_user_args().has("--verbose"):
		for l in _labels(_screen):
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.is_visible_in_tree():
				var p := l.get_parent_control()
				print("rect=%s lines=%d lh=%d parent=%s clip=%s '%s'" % [l.get_global_rect(), l.get_line_count(), l.get_line_height(), p.get_global_rect(), p.clip_contents, l.text.left(24)])
	print("label_fit_check: %d cut labels" % bad)
	quit(1 if bad > 0 else 0)
	return false


func _labels(n: Node) -> Array[Label]:
	var out: Array[Label] = []
	for c in n.get_children():
		if c is Label:
			out.append(c)
		out.append_array(_labels(c))
	return out
