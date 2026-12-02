extends SceneTree
## Dev tool: renders the app icons (Pepín in front of the jar on a green tile)
## into assets/icons/ for Android, the web app and the project icon.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/make_icons.gd


func _initialize() -> void:
	var art: Node = root.get_node("Art")
	DirAccess.make_dir_recursive_absolute("res://assets/icons")
	var base := _compose(art, 64)
	for size in [512, 432, 192, 180, 144]:
		var img: Image = base.duplicate()
		img.resize(size, size, Image.INTERPOLATE_NEAREST)
		img.save_png("res://assets/icons/icon_%d.png" % size)
	# Android adaptive icon: foreground without the tile, plain background.
	var fg := _compose(art, 64, false)
	fg.resize(432, 432, Image.INTERPOLATE_NEAREST)
	fg.save_png("res://assets/icons/adaptive_fg_432.png")
	var bgi := Image.create_empty(432, 432, false, Image.FORMAT_RGBA8)
	bgi.fill(Color("2f7d32"))
	bgi.save_png("res://assets/icons/adaptive_bg_432.png")
	print("make_icons: done")
	quit()


## 64x64 pixel icon: rounded green tile, the jar, Pepín celebrating.
func _compose(art: Node, n: int, tile := true) -> Image:
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	if tile:
		for y in n:
			for x in n:
				var cx := clampf(x, 6, n - 7)
				var cy := clampf(y, 6, n - 7)
				if Vector2(x - cx, y - cy).length() <= 6.0:
					var t := float(y) / n
					img.set_pixel(x, y, Color("6abf3b").lerp(Color("1e4d2b"), t))
	var jar: Image = art.tex("jar").get_image()
	jar.convert(Image.FORMAT_RGBA8)
	var j := jar.duplicate()
	j.resize(jar.get_width() * 2, jar.get_height() * 2, Image.INTERPOLATE_NEAREST)
	img.blend_rect(j, Rect2i(Vector2i.ZERO, j.get_size()), Vector2i(n - j.get_width() - 4, n - j.get_height() - 6))
	var pep: Image = art.pickle_frames("young").get_frame_texture("celebrate", 0).get_image()
	pep.convert(Image.FORMAT_RGBA8)
	var p := pep.duplicate()
	p.resize(pep.get_width() * 2, pep.get_height() * 2, Image.INTERPOLATE_NEAREST)
	img.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(2, n - p.get_height() - 3))
	return img
