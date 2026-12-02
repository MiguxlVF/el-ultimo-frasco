extends SceneTree
## Loads every game script with the autoloads in place and reports the ones
## that fail to compile.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/compile_check.gd


func _initialize() -> void:
	var bad := 0
	var files := _scripts("res://scripts")
	for path in files:
		var s: Script = load(path)
		if s == null or not s.can_instantiate():
			printerr("FAILED: ", path)
			bad += 1
	print("compile_check: %d scripts, %d failed" % [files.size(), bad])
	quit(1 if bad > 0 else 0)


func _scripts(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scripts(dir.path_join(d)))
	return out
