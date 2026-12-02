extends SceneTree
## Renders every music track, sound effect and the fridge hum once and saves
## them to assets/audio/ (compressed resources). Run again after changing music.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/bake_audio.gd


func _initialize() -> void:
	var audio: Node = root.get_node("Audio")
	DirAccess.make_dir_recursive_absolute("res://assets/audio")
	var n := 0
	for name in audio.TRACKS:
		_save(audio._render_track(audio.TRACKS[name]), name)
		n += 1
	for name in audio.SFX_NAMES:
		_save(audio._render_sfx(name), name)
		n += 1
	_save(audio._render_hum(), "_hum")
	print("bake_audio: %d sounds saved" % (n + 1))
	quit()


func _save(stream: AudioStreamWAV, name: String) -> void:
	var err := ResourceSaver.save(stream, "res://assets/audio/%s.res" % name, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		printerr("bake_audio: could not save ", name, " (", err, ")")
