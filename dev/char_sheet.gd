extends SceneTree
## Dev tool: the three pickles (main poses), the umbrella and the human family,
## enlarged into dev/char_sheet.png to review character art.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/char_sheet.gd

const SCALE := 6
const CELL := Vector2i(34, 48)


func _initialize() -> void:
	var art: Node = root.get_node("Art")
	var rows: Array = []
	for kind in ["young", "adult", "grandpa"]:
		var row: Array[Image] = []
		for anim in ["idle", "walk", "run", "jump", "glide", "observe", "read", "celebrate", "hurt"]:
			row.append(art.pickle_frames(kind).get_frame_texture(anim, 0).get_image())
		row.append(art.portrait(kind).get_image())
		rows.append(row)
	var extra: Array[Image] = []
	if art.has_method("_draw_umbrella"):
		extra.append(art.tex("umbrella").get_image())
	rows.append(extra)
	for kind in ["mom", "dad", "girl"]:
		var row: Array[Image] = []
		for mood in ["calm", "worried", "smile"]:
			row.append(art.human(kind, 0, mood, false).get_image())
		row.append(art.human(kind, 1, "calm", kind == "dad").get_image())
		row.append(art.human_portrait(kind).get_image())
		rows.append(row)
	var sheet := Image.create_empty(10 * CELL.x * SCALE, rows.size() * CELL.y * SCALE, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("8a8aa0"))
	for r in rows.size():
		for c in (rows[r] as Array).size():
			var img: Image = rows[r][c]
			img.convert(Image.FORMAT_RGBA8)
			img.resize(img.get_width() * SCALE, img.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
			sheet.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(c * CELL.x, r * CELL.y) * SCALE)
	sheet.save_png("res://dev/char_sheet.png")
	print("char_sheet: saved")
	quit()
