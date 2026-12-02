extends SceneTree
## Dev tool: renders every procedural sprite into one PNG to review the art.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/contact_sheet.gd

const SCALE := 3


func _init() -> void:
	var art: Node = load("res://scripts/autoload/art.gd").new()
	var images: Array[Image] = []
	for kind in ["young", "adult", "grandpa"]:
		var sf: SpriteFrames = art.pickle_frames(kind)
		for anim in sf.get_animation_names():
			for i in sf.get_frame_count(anim):
				images.append(sf.get_frame_texture(anim, i).get_image())
	for kind in ["ant", "fly", "seed", "card", "drip", "flag"]:
		var sf: SpriteFrames = art.frames(kind)
		for i in 2:
			images.append(sf.get_frame_texture("default", i).get_image())
	for key in ["apple", "jar", "exit", "bowl", "salt", "bin", "bubble", "t_counter", "t_cabinet_h", "t_steel",
			"t_shelf", "t_box", "t_grater", "t_board", "d_jar", "d_bottle", "d_plant", "ui_panel", "ui_btn",
			"ui_btn_hover", "ui_heart", "ui_heart_empty", "touch_jump"]:
		images.append(art.tex(key).get_image())
	for kind in ["mom", "dad", "girl"]:
		for mood in ["calm", "worried", "smile"]:
			images.append(art.human(kind, 0, mood, kind == "dad").get_image())

	var cols := 16
	var cell := 48
	var rows := ceili(images.size() / float(cols))
	var sheet := Image.create_empty(cols * cell * SCALE, rows * cell * SCALE + 180 * SCALE, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("3a3a50"))
	for i in images.size():
		var img: Image = images[i]
		img.resize(img.get_width() * SCALE, img.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(i % cols, i / cols) * cell * SCALE)
	var y0 := rows * cell * SCALE
	var x := 0
	for key in ["bg_kitchen", "bg_market", "bg_street", "bg_home"]:
		var bg: Image = art.tex(key).get_image()
		sheet.blit_rect(bg, Rect2i(Vector2i.ZERO, bg.get_size()), Vector2i(x, y0))
		x += 322
	sheet.save_png("res://dev/contact_sheet.png")
	print("sprites: ", images.size())
	art.free()
	quit()
