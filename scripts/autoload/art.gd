extends Node
## Procedural pixel-art generator ("Brine" palette).
## Every sprite, tile, background and UI frame is drawn here in code, so the
## game ships with original art and no third-party assets. Results are cached.

# --- Palette -----------------------------------------------------------------
const INK := Color("1b1a2e")
const INK2 := Color("2e2f4a")
const WHITE := Color("fbf7ee")
const CREAM := Color("e9d8b4")
const CREAM_D := Color("c9b48a")
const CREAM_DD := Color("a08a64")
const GREEN_DD := Color("14361d")
const GREEN_D := Color("1e4d2b")
const GREEN := Color("2f7d32")
const GREEN_L := Color("6abf3b")
const LIME := Color("b8e05a")
const SAGE_D := Color("5e7a45")
const SAGE := Color("8fae6a")
const SAGE_L := Color("c9d99a")
const WOOD_D := Color("5a3420")
const WOOD := Color("8a5530")
const WOOD_L := Color("c98d55")
const WOOD_LL := Color("e2b27a")
const STEEL_D := Color("5b6675")
const STEEL := Color("9aa6b2")
const STEEL_L := Color("d4dde5")
const TEAL_D := Color("23615e")
const TEAL := Color("3a8f8a")
const TEAL_L := Color("7cc6bd")
const RED_D := Color("8e2a22")
const RED := Color("d94a3a")
const RED_L := Color("f08a6a")
const BLUE_D := Color("27407a")
const BLUE := Color("3f6fc4")
const SKY := Color("9ad7f0")
const GOLD_D := Color("a8741a")
const GOLD := Color("e8b33a")
const GOLD_L := Color("ffe08a")
const AMBER := Color("ffd27a")
const PLUM := Color("6b3a6e")
const PLUM_L := Color("9a5ca0")
const NIGHT := Color("2a3557")
const NIGHT_D := Color("1a2140")
const ORANGE := Color("f28b30")
const GLASS := Color(0.70, 0.92, 0.90, 0.40)
const BRINE := Color(0.60, 0.80, 0.35, 0.45)

const FW := 24 # character frame width
const FH := 28 # character frame height

const PICKLES := {
	"young": {"w": 9, "h": 13, "legs": 3, "body": GREEN_L, "dark": GREEN, "light": LIME, "shoe": RED},
	"adult": {"w": 11, "h": 17, "legs": 3, "body": GREEN, "dark": GREEN_D, "light": GREEN_L, "shoe": WOOD_D},
	"grandpa": {"w": 11, "h": 15, "legs": 2, "body": SAGE, "dark": SAGE_D, "light": SAGE_L, "shoe": PLUM},
}

# Animation table shared by the three pickles: name -> [fps, loop, poses].
const ANIMS := {
	"idle": [3, true, [{}, {"bob": 1, "arm_b": Vector2i(-1, 3), "arm_f": Vector2i(1, 3)}, {"bob": 1, "arm_b": Vector2i(-1, 3), "arm_f": Vector2i(1, 3)}, {"eyes": "closed"}]],
	"walk": [8, true, [
		{"fb": -2, "ff": 2, "arm_b": Vector2i(1, 4), "arm_f": Vector2i(-1, 4)},
		{"lf": 1, "bob": -1},
		{"fb": 2, "ff": -2, "arm_b": Vector2i(-2, 3), "arm_f": Vector2i(2, 3)},
		{"lb": 1, "bob": -1}]],
	"run": [12, true, [
		{"fb": -3, "ff": 3, "lean": 1, "mouth": "open", "arm_b": Vector2i(2, 2), "arm_f": Vector2i(-2, 3)},
		{"fb": -1, "ff": 1, "lf": 2, "bob": -1, "lean": 1, "mouth": "open"},
		{"fb": 3, "ff": -3, "lean": 1, "mouth": "open", "arm_b": Vector2i(-3, 2), "arm_f": Vector2i(3, 1)},
		{"fb": 1, "ff": -1, "lb": 2, "bob": -1, "lean": 1, "mouth": "open"}]],
	"jump": [1, false, [{"lb": 2, "lf": 3, "fb": -1, "ff": 2, "arm_b": Vector2i(-2, -3), "arm_f": Vector2i(2, -4), "mouth": "o", "bob": -1}]],
	"fall": [8, true, [
		{"fb": -2, "ff": 2, "arm_b": Vector2i(-3, -4), "arm_f": Vector2i(3, -4), "eyes": "wide", "mouth": "o"},
		{"fb": -1, "ff": 1, "arm_b": Vector2i(-3, -3), "arm_f": Vector2i(3, -5), "eyes": "wide", "mouth": "o"}]],
	"hurt": [1, false, [{"eyes": "hurt", "mouth": "open", "arm_b": Vector2i(-3, -1), "arm_f": Vector2i(3, -1), "squash": -1, "fb": -2, "ff": 2}]],
	"interact": [4, false, [{"arm_f": Vector2i(4, 0)}, {"arm_f": Vector2i(5, -1), "eyes": "wide"}]],
	"celebrate": [6, true, [
		{"eyes": "happy", "mouth": "open", "arm_b": Vector2i(-2, -5), "arm_f": Vector2i(2, -5), "bob": -2, "lb": 1, "lf": 1},
		{"eyes": "happy", "mouth": "smile", "arm_b": Vector2i(-3, -4), "arm_f": Vector2i(3, -4)}]],
	"wall": [1, false, [{"arm_f": Vector2i(1, -5), "arm_b": Vector2i(-1, -4), "mouth": "flat", "ff": 1}]],
	"glide": [6, true, [{"umbrella": true, "arm_f": Vector2i(0, -6), "fb": -1, "ff": 1}, {"umbrella": true, "arm_f": Vector2i(0, -6), "ff": 2}]],
	# Pepe's abilities: pushing crates and the ground pound.
	"push": [6, true, [
		{"lean": 1, "arm_f": Vector2i(3, 0), "arm_b": Vector2i(3, 1), "fb": -3, "ff": 1, "mouth": "flat"},
		{"lean": 1, "arm_f": Vector2i(3, 0), "arm_b": Vector2i(3, 1), "fb": -1, "ff": 2, "lb": 1, "mouth": "flat", "bob": -1}]],
	"pound": [1, false, [{"lb": 2, "lf": 2, "fb": -1, "ff": 1, "arm_b": Vector2i(-3, -5), "arm_f": Vector2i(3, -5), "eyes": "hurt", "mouth": "flat", "squash": -1}]],
	"bash": [10, true, [
		{"lean": 2, "arm_f": Vector2i(4, -1), "arm_b": Vector2i(3, 0), "fb": -3, "ff": 2, "mouth": "open", "eyes": "hurt"},
		{"lean": 2, "arm_f": Vector2i(4, 0), "arm_b": Vector2i(3, 1), "fb": -1, "ff": 3, "lb": 1, "mouth": "open", "eyes": "hurt", "bob": -1}]],
	# Pepín's dash: stretched forward, arms back.
	"dash": [1, false, [{"lean": 2, "fb": -4, "ff": 2, "lb": 1, "lf": 1, "arm_b": Vector2i(-4, 1), "arm_f": Vector2i(-3, 2), "eyes": "wide", "mouth": "flat"}]],
	# The grandpa shades his eyes and looks around.
	"observe": [2, true, [
		{"arm_f": Vector2i(-1, -6), "eyes": "wide", "mouth": "o", "nocane": true},
		{"arm_f": Vector2i(-1, -6), "eyes": "open", "mouth": "o", "nocane": true, "bob": 1}]],
	# Holding a fact card and reading it (used while an info card is open).
	"read": [2, true, [
		{"card": true, "eyes": "down", "mouth": "o", "arm_f": Vector2i(3, 0), "arm_b": Vector2i(2, 1)},
		{"card": true, "eyes": "down", "mouth": "flat", "arm_f": Vector2i(3, 0), "arm_b": Vector2i(2, 1), "bob": 1},
		{"card": true, "eyes": "down", "mouth": "o", "arm_f": Vector2i(3, 0), "arm_b": Vector2i(2, 1)},
		{"card": true, "eyes": "closed", "mouth": "smile", "arm_f": Vector2i(3, 0), "arm_b": Vector2i(2, 1)}]],
}

var _cache: Dictionary = {}


# --- Public API ----------------------------------------------------------------

## Returns a cached texture. `key` maps to a `_draw_<key>()` function.
func tex(key: String) -> Texture2D:
	if not _cache.has(key):
		var img: Image = call("_draw_" + key)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


## Builds (once) the SpriteFrames of one pickle: "young", "adult" or "grandpa".
func pickle_frames(kind: String) -> SpriteFrames:
	var key := "pf_" + kind
	if _cache.has(key):
		return _cache[key]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for anim in ANIMS:
		var spec: Array = ANIMS[anim]
		sf.add_animation(anim)
		sf.set_animation_speed(anim, spec[0])
		sf.set_animation_loop(anim, spec[1])
		for pose in spec[2]:
			sf.add_frame(anim, ImageTexture.create_from_image(_pickle(kind, pose)))
	_cache[key] = sf
	return sf


## Head-and-shoulders crop of a pickle, used for the HUD and dialogs.
func portrait(kind: String) -> Texture2D:
	var key := "portrait_" + kind
	if not _cache.has(key):
		var at := AtlasTexture.new()
		at.atlas = pickle_frames(kind).get_frame_texture("idle", 0)
		at.region = Rect2(4, 4, 16, 16)
		_cache[key] = at
	return _cache[key]


## Two-frame animations for enemies and pickups.
func frames(kind: String) -> SpriteFrames:
	var key := "fr_" + kind
	if _cache.has(key):
		return _cache[key]
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", 6)
	for i in 2:
		sf.add_frame("default", ImageTexture.create_from_image(call("_frame_" + kind, i)))
	_cache[key] = sf
	return sf


## Human family members for the cinematics: "mom", "dad", "girl".
## mood: "calm", "worried" or "smile". frame 0/1 alternates the legs.
func human(kind: String, frame: int = 0, mood: String = "calm", bag: bool = false) -> Texture2D:
	var key := "h_%s_%d_%s_%s" % [kind, frame, mood, bag]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(_human(kind, frame, mood, bag))
	return _cache[key]


## Single-frame pickle image for cinematics and menus.
func pickle_pose(kind: String, anim: String = "idle", frame: int = 0) -> Texture2D:
	return pickle_frames(kind).get_frame_texture(anim, frame)


# --- Drawing helpers -------------------------------------------------------------

func _new(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var rect := Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if rect.size.x <= 0 or rect.size.y <= 0:
		return
	if c.a >= 1.0 or c.a <= 0.0:
		img.fill_rect(rect, c) # opaque paint, or alpha 0 to cut holes
		return
	for py in range(rect.position.y, rect.end.y):
		for px in range(rect.position.x, rect.end.x):
			img.set_pixel(px, py, img.get_pixel(px, py).blend(c))


func _p(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		if c.a < 1.0:
			img.set_pixel(x, y, img.get_pixel(x, y).blend(c))
		else:
			img.set_pixel(x, y, c)


func _oval(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var cx := x + w / 2.0
	var cy := y + h / 2.0
	for py in range(y, y + h):
		for px in range(x, x + w):
			var dx := (px + 0.5 - cx) / (w / 2.0)
			var dy := (py + 0.5 - cy) / (h / 2.0)
			if dx * dx + dy * dy <= 1.0:
				_p(img, px, py, c)


func _line(img: Image, a: Vector2i, b: Vector2i, c: Color) -> void:
	var dx := absi(b.x - a.x)
	var dy := -absi(b.y - a.y)
	var sx := 1 if a.x < b.x else -1
	var sy := 1 if a.y < b.y else -1
	var err := dx + dy
	var p := a
	while true:
		_p(img, p.x, p.y, c)
		if p == b:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			p.x += sx
		if e2 <= dx:
			err += dx
			p.y += sy


func _frame(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	_r(img, x, y, w, 1, c)
	_r(img, x, y + h - 1, w, 1, c)
	_r(img, x, y, 1, h, c)
	_r(img, x + w - 1, y, 1, h, c)


## Adds a 1px outline around every opaque pixel.
func _outline(img: Image, c: Color = INK) -> Image:
	var src: Image = img.duplicate()
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.05:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x >= 0 and n.y >= 0 and n.x < w and n.y < h and src.get_pixel(n.x, n.y).a > 0.05:
					img.set_pixel(x, y, c)
					break
	return img


func _vgrad(img: Image, x: int, y: int, w: int, h: int, top: Color, bottom: Color, steps: int = 6) -> void:
	# Banded gradient: keeps the retro look instead of a smooth blend.
	for i in h:
		var t := floorf(float(i) / h * steps) / (steps - 1)
		_r(img, x, y + i, w, 1, top.lerp(bottom, clampf(t, 0.0, 1.0)))


# --- Pickles ---------------------------------------------------------------------

func _pickle(kind: String, pose: Dictionary) -> Image:
	var k: Dictionary = PICKLES[kind]
	var img := _new(FW, FH)
	var w: int = k.w
	var h: int = k.h + pose.get("squash", 0)
	var legs: int = k.legs
	var bob: int = pose.get("bob", 0)
	var lean: int = pose.get("lean", 0)
	var limb := GREEN_DD
	var cx := 11 + lean
	var foot_y := FH - 1
	var body_bottom := foot_y - legs + bob
	var top := body_bottom - h + 1
	var left := cx - w / 2
	var right := left + w - 1
	var sy := top + h / 2
	var eyes: String = pose.get("eyes", "open")
	var mouth: String = pose.get("mouth", "smile")

	# Back arm, behind the body.
	var hand_b: Vector2i = Vector2i(left, sy) + pose.get("arm_b", Vector2i(-1, 4))
	_line(img, Vector2i(left, sy), hand_b, limb)

	# Legs and shoes.
	var hip_b := Vector2i(10, body_bottom)
	var hip_f := Vector2i(13, body_bottom)
	var feet := [
		Vector2i(hip_b.x + pose.get("fb", 0), foot_y - pose.get("lb", 0)),
		Vector2i(hip_f.x + pose.get("ff", 0), foot_y - pose.get("lf", 0))]
	for i in 2:
		var hip: Vector2i = [hip_b, hip_f][i]
		var f: Vector2i = feet[i]
		_line(img, hip, f - Vector2i(0, 1), limb)
		_r(img, f.x - 1, f.y - 1, 3, 2, k.shoe)
		_p(img, f.x + 2, f.y, k.shoe)
		_p(img, f.x - 1, f.y - 1, k.shoe.lightened(0.3))

	# Body: rounded capsule, right-side shading, highlight and warts.
	for y in range(top, body_bottom + 1):
		var row := y - top
		var inset := 0
		if row == 0:
			inset = 2
		elif row == 1 or y == body_bottom:
			inset = 1
		for x in range(left + inset, right - inset + 1):
			var c: Color = k.body
			if x >= right - inset - 1:
				c = k.dark
			elif x == left + inset + 1 and row > 1 and row < h - 3:
				c = k.light
			_p(img, x, y, c)
	for wp in [Vector2i(2, 6), Vector2i(w - 3, 9), Vector2i(3, 11), Vector2i(w - 4, 2), Vector2i(1, 13), Vector2i(w - 3, 14)]:
		if wp.y < h - 1:
			_p(img, left + wp.x, top + wp.y, k.dark)

	# Face.
	var ey := top + 3
	if kind == "adult":
		ey = top + 5
	elif kind == "grandpa":
		ey = top + 4
	var ex1 := cx - 1
	var ex2 := cx + 2
	_eye(img, ex1, ey, eyes, false)
	_eye(img, ex2, ey, eyes, true)
	var my := ey + 4
	if kind == "adult":
		my = ey + 5
	elif kind == "grandpa":
		my = ey + 6
	_mouth(img, cx, my, mouth)

	# Per-character details.
	match kind:
		"young":
			_p(img, ex2 + 1, ey + 3, Color(1.0, 0.55, 0.5, 0.8)) # rosy cheek
			_r(img, left + 1, top - 1, w - 1, 3, RED)
			_r(img, left + 2, top - 2, w - 3, 1, RED)
			_r(img, left - 2, top + 1, 3, 1, RED_D)
			_p(img, cx + 2, top - 1, WHITE)
		"adult":
			_r(img, left, top + 2, w, 2, BLUE)
			_p(img, left - 1, top + 3, BLUE)
			_p(img, left - 2, top + 4, BLUE_D)
			_p(img, left - 1, top + 4, BLUE_D)
			_r(img, ex1, ey - 1, 2, 1, INK)
			_r(img, ex2, ey - 1, 2, 1, INK)
			_r(img, cx - 1, ey + 4, 2, 1, WOOD_D)
			_r(img, cx + 2, ey + 4, 2, 1, WOOD_D)
			_p(img, cx - 2, ey + 5, WOOD_D)
			_p(img, cx + 4, ey + 5, WOOD_D)
		"grandpa":
			_oval(img, left - 1, top - 3, w + 2, 5, PLUM)
			_p(img, cx, top - 4, PLUM_L)
			_frame(img, ex1 - 1, ey - 1, 4, 5, STEEL_L)
			_frame(img, ex2 - 1, ey - 1, 4, 5, STEEL_L)
			_p(img, ex1 + 2, ey + 1, STEEL_L) # bridge
			_r(img, ex1 - 1, ey - 2, 3, 1, WHITE)
			_r(img, ex2, ey - 2, 3, 1, WHITE)
			_r(img, cx - 1, ey + 5, 5, 1, WHITE)
			_p(img, cx - 2, ey + 6, WHITE)
			_p(img, cx + 4, ey + 6, WHITE)

	# Front arm, over the body.
	var hand_f: Vector2i = Vector2i(right, sy) + pose.get("arm_f", Vector2i(1, 4))
	_line(img, Vector2i(right, sy), hand_f, limb)
	_p(img, hand_f.x, hand_f.y, k.light)

	if pose.get("card", false):
		# A little recipe card held up in front of the face.
		_r(img, hand_f.x - 2, hand_f.y - 6, 6, 7, CREAM)
		_r(img, hand_f.x - 2, hand_f.y - 6, 6, 1, RED)
		_r(img, hand_f.x - 1, hand_f.y - 3, 4, 1, CREAM_DD)
		_r(img, hand_f.x - 1, hand_f.y - 1, 3, 1, CREAM_DD)
		_p(img, hand_f.x - 2, hand_f.y, k.light)
	elif kind == "grandpa":
		if pose.get("umbrella", false):
			_p(img, hand_f.x, hand_f.y - 1, WOOD_D) # the handle in his hand (umbrella: attach_umbrella)
		elif (mouth != "open" or eyes != "happy") and not pose.get("nocane", false):
			_line(img, hand_f, Vector2i(hand_f.x + 1, foot_y), WOOD_D)
			_p(img, hand_f.x - 1, hand_f.y - 1, WOOD_D)
			_p(img, hand_f.x, hand_f.y - 1, WOOD_D)

	return _outline(img)


func _eye(img: Image, x: int, y: int, state: String, front: bool) -> void:
	match state:
		"closed":
			_r(img, x, y + 2, 2, 1, INK)
		"happy":
			_p(img, x, y + 2, INK)
			_p(img, x + 1, y + 1, INK)
			if front:
				_p(img, x + 2, y + 2, INK)
		"hurt":
			if front:
				_p(img, x + 1, y, INK); _p(img, x, y + 1, INK); _p(img, x + 1, y + 2, INK)
			else:
				_p(img, x, y, INK); _p(img, x + 1, y + 1, INK); _p(img, x, y + 2, INK)
		"wide": # surprised: white eye, small pupil
			_r(img, x, y, 2, 3, WHITE)
			_r(img, x + (1 if front else 0), y + 1, 1, 2, INK)
		"down": # reading: lowered lid
			_r(img, x, y + 1, 2, 2, INK)
			_p(img, x, y + 2, WHITE)
		_: # open: dark eye with a shine, reads as a face, not a letter
			_r(img, x, y, 2, 3, INK)
			_p(img, x, y, WHITE)


func _mouth(img: Image, x: int, y: int, state: String) -> void:
	match state:
		"open":
			_r(img, x, y, 3, 2, INK)
			_p(img, x + 1, y + 1, RED_D)
		"o":
			_r(img, x + 1, y, 2, 2, INK)
		"flat":
			_r(img, x, y + 1, 3, 1, INK)
		_:
			_p(img, x, y, INK)
			_r(img, x + 1, y + 1, 2, 1, INK)
			_p(img, x + 3, y, INK)


# --- Enemies and pickups (two frames each) ----------------------------------------

func _frame_ant(f: int) -> Image:
	var img := _new(18, 11)
	var rust := Color("a0402a")
	var rust_d := Color("6e2a1e")
	for i in 3:
		var lx := 6 + i * 2
		var off := (1 if (i + f) % 2 == 0 else -1)
		_line(img, Vector2i(lx, 6), Vector2i(lx + off, 9), INK2)
	_oval(img, 1, 2, 7, 6, rust_d)
	_p(img, 3, 3, rust)
	_oval(img, 7, 4, 4, 3, rust_d)
	_oval(img, 10, 1, 6, 6, rust)
	_p(img, 11, 2, RED_L)
	_r(img, 13, 3, 2, 2, WHITE)
	_p(img, 14, 4, INK)
	_line(img, Vector2i(12, 1), Vector2i(11 - f, 0), INK2)
	_line(img, Vector2i(14, 1), Vector2i(16, 0), INK2)
	_p(img, 16, 6, rust_d)
	return _outline(img)


func _frame_fly(f: int) -> Image:
	var img := _new(16, 13)
	var wing := Color(0.85, 0.96, 1.0, 0.8)
	if f == 0:
		_oval(img, 3, 0, 6, 6, wing)
		_oval(img, 7, 0, 5, 5, wing)
	else:
		_oval(img, 1, 4, 6, 3, wing)
		_oval(img, 5, 5, 5, 3, wing)
	_line(img, Vector2i(6, 10), Vector2i(5, 12), INK2)
	_line(img, Vector2i(9, 10), Vector2i(10, 12), INK2)
	_oval(img, 3, 5, 8, 6, INK2)
	_r(img, 5, 7, 4, 1, Color("4a4d70"))
	_oval(img, 9, 4, 6, 6, Color("3a3b5c"))
	_oval(img, 11, 5, 4, 4, RED)
	_p(img, 12, 6, RED_L)
	return _outline(img)


func _frame_seed(f: int) -> Image:
	var img := _new(10, 10)
	_oval(img, 2, 2, 6, 7, GOLD)
	_r(img, 6, 4, 1, 4, GOLD_D)
	_p(img, 3, 4, GOLD_L)
	_p(img, 3, 5, GOLD_L)
	_line(img, Vector2i(5, 3), Vector2i(5, 7), GOLD_D)
	_outline(img)
	if f == 1:
		_p(img, 8, 0, WHITE); _p(img, 8, 2, WHITE); _p(img, 7, 1, WHITE); _p(img, 9, 1, WHITE)
	return img


func _frame_card(f: int) -> Image:
	var img := _new(14, 16)
	_r(img, 1, 1, 12, 14, CREAM)
	_frame(img, 1, 1, 12, 14, GOLD)
	_r(img, 2, 2, 10, 1, WHITE)
	_oval(img, 4, 4, 6, 6, GREEN_L)
	_line(img, Vector2i(4, 9), Vector2i(9, 4), GREEN_D)
	_r(img, 3, 11, 8, 1, CREAM_DD)
	_r(img, 3, 13, 6, 1, CREAM_DD)
	_outline(img)
	if f == 1:
		_p(img, 12, 0, WHITE); _p(img, 13, 1, WHITE)
	return img


func _frame_drip(f: int) -> Image:
	var img := _new(8, 10)
	_oval(img, 1, 3 + f, 6, 6 - f, Color("5aaee8"))
	_r(img, 3, 1 + f, 2, 3, Color("5aaee8"))
	_p(img, 3, 5, WHITE)
	return _outline(img, BLUE_D)


func _frame_flag(f: int) -> Image:
	var img := _new(10, 28)
	_line(img, Vector2i(3, 5), Vector2i(3, 27), WOOD_LL)
	if f == 0:
		_r(img, 4, 7, 5, 4, STEEL)
	else:
		_r(img, 4, 5, 5, 4, GREEN_L)
		_r(img, 4, 8, 5, 1, GREEN)
	_oval(img, 1, 0, 5, 5, GREEN)
	_p(img, 3, 2, RED)
	return _outline(img)


# --- Single textures --------------------------------------------------------------

func _draw_apple() -> Image:
	var img := _new(12, 12)
	_oval(img, 1, 3, 10, 9, RED)
	_r(img, 7, 5, 2, 5, RED_D)
	_p(img, 3, 5, RED_L)
	_p(img, 3, 6, RED_L)
	_line(img, Vector2i(6, 1), Vector2i(6, 3), WOOD_D)
	_oval(img, 7, 0, 4, 3, GREEN_L)
	return _outline(img)


func _draw_jar() -> Image:
	var img := _new(36, 46)
	_r(img, 5, 0, 26, 7, RED)
	for x in range(6, 31, 3):
		_r(img, x, 1, 1, 5, RED_D)
	_r(img, 5, 0, 26, 1, RED_L)
	_r(img, 7, 7, 22, 2, GLASS)
	_r(img, 3, 9, 30, 36, GLASS)
	_r(img, 4, 15, 28, 29, BRINE)
	for i in 3:
		var px := 7 + i * 8
		_r(img, px + 1, 18 + (i % 2) * 3, 5, 22 - (i % 2) * 3, GREEN)
		_r(img, px + 1, 18 + (i % 2) * 3, 1, 18, GREEN_L)
		_p(img, px + 4, 24 + i, GREEN_D)
	_r(img, 4, 27, 28, 8, CREAM)
	_r(img, 4, 28, 28, 1, RED)
	_r(img, 4, 33, 28, 1, RED)
	_r(img, 12, 30, 12, 2, GREEN)
	_r(img, 5, 10, 2, 32, Color(1, 1, 1, 0.55))
	return _outline(img)


func _draw_exit() -> Image:
	var img := _new(34, 44)
	_r(img, 0, 0, 34, 44, WOOD)
	_r(img, 3, 3, 28, 38, NIGHT)
	_vgrad(img, 3, 3, 28, 38, Color("f7a65a"), Color("ffe3a3"), 5)
	_oval(img, 20, 10, 8, 8, Color("fff3c4"))
	_r(img, 3, 30, 28, 11, Color("6abf3b"))
	_r(img, 3, 29, 28, 2, Color("8fd45a"))
	_r(img, 16, 3, 2, 38, WOOD_L)
	_r(img, 3, 21, 28, 2, WOOD_L)
	_r(img, 0, 0, 34, 2, WOOD_LL)
	_r(img, -1, 42, 36, 2, WOOD_D)
	return _outline(img)


func _draw_bowl() -> Image:
	var img := _new(26, 16)
	_oval(img, 3, 1, 8, 8, ORANGE)
	_oval(img, 9, 0, 8, 8, RED)
	_oval(img, 15, 3, 8, 6, GOLD)
	_p(img, 13, 0, GREEN_L)
	_oval(img, 0, 5, 26, 14, TEAL)
	_r(img, 0, 5, 26, 3, TEAL_L)
	_r(img, 0, 15, 26, 1, Color(0, 0, 0, 0))
	return _outline(img)


func _draw_salt() -> Image:
	var img := _new(12, 18)
	_r(img, 2, 0, 8, 4, STEEL)
	_p(img, 4, 1, INK2); _p(img, 7, 1, INK2); _p(img, 5, 2, INK2)
	_r(img, 1, 4, 10, 13, GLASS)
	_r(img, 2, 8, 8, 9, WHITE)
	_r(img, 2, 5, 1, 10, Color(1, 1, 1, 0.6))
	return _outline(img)


func _draw_bin() -> Image:
	var img := _new(20, 24)
	_oval(img, 7, 0, 10, 7, WOOD_LL)
	_r(img, 9, 2, 1, 3, WOOD_L)
	_r(img, 12, 2, 1, 3, WOOD_L)
	_oval(img, 2, 2, 7, 5, GOLD)
	_r(img, 1, 6, 18, 2, STEEL_L)
	_r(img, 2, 8, 16, 16, STEEL)
	for x in [5, 9, 13]:
		_r(img, x, 10, 1, 12, STEEL_D)
	return _outline(img)


func _draw_bubble() -> Image:
	var img := _new(11, 12)
	_oval(img, 0, 0, 11, 10, WHITE)
	_p(img, 4, 10, WHITE)
	_r(img, 5, 2, 1, 4, INK)
	_p(img, 5, 7, INK)
	return _outline(img)


# --- Tiles (16x16) --------------------------------------------------------------------

func _draw_t_counter() -> Image:
	var img := _draw_t_cabinet()
	_r(img, 0, 0, 16, 5, WOOD_L)
	_r(img, 0, 0, 16, 1, WOOD_LL)
	_r(img, 0, 4, 16, 1, WOOD)
	_r(img, 2, 2, 5, 1, WOOD)
	_r(img, 10, 1, 4, 1, WOOD)
	_r(img, 0, 5, 16, 1, Color(0, 0, 0, 0.25))
	return img


func _draw_t_cabinet() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, CREAM)
	_r(img, 0, 0, 1, 16, CREAM_D)
	_r(img, 15, 0, 1, 16, CREAM_DD)
	_frame(img, 3, 3, 10, 10, CREAM_D)
	_r(img, 4, 4, 8, 1, WHITE)
	return img


func _draw_t_cabinet_h() -> Image:
	var img := _draw_t_cabinet()
	_r(img, 13, 6, 1, 4, STEEL)
	_p(img, 13, 6, STEEL_L)
	return img


func _draw_t_steel() -> Image:
	var img := _draw_t_cabinet()
	_r(img, 0, 0, 16, 6, STEEL)
	_r(img, 0, 0, 16, 1, STEEL_L)
	_r(img, 2, 2, 6, 1, STEEL_L)
	_r(img, 10, 3, 4, 1, STEEL_L)
	_r(img, 0, 5, 16, 1, STEEL_D)
	_p(img, 4, 1, WHITE)
	return img


func _draw_t_shelf() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 4, WOOD_L)
	_r(img, 0, 0, 16, 1, WOOD_LL)
	_r(img, 0, 3, 16, 1, WOOD)
	_r(img, 3, 1, 4, 1, WOOD)
	_r(img, 7, 4, 2, 1, STEEL_D)
	_line(img, Vector2i(8, 4), Vector2i(8, 9), STEEL_D)
	_line(img, Vector2i(8, 9), Vector2i(4, 4), STEEL)
	return img


func _draw_t_box() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color("c8955a"))
	_r(img, 0, 0, 16, 1, Color("e0b47a"))
	_r(img, 0, 15, 16, 1, Color("8a6038"))
	_r(img, 15, 0, 1, 16, Color("8a6038"))
	_r(img, 6, 0, 4, 16, Color("e6d3a8"))
	_r(img, 2, 10, 3, 3, GREEN)
	_frame(img, 0, 0, 16, 16, Color("6e4a2a"))
	return img


func _draw_t_grater() -> Image:
	var img := _new(16, 16)
	for i in 4:
		var x := i * 4
		_r(img, x + 1, 6, 2, 2, STEEL_L)
		_r(img, x, 8, 4, 2, STEEL)
	_r(img, 0, 10, 16, 6, STEEL)
	_r(img, 0, 10, 16, 1, STEEL_L)
	for x in [2, 6, 10, 14]:
		_r(img, x, 12, 1, 2, INK2)
	return _outline(img, STEEL_D)


func _draw_t_board() -> Image:
	var img := _new(32, 8)
	_r(img, 0, 0, 32, 7, WOOD_LL)
	_r(img, 0, 0, 32, 1, WHITE)
	_r(img, 0, 6, 32, 1, WOOD_L)
	_r(img, 4, 3, 10, 1, WOOD_L)
	_r(img, 18, 2, 8, 1, WOOD_L)
	_oval(img, 27, 2, 3, 3, Color(0, 0, 0, 0.5))
	return _outline(img, WOOD_D)


func _draw_d_jar() -> Image:
	var img := _new(16, 16)
	_r(img, 4, 4, 8, 2, RED)
	_r(img, 3, 6, 10, 10, GLASS)
	_r(img, 4, 9, 8, 6, ORANGE)
	_r(img, 4, 7, 1, 7, Color(1, 1, 1, 0.5))
	return _outline(img)


func _draw_d_bottle() -> Image:
	var img := _new(16, 16)
	_r(img, 7, 0, 2, 2, GOLD_D)
	_r(img, 7, 2, 2, 4, Color("6a8a2a"))
	_r(img, 5, 6, 6, 10, Color("6a8a2a"))
	_r(img, 5, 9, 6, 4, CREAM)
	_r(img, 6, 6, 1, 8, LIME)
	return _outline(img)


func _draw_d_plant() -> Image:
	var img := _new(16, 16)
	_oval(img, 2, 1, 6, 6, GREEN_L)
	_oval(img, 7, 0, 7, 7, GREEN)
	_oval(img, 5, 3, 6, 6, LIME)
	_r(img, 4, 9, 8, 7, Color("c0603a"))
	_r(img, 3, 9, 10, 2, Color("e0805a"))
	return _outline(img)


# --- Backgrounds ------------------------------------------------------------------------

func _draw_bg_kitchen() -> Image:
	var img := _new(320, 180)
	# Wall of square tiles with a turquoise band.
	_r(img, 0, 0, 320, 180, Color("e8dcc4"))
	for ty in range(0, 180, 12):
		for tx in range(0, 320, 12):
			var band := ty >= 96 and ty < 108
			var c := TEAL_L if band else (Color("efe5d0") if (tx / 12 + ty / 12) % 2 == 0 else Color("e4d7bd"))
			_r(img, tx + 1, ty + 1, 11, 11, c)
			_p(img, tx + 2, ty + 2, Color(1, 1, 1, 0.5))
	# Upper cabinets.
	_r(img, 0, 0, 320, 44, WOOD)
	for cx in range(0, 320, 40):
		_r(img, cx + 2, 2, 36, 38, WOOD_L)
		_frame(img, cx + 6, 6, 28, 30, WOOD)
		_r(img, cx + 31, 26, 2, 6, STEEL_L)
	_r(img, 0, 42, 320, 3, WOOD_D)
	# Window with evening sky.
	_r(img, 196, 56, 72, 58, WOOD_D)
	_vgrad(img, 200, 60, 64, 50, Color("6a5aa8"), Color("f7a65a"), 6)
	_oval(img, 238, 72, 10, 10, Color("fff3c4"))
	for i in 8:
		var bh := 8 + (i * 7) % 18
		_r(img, 200 + i * 8, 110 - bh, 7, bh, Color("4a3f78"))
		_p(img, 202 + i * 8, 106 - bh / 2, AMBER)
	_r(img, 231, 60, 2, 50, WOOD_D)
	_r(img, 200, 84, 64, 2, WOOD_D)
	# Utensil rail.
	_r(img, 20, 52, 120, 2, STEEL_D)
	for i in 5:
		var ux := 30 + i * 24
		_line(img, Vector2i(ux, 54), Vector2i(ux, 74), STEEL)
		if i % 2 == 0:
			_oval(img, ux - 4, 72, 9, 7, STEEL)
		else:
			_r(img, ux - 3, 72, 7, 9, WOOD_L)
	# Soft vignette towards the bottom.
	for y in range(130, 180):
		_r(img, 0, y, 320, 1, Color(0.1, 0.08, 0.15, (y - 130) / 50.0 * 0.35))
	return img


func _draw_bg_market() -> Image:
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("dfe8e4"))
	_r(img, 0, 0, 320, 20, Color("b8c9c4"))
	for lx in range(20, 320, 70):
		_r(img, lx, 4, 40, 4, WHITE)
	_r(img, 0, 150, 320, 30, Color("cfd6d2"))
	for x in range(0, 320, 16):
		_r(img, x, 150, 1, 30, Color("b5bdb9"))
	var colors := [RED, BLUE, GOLD, GREEN_L, ORANGE, PLUM_L, TEAL, WHITE]
	for s in 3:
		var sx := 8 + s * 106
		_r(img, sx, 34, 96, 116, STEEL_D)
		_r(img, sx + 2, 36, 92, 112, Color("e9eef0"))
		for row in 4:
			var sy := 40 + row * 27
			_r(img, sx + 2, sy + 21, 92, 4, STEEL)
			for i in 7:
				var c: Color = colors[(s * 5 + row * 3 + i) % colors.size()]
				var bh := 14 + (i * 5 + row) % 6
				_r(img, sx + 5 + i * 13, sy + 21 - bh, 10, bh, c)
				_r(img, sx + 6 + i * 13, sy + 22 - bh, 2, bh - 2, Color(1, 1, 1, 0.35))
			for i in 3:
				_r(img, sx + 10 + i * 30, sy + 22, 10, 3, WHITE)
				_r(img, sx + 12 + i * 30, sy + 23, 6, 1, RED)
	return img


func _draw_bg_street() -> Image:
	var img := _new(320, 180)
	_vgrad(img, 0, 0, 320, 130, Color("3b3470"), Color("f29a5a"), 7)
	for i in 12:
		var bw := 22 + (i * 13) % 16
		var bh := 40 + (i * 29) % 60
		var bx := i * 28 - 6
		_r(img, bx, 130 - bh, bw, bh, Color("2c2552"))
		for wy in range(130 - bh + 6, 126, 10):
			for wx in range(bx + 4, bx + bw - 4, 7):
				if (wx + wy + i) % 3 != 0:
					_r(img, wx, wy, 3, 4, AMBER if (wx * wy) % 5 != 0 else Color("4a3f78"))
	_r(img, 0, 130, 320, 50, Color("6b6478"))
	_r(img, 0, 130, 320, 3, Color("8d86a0"))
	for x in range(0, 320, 24):
		_r(img, x, 133, 1, 47, Color("5a5468"))
	_r(img, 250, 60, 3, 70, INK2)
	_r(img, 244, 58, 14, 4, INK2)
	_oval(img, 238, 50, 26, 20, Color(1.0, 0.85, 0.5, 0.25))
	_r(img, 246, 62, 10, 3, AMBER)
	return img


func _draw_bg_home() -> Image:
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("7d8aa6"))
	for x in range(0, 320, 20):
		_r(img, x, 0, 1, 120, Color("72809c"))
	_r(img, 0, 120, 320, 60, Color("8a6a52"))
	for x in range(0, 320, 32):
		_r(img, x, 120, 1, 60, Color("6e5240"))
	# Window with the moon.
	_r(img, 30, 30, 60, 50, WOOD_D)
	_r(img, 34, 34, 52, 42, NIGHT_D)
	_oval(img, 66, 40, 12, 12, Color("f4efd2"))
	_r(img, 59, 34, 2, 42, WOOD_D)
	# Counter and an almost empty shelf.
	_r(img, 120, 92, 200, 28, CREAM_D)
	_r(img, 120, 88, 200, 5, WOOD_L)
	for cx in range(124, 320, 30):
		_frame(img, cx, 96, 26, 22, CREAM_DD)
	_r(img, 150, 46, 120, 4, WOOD_L)
	_r(img, 160, 36, 8, 10, Color("e6d3a8"))
	_r(img, 250, 38, 6, 8, GLASS)
	# Hanging lamp light.
	_line(img, Vector2i(220, 0), Vector2i(220, 20), INK2)
	_r(img, 212, 20, 17, 6, Color("4a3f2a"))
	_oval(img, 170, 18, 100, 110, Color(1.0, 0.85, 0.5, 0.18))
	return img


# --- Humans for the cinematics -----------------------------------------------------------

func _human(kind: String, frame: int, mood: String, bag: bool) -> Image:
	var girl := kind == "girl"
	var h := 30 if girl else 40
	var img := _new(24, h)
	var skin: Color = {"mom": Color("c68a5e"), "dad": Color("8d5a3b"), "girl": Color("b07a52")}[kind]
	var skin_d := skin.darkened(0.18)
	var hair: Color = {"mom": Color("3a2418"), "dad": Color("24202e"), "girl": Color("5a3420")}[kind]
	var shirt: Color = {"mom": TEAL, "dad": GOLD_D, "girl": RED}[kind]
	var pants: Color = {"mom": BLUE_D, "dad": Color("5a5468"), "girl": RED_D}[kind]
	var shoe: Color = {"mom": Color("5a3420"), "dad": INK2, "girl": Color("e8eef2")}[kind]
	var lip := Color("6a3a2a")
	var hw := 9 if girl else 10
	var hh := 10 if girl else 11
	var hx := 12 - hw / 2
	var hy := 1
	var cx := hx + hw / 2
	var swing := 1 if frame == 1 else 0

	# Hair behind the head: mom's long hair, the girl's pigtails with red ties.
	if kind == "mom":
		_r(img, hx - 1, hy + 3, 2, 11, hair)
		_r(img, hx + hw - 1, hy + 3, 2, 9, hair)
	elif girl:
		_oval(img, hx - 4, hy + 2, 4, 6, hair)
		_oval(img, hx + hw, hy + 2, 4, 6, hair)
		_p(img, hx - 1, hy + 3, RED_L)
		_p(img, hx + hw, hy + 3, RED_L)

	# Head with ears and a shaded cheek.
	_oval(img, hx, hy, hw, hh, skin)
	_r(img, hx + hw - 2, hy + 3, 1, hh - 5, skin_d)
	_p(img, hx - 1, hy + 5, skin)
	_p(img, hx + hw, hy + 5, skin_d)

	# Hair on top.
	match kind:
		"mom":
			_oval(img, hx - 1, hy - 1, hw + 2, 6, hair)
			_r(img, hx, hy + 3, 2, 3, hair)
			_p(img, hx + 3, hy, hair.lightened(0.3))
		"dad":
			_r(img, hx, hy, hw, 3, hair)
			_p(img, hx, hy + 3, hair)
			_p(img, hx + hw - 1, hy + 3, hair)
			_p(img, hx + 2, hy, hair.lightened(0.3))
		_:
			_oval(img, hx - 1, hy - 1, hw + 2, 5, hair)
			_r(img, hx + 1, hy + 3, 3, 1, hair)
			_p(img, hx + 4, hy, hair.lightened(0.3))

	# Face: eyes, brows that follow the mood, nose, mouth.
	var ey := hy + (4 if girl else 5)
	var lx := hx + 2
	var rx := hx + hw - 3
	_r(img, lx, ey, 1, 2, INK)
	_r(img, rx, ey, 1, 2, INK)
	var brow := hair.darkened(0.2)
	match mood:
		"worried":
			_p(img, lx - 1, ey - 1, brow); _p(img, lx, ey - 2, brow)
			_p(img, rx + 1, ey - 1, brow); _p(img, rx, ey - 2, brow)
		"smile":
			_r(img, lx - 1, ey - 2, 2, 1, brow)
			_r(img, rx, ey - 2, 2, 1, brow)
			_p(img, lx - 1, ey + 2, Color(0.9, 0.45, 0.4, 0.6))
			_p(img, rx + 1, ey + 2, Color(0.9, 0.45, 0.4, 0.6))
		_:
			_r(img, lx - 1, ey - 1, 2, 1, brow)
			_r(img, rx, ey - 1, 2, 1, brow)
	_p(img, cx, ey + 2, skin_d)
	var my := ey + 4
	if kind == "dad":
		_r(img, hx + 1, ey + 3, hw - 2, 3, Color(0.15, 0.1, 0.1, 0.3)) # stubble
		_r(img, cx - 2, my - 1, 4, 1, hair) # mustache
	match mood:
		"worried":
			_r(img, cx - 1, my, 2, 1, lip)
			_p(img, cx - 2, my + 1, lip)
			_p(img, cx + 1, my + 1, lip)
		"smile":
			_p(img, cx - 2, my, lip)
			_r(img, cx - 1, my + 1, 2, 1, lip)
			_p(img, cx + 1, my, lip)
		_:
			_r(img, cx - 1, my, 2, 1, lip)

	# Neck and torso with a collar, a lit edge and a shaded side.
	var ny := hy + hh
	_r(img, 11, ny, 2, 1, skin_d)
	var tw := 9 if girl else 11
	var tx := 12 - tw / 2
	var ty := ny + 1
	var th := 9 if girl else 13
	_r(img, tx, ty, tw, th, shirt)
	_r(img, tx + 1, ty, tw - 2, 1, shirt.lightened(0.2))
	_r(img, tx + tw - 2, ty + 1, 2, th - 1, shirt.darkened(0.15))
	_r(img, 11, ty, 2, 1, skin) # collar opening
	match kind:
		"mom": # cream apron with a pocket
			_r(img, tx + 2, ty + 5, tw - 4, th - 5, CREAM)
			_r(img, tx, ty + 5, tw, 1, CREAM_D)
			_r(img, tx + 4, ty + 8, 3, 2, CREAM_D)
		"dad": # button placket and a chest pocket
			_r(img, 12, ty + 1, 1, th - 2, shirt.darkened(0.2))
			for by in [ty + 3, ty + 6, ty + 9]:
				_p(img, 12, by, CREAM)
			_r(img, tx + 2, ty + 3, 3, 2, shirt.darkened(0.2))
		_: # dress with a white stripe
			_r(img, tx, ty + 4, tw, 1, WHITE)

	# Arms: sleeves and hands; they swing a little when walking.
	var arm := th - 2
	_r(img, tx - 2, ty + 1, 2, arm - 2, shirt.darkened(0.08))
	_r(img, tx - 2, ty + arm - 1 - swing, 2, 2, skin)
	_r(img, tx + tw, ty + 1, 2, arm - 2, shirt.darkened(0.22))
	_r(img, tx + tw, ty + arm - 1 + swing, 2, 2, skin_d)
	if bag: # paper shopping bag with greens sticking out
		_r(img, tx + tw - 1, ty + arm - 3, 7, 8, Color("c8955a"))
		_r(img, tx + tw - 1, ty + arm - 3, 7, 1, Color("e0b070"))
		_r(img, tx + tw + 1, ty + arm - 6, 1, 3, GREEN_L)
		_r(img, tx + tw + 3, ty + arm - 5, 1, 2, GREEN)

	# Waist, legs and shoes. The girl wears a flared skirt and white socks.
	var ly := ty + th
	if kind == "dad":
		_r(img, tx, ly - 1, tw, 1, Color("3a2a1e"))
		_p(img, 12, ly - 1, GOLD)
	var lw := 3 if girl else 4
	var left := 12 - lw - swing
	var right := 13 + swing
	if girl:
		_r(img, tx - 1, ly, tw + 2, 3, shirt.darkened(0.1))
		ly += 3
	var leg_h := h - ly - 2
	var leg: Color = skin if girl else pants
	_r(img, left, ly, lw, leg_h, leg)
	_r(img, right, ly, lw, leg_h, leg.darkened(0.15))
	if girl:
		_r(img, left, h - 4, lw, 2, WHITE)
		_r(img, right, h - 4, lw, 2, STEEL_L)
	_r(img, left - 1, h - 2, lw + 1, 2, shoe)
	_r(img, right, h - 2, lw + 1, 2, shoe)
	_p(img, left, h - 2, shoe.lightened(0.3))
	_p(img, right + 1, h - 2, shoe.lightened(0.3))
	return _outline(img)


# --- UI ------------------------------------------------------------------------------------

func _draw_ui_panel() -> Image:
	var img := _new(24, 24)
	_r(img, 0, 0, 24, 24, WOOD_D)
	_r(img, 1, 1, 22, 22, WOOD_L)
	_r(img, 3, 3, 18, 18, Color("f3e6c8"))
	_r(img, 1, 1, 22, 1, WOOD_LL)
	_r(img, 3, 20, 18, 1, CREAM_D)
	_p(img, 2, 2, GOLD_L)
	_p(img, 21, 2, GOLD_L)
	return img


func _draw_ui_toast() -> Image:
	# Dialogue / tip box: dark green slate in a gold-lined frame with corner rivets.
	# 32x32 with 8 px corners (texture margin 8).
	var img := _new(32, 32)
	_r(img, 0, 0, 32, 32, INK)
	_vgrad(img, 1, 1, 30, 30, Color("2f4b37"), Color("1d3024"), 4)
	_r(img, 1, 1, 30, 2, GREEN)
	_r(img, 1, 1, 30, 1, GREEN_L)
	_r(img, 1, 29, 30, 2, Color(0, 0, 0, 0.3))
	_frame(img, 4, 5, 24, 22, GOLD_D)
	for c in [Vector2i(2, 4), Vector2i(28, 4), Vector2i(2, 27), Vector2i(28, 27)]:
		_r(img, c.x, c.y, 2, 2, GOLD)
		_p(img, c.x, c.y, GOLD_L)
	return img


func _btn(face: Color, edge: Color, border: Color, pressed: bool) -> Image:
	var img := _new(24, 18)
	var oy := 2 if pressed else 0
	_r(img, 0, oy, 24, 18 - oy, border)
	_r(img, 1, oy + 1, 22, 15 - oy, face)
	_r(img, 1, 16, 22, 1, edge)
	if not pressed:
		_r(img, 1, 15, 22, 2, edge)
		_r(img, 2, 2, 20, 1, face.lightened(0.35))
		_p(img, 3, 3, WHITE)
	return img


func _draw_ui_btn() -> Image:
	return _btn(TEAL, TEAL_D, INK, false)


func _draw_ui_btn_hover() -> Image:
	return _btn(TEAL_L, TEAL, GOLD, false)


func _draw_ui_btn_pressed() -> Image:
	return _btn(TEAL_D, TEAL_D, GOLD, true)


func _draw_ui_btn_red() -> Image:
	return _btn(RED, RED_D, INK, false)


func _draw_ui_heart() -> Image:
	var img := _new(11, 10)
	_oval(img, 0, 0, 6, 6, RED)
	_oval(img, 5, 0, 6, 6, RED)
	for y in range(3, 9):
		var inset := y - 3
		_r(img, inset, y, 11 - inset * 2, 1, RED)
	_p(img, 2, 2, RED_L)
	return _outline(img)


func _draw_ui_heart_empty() -> Image:
	var img := _draw_ui_heart()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c != INK:
				img.set_pixel(x, y, Color("4a3a4a"))
	return img


func _draw_ui_seed() -> Image:
	return _frame_seed(0)


func _draw_ui_card() -> Image:
	return _frame_card(0)


func _touch_btn(glyph: String) -> Image:
	var img := _new(40, 40)
	_oval(img, 0, 0, 40, 40, Color(0.1, 0.1, 0.18, 0.55))
	_oval(img, 2, 2, 36, 36, Color(1, 1, 1, 0.18))
	var c := Color(1, 1, 1, 0.9)
	match glyph:
		"left":
			for i in 10:
				_r(img, 13 + i, 20 - i, 1, i * 2 + 1, c)
		"right":
			for i in 10:
				_r(img, 26 - i, 20 - i, 1, i * 2 + 1, c)
		"jump":
			for i in 10:
				_r(img, 20 - i, 13 + i, i * 2 + 1, 1, c)
			_r(img, 17, 23, 7, 5, c)
		"action":
			_oval(img, 12, 12, 16, 16, c)
			_oval(img, 15, 15, 10, 10, Color(0.2, 0.3, 0.25, 0.9))
		"pause":
			_r(img, 13, 12, 5, 16, c)
			_r(img, 22, 12, 5, 16, c)
	return img


func _draw_touch_left() -> Image:
	return _touch_btn("left")


func _draw_touch_right() -> Image:
	return _touch_btn("right")


func _draw_touch_jump() -> Image:
	return _touch_btn("jump")


func _draw_touch_action() -> Image:
	return _touch_btn("action")


func _draw_touch_pause() -> Image:
	return _touch_btn("pause")


# --- Extra UI pieces ------------------------------------------------------------------

## Recipe card: cream paper, red-white checkered strip on top, pin in the middle.
func _draw_ui_card_panel() -> Image:
	# Recipe card: checkered top strip, stitched inner border, a folded corner
	# and a small herb sprig. 32x32 with 8 px corners; tiles in both directions.
	var img := _new(32, 32)
	_r(img, 2, 2, 30, 30, Color(0, 0, 0, 0.35))
	_r(img, 0, 0, 30, 30, WOOD_D)
	_r(img, 1, 1, 28, 28, Color("fbf3dc"))
	for x in range(1, 29, 2):
		_r(img, x, 1, 1, 4, RED if (x / 2) % 2 == 0 else WHITE)
	_r(img, 1, 5, 28, 1, CREAM_D)
	for i in range(0, 32, 2): # stitches (period 2: seamless when tiled)
		if i >= 3 and i <= 26:
			_p(img, i, 7, CREAM_D)
			_p(img, i, 25, CREAM_D)
		if i >= 8 and i <= 25:
			_p(img, 3, i, CREAM_D)
			_p(img, 26, i, CREAM_D)
	_r(img, 1, 28, 28, 1, CREAM_D)
	for i in 4: # folded corner
		_r(img, 25 + i, 28 - i, 4 - i, 1, CREAM_D)
	_line(img, Vector2i(25, 28), Vector2i(28, 25), CREAM_DD)
	_oval(img, 4, 25, 3, 2, GREEN_L) # herb sprig
	_oval(img, 6, 24, 3, 2, GREEN)
	_p(img, 5, 27, GREEN_D)
	return img


## Dark wood plaque behind HUD groups.
func _draw_ui_plaque() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color(0.10, 0.07, 0.10, 0.85))
	_r(img, 1, 1, 14, 14, Color(0.35, 0.20, 0.13, 0.85))
	_r(img, 1, 1, 14, 1, Color(0.80, 0.55, 0.33, 0.9))
	_r(img, 1, 14, 14, 1, Color(0.2, 0.12, 0.08, 0.9))
	_p(img, 2, 2, GOLD_L)
	_p(img, 13, 2, GOLD_L)
	return img


## Red ribbon banner with notched ends for titles.
func _draw_ui_ribbon() -> Image:
	var img := _new(32, 18)
	_r(img, 6, 2, 20, 14, RED)
	_r(img, 6, 2, 20, 2, RED_L)
	_r(img, 6, 14, 20, 2, RED_D)
	for i in 6:
		_r(img, i, 4 + absi(i - 3), 1, 12 - absi(i - 3) * 2, RED_D)
		_r(img, 31 - i, 4 + absi(i - 3), 1, 12 - absi(i - 3) * 2, RED_D)
	return _outline(img)


func _icon(kind: String) -> Image:
	var img := _new(12, 12)
	match kind:
		"play":
			for i in 5:
				_r(img, 3 + i, 1 + i, 1, 10 - i * 2, WHITE)
		"leaf":
			_oval(img, 1, 1, 10, 10, GREEN_L)
			_line(img, Vector2i(2, 10), Vector2i(9, 3), GREEN_D)
		"book":
			_r(img, 1, 2, 10, 8, RED)
			_r(img, 2, 3, 8, 6, CREAM)
			_r(img, 6, 2, 1, 8, RED_D)
		"gear":
			_oval(img, 1, 1, 10, 10, STEEL_L)
			_oval(img, 4, 4, 4, 4, INK2)
			for d in [Vector2i(5, 0), Vector2i(5, 10), Vector2i(0, 5), Vector2i(10, 5)]:
				_r(img, d.x, d.y, 2, 2, STEEL_L)
		"star":
			_r(img, 5, 1, 2, 10, GOLD)
			_r(img, 1, 5, 10, 2, GOLD)
			_r(img, 3, 3, 6, 6, GOLD)
			_p(img, 5, 4, GOLD_L)
		"exit":
			_r(img, 2, 1, 6, 10, WOOD_L)
			_r(img, 3, 2, 4, 8, NIGHT)
			_r(img, 7, 5, 4, 2, WHITE)
		"back":
			for i in 5:
				_r(img, 8 - i, 1 + i, 1, 10 - i * 2, WHITE)
		"sound":
			_r(img, 1, 4, 3, 4, WHITE)
			for i in 4:
				_r(img, 4 + i, 4 - i, 1, 4 + i * 2, WHITE)
			_r(img, 9, 3, 1, 6, GOLD_L)
			_r(img, 11, 2, 1, 8, GOLD_L)
		"screen":
			_r(img, 0, 1, 12, 8, STEEL_L)
			_r(img, 1, 2, 10, 6, TEAL)
			_r(img, 2, 3, 3, 1, TEAL_L)
			_r(img, 5, 9, 2, 2, STEEL_L)
			_r(img, 3, 11, 6, 1, STEEL_L)
		"pad":
			_r(img, 0, 3, 12, 7, STEEL_L)
			_r(img, 2, 5, 3, 1, INK2)
			_r(img, 3, 4, 1, 3, INK2)
			_p(img, 8, 5, RED)
			_p(img, 10, 6, GREEN_L)
		"new":
			_r(img, 3, 0, 6, 2, RED)
			_r(img, 2, 2, 8, 10, GLASS)
			_r(img, 4, 5, 2, 6, GREEN_L)
			_r(img, 7, 4, 2, 7, GREEN)
	return _outline(img)


func _draw_ic_sound() -> Image:
	return _icon("sound")


func _draw_ic_screen() -> Image:
	return _icon("screen")


func _draw_ic_pad() -> Image:
	return _icon("pad")


func _draw_ic_new() -> Image:
	return _icon("new")


func _draw_ic_play() -> Image:
	return _icon("play")


func _draw_ic_leaf() -> Image:
	return _icon("leaf")


func _draw_ic_book() -> Image:
	return _icon("book")


func _draw_ic_gear() -> Image:
	return _icon("gear")


func _draw_ic_star() -> Image:
	return _icon("star")


func _draw_ic_exit() -> Image:
	return _icon("exit")


func _draw_ic_back() -> Image:
	return _icon("back")


# --- Extra scenery ---------------------------------------------------------------------

## Outside the kitchen window at night: brick wall, lit window, sill and a basil pot.
func _draw_bg_night() -> Image:
	var img := _new(320, 180)
	_vgrad(img, 0, 0, 320, 180, Color("141a38"), Color("3b3470"), 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		_p(img, rng.randi() % 320, rng.randi() % 90, Color(1, 1, 0.9, rng.randf_range(0.4, 1.0)))
	_oval(img, 250, 18, 22, 22, Color("f4efd2"))
	# Brick wall.
	_r(img, 60, 30, 200, 150, Color("7a3e2e"))
	for row in range(30, 180, 6):
		var off := 0 if (row / 6) % 2 == 0 else 6
		for x in range(60 + off, 260, 12):
			_r(img, x, row, mini(11, 260 - x), 5, Color("9a5040"))
			_r(img, x, row, mini(11, 260 - x), 1, Color("b06a55"))
	# Lit window.
	_r(img, 100, 40, 120, 92, WOOD_D)
	_r(img, 106, 46, 108, 80, Color("ffd27a"))
	_vgrad(img, 106, 46, 108, 80, Color("ffe3a3"), Color("f0a050"), 5)
	_r(img, 158, 46, 4, 80, WOOD_D)
	_r(img, 106, 84, 108, 4, WOOD_D)
	_r(img, 120, 104, 30, 22, Color(0.45, 0.25, 0.15, 0.45))
	# Sill.
	_r(img, 92, 132, 136, 8, CREAM_D)
	_r(img, 92, 132, 136, 2, WHITE)
	_r(img, 96, 140, 128, 3, Color(0, 0, 0, 0.3))
	return img


## Basil pot for the outro (the pickle lands in it).
func _draw_pot() -> Image:
	var img := _new(34, 30)
	_oval(img, 2, 0, 12, 12, GREEN)
	_oval(img, 12, -1, 12, 13, GREEN_L)
	_oval(img, 20, 2, 12, 11, GREEN)
	_oval(img, 8, 5, 18, 9, LIME)
	_r(img, 4, 12, 26, 18, Color("c0603a"))
	_r(img, 2, 12, 30, 4, Color("e0805a"))
	_r(img, 6, 18, 3, 10, Color("e0805a"))
	return _outline(img)


## Shopping cart for the market scene.
func _draw_cart() -> Image:
	var img := _new(36, 30)
	_line(img, Vector2i(0, 2), Vector2i(6, 2), STEEL_D)
	_line(img, Vector2i(6, 2), Vector2i(10, 20), STEEL_D)
	for y in range(6, 20, 3):
		_r(img, 8 + (y - 6) / 4, y, 26 - (y - 6) / 3, 1, STEEL)
	for x in range(10, 34, 4):
		_line(img, Vector2i(x, 6), Vector2i(x - 1, 19), STEEL)
	_r(img, 10, 20, 22, 2, STEEL_D)
	_oval(img, 11, 23, 6, 6, INK2)
	_oval(img, 26, 23, 6, 6, INK2)
	_r(img, 14, 9, 6, 6, GOLD)
	return _outline(img)


## Water at the bottom of the sink (two frames for a gentle ripple).
func _frame_water(f: int) -> Image:
	var img := _new(16, 16)
	_r(img, 0, 3, 16, 13, Color(0.35, 0.65, 0.85, 0.75))
	for x in 16:
		if (x + f * 2) % 6 < 3:
			_p(img, x, 2, Color(0.75, 0.9, 1.0, 0.9))
		else:
			_p(img, x, 3, Color(0.75, 0.9, 1.0, 0.9))
	_r(img, (5 + f * 6) % 14, 7, 2, 1, Color(1, 1, 1, 0.6))
	return img


## Hanging kitchen lamp (shade only; the glow is a light).
func _draw_lamp() -> Image:
	var img := _new(20, 14)
	_r(img, 9, 0, 2, 4, INK2)
	_oval(img, 2, 3, 16, 12, TEAL)
	_r(img, 2, 9, 16, 5, Color(0, 0, 0, 0))
	_r(img, 4, 8, 12, 2, AMBER)
	_r(img, 7, 4, 2, 2, TEAL_L)
	return _outline(img)


## Dish rack with plates (background prop near the sink).
func _draw_rack() -> Image:
	var img := _new(40, 24)
	for i in 5:
		_oval(img, 4 + i * 7, 0, 6, 18, WHITE if i % 2 == 0 else TEAL_L)
	_r(img, 0, 16, 40, 3, STEEL)
	for x in range(1, 40, 5):
		_r(img, x, 10, 1, 8, STEEL_D)
	_r(img, 0, 19, 2, 5, STEEL_D)
	_r(img, 38, 19, 2, 5, STEEL_D)
	return _outline(img)


## Wall shelf with spice jars (background prop).
func _draw_spices() -> Image:
	var img := _new(48, 22)
	var cols := [RED, GOLD, GREEN_L, ORANGE, PLUM_L, TEAL]
	for i in 6:
		_r(img, 2 + i * 7 + 1, 4, 5, 2, STEEL)
		_r(img, 2 + i * 7, 6, 7, 10, GLASS)
		_r(img, 2 + i * 7 + 1, 9, 5, 7, cols[i])
	_r(img, 0, 16, 48, 3, WOOD_L)
	_r(img, 0, 16, 48, 1, WOOD_LL)
	_r(img, 4, 19, 2, 3, WOOD_D)
	_r(img, 42, 19, 2, 3, WOOD_D)
	return _outline(img)


## Big wall window for the kitchen (background prop).
func _draw_wall_window() -> Image:
	var img := _new(56, 48)
	_r(img, 0, 0, 56, 48, WOOD)
	_vgrad(img, 4, 4, 48, 40, Color("6a5aa8"), Color("f7a65a"), 6)
	_oval(img, 34, 10, 9, 9, Color("fff3c4"))
	for i in 6:
		var bh := 6 + (i * 5) % 12
		_r(img, 4 + i * 8, 44 - bh, 7, bh, Color("4a3f78"))
	_r(img, 27, 4, 2, 40, WOOD_D)
	_r(img, 4, 22, 48, 2, WOOD_D)
	_r(img, -2, 44, 60, 4, WOOD_L)
	return _outline(img)


## Soft round glow used by lights (white, fades to transparent).
func _draw_glow() -> Image:
	var img := _new(64, 64)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 32.0
			if d < 1.0:
				img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - d, 2.0)))
	return img


## Dark edges for cinematics (stretched over the screen with linear filtering).
func _draw_vignette() -> Image:
	var img := _new(64, 36)
	for y in 36:
		for x in 64:
			var d := Vector2((x - 31.5) / 32.0, (y - 17.5) / 18.0).length()
			img.set_pixel(x, y, Color(0.03, 0.02, 0.06, clampf((d - 0.55) * 1.1, 0.0, 0.75)))
	return img


## Face crop of a family member for dialogue boxes.
func human_portrait(kind: String, mood: String = "calm") -> Texture2D:
	var key := "hp_%s_%s" % [kind, mood]
	if not _cache.has(key):
		var at := AtlasTexture.new()
		at.atlas = human(kind, 0, mood)
		at.region = Rect2(5, 0, 14, 14) if kind != "girl" else Rect2(5, 0, 14, 13)
		_cache[key] = at
	return _cache[key]


## Level backdrop: tiled wall and upper cabinets only. Windows, lamps and shelves
## are placed in the level itself, so the repeating parallax never duplicates them.
func _draw_bg_wall() -> Image:
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("e8dcc4"))
	for ty in range(0, 180, 12):
		for tx in range(0, 320, 12):
			var band := ty >= 96 and ty < 108
			var c := TEAL_L if band else (Color("efe5d0") if (tx / 12 + ty / 12) % 2 == 0 else Color("e4d7bd"))
			_r(img, tx + 1, ty + 1, 11, 11, c)
			_p(img, tx + 2, ty + 2, Color(1, 1, 1, 0.5))
	_r(img, 0, 0, 320, 44, WOOD)
	for cx in range(0, 320, 40):
		_r(img, cx + 2, 2, 36, 38, WOOD_L)
		_frame(img, cx + 6, 6, 28, 30, WOOD)
		_r(img, cx + 31, 26, 2, 6, STEEL_L)
	_r(img, 0, 42, 320, 3, WOOD_D)
	_r(img, 0, 45, 320, 4, Color(0, 0, 0, 0.12))
	for y in range(130, 180):
		_r(img, 0, y, 320, 1, Color(0.1, 0.08, 0.15, (y - 130) / 50.0 * 0.35))
	return img


## Utensil rail with ladles and spatulas (background prop).
func _draw_rail() -> Image:
	var img := _new(96, 30)
	_r(img, 0, 2, 96, 2, STEEL_D)
	_r(img, 0, 0, 2, 6, STEEL_D)
	_r(img, 94, 0, 2, 6, STEEL_D)
	for i in 4:
		var ux := 12 + i * 24
		_line(img, Vector2i(ux, 4), Vector2i(ux, 20), STEEL)
		if i % 2 == 0:
			_oval(img, ux - 4, 19, 9, 7, STEEL)
			_oval(img, ux - 2, 20, 5, 3, STEEL_D)
		else:
			_r(img, ux - 3, 19, 7, 10, WOOD_L)
			_r(img, ux - 2, 21, 1, 6, WOOD)
	return _outline(img)


# --- Food icons for menu particles ---------------------------------------------------

func _draw_food_tomato() -> Image:
	var img := _new(12, 12)
	_oval(img, 1, 2, 10, 9, RED)
	_p(img, 3, 4, RED_L)
	_r(img, 4, 1, 4, 2, GREEN)
	_p(img, 6, 0, GREEN_D)
	return _outline(img)


func _draw_food_carrot() -> Image:
	var img := _new(12, 14)
	for i in 9:
		_r(img, 3 + i / 3, 3 + i, 6 - (i * 2) / 3, 1, ORANGE)
	_p(img, 4, 6, GOLD_L)
	_r(img, 4, 0, 1, 3, GREEN_L)
	_r(img, 6, 0, 1, 3, GREEN)
	_r(img, 8, 1, 1, 2, GREEN_L)
	return _outline(img)


func _draw_food_bread() -> Image:
	var img := _new(14, 10)
	_oval(img, 0, 0, 14, 10, WOOD_L)
	_r(img, 1, 6, 12, 3, WOOD)
	for x in [3, 7, 10]:
		_line(img, Vector2i(x, 2), Vector2i(x + 1, 4), WOOD)
	return _outline(img)


func _draw_food_beans() -> Image:
	var img := _new(12, 10)
	_oval(img, 0, 2, 6, 5, RED_D)
	_oval(img, 5, 0, 6, 5, Color("c0603a"))
	_oval(img, 4, 5, 6, 5, RED_D)
	_p(img, 2, 3, RED_L)
	return _outline(img)


# --- Level 2: appliances, crates and new pests -------------------------------------

func _draw_t_stove() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color("2b2d3a"))
	_r(img, 0, 0, 16, 4, Color("4a4d5e"))
	_r(img, 0, 0, 16, 1, Color("7a7f94"))
	_r(img, 2, 7, 12, 1, Color("3a3d4c"))
	_oval(img, 6, 9, 4, 4, STEEL)
	_p(img, 7, 10, WHITE)
	return img


func _draw_t_oven() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color("2b2d3a"))
	_r(img, 2, 2, 12, 10, Color("1a1b25"))
	_r(img, 3, 3, 10, 8, Color(1.0, 0.55, 0.2, 0.35))
	_r(img, 3, 3, 2, 8, Color(1, 1, 1, 0.15))
	_r(img, 2, 13, 12, 1, STEEL)
	return img


func _draw_t_fridge() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color("e8eef2"))
	_r(img, 0, 0, 1, 16, WHITE)
	_r(img, 15, 0, 1, 16, Color("b8c4cc"))
	_r(img, 12, 3, 1, 10, STEEL)
	_p(img, 4, 4, WHITE)
	return img


func _draw_t_fridge_top() -> Image:
	var img := _draw_t_fridge()
	_r(img, 0, 0, 16, 3, Color("cfd8de"))
	_r(img, 0, 0, 16, 1, WHITE)
	return img


func _draw_t_cracked() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, Color("e0b060"))
	_r(img, 0, 0, 16, 2, Color("f0d090"))
	for d in [Vector2i(3, 4), Vector2i(10, 6), Vector2i(6, 11), Vector2i(12, 12)]:
		_p(img, d.x, d.y, Color("b07a30"))
	_line(img, Vector2i(2, 2), Vector2i(7, 8), Color("6e4a2a"))
	_line(img, Vector2i(7, 8), Vector2i(5, 14), Color("6e4a2a"))
	_line(img, Vector2i(7, 8), Vector2i(13, 10), Color("6e4a2a"))
	_frame(img, 0, 0, 16, 16, Color("8a6038"))
	return img


func _draw_crate() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, WOOD_L)
	_frame(img, 0, 0, 16, 16, WOOD_D)
	_frame(img, 1, 1, 14, 14, WOOD)
	_line(img, Vector2i(2, 2), Vector2i(13, 13), WOOD)
	_line(img, Vector2i(2, 3), Vector2i(12, 13), WOOD_D)
	_r(img, 2, 2, 12, 1, WOOD_LL)
	_p(img, 3, 12, GREEN_L)
	return img


func _frame_toaster(f: int) -> Image:
	var img := _new(20, 22)
	if f == 1:
		_r(img, 4, 0, 5, 7, WOOD_LL)
		_r(img, 11, 1, 5, 6, WOOD_LL)
		_r(img, 4, 0, 5, 1, WOOD_L)
	else:
		_r(img, 4, 5, 5, 3, WOOD_LL)
		_r(img, 11, 5, 5, 3, WOOD_LL)
	_r(img, 1, 8, 18, 14, STEEL)
	_r(img, 1, 8, 18, 2, STEEL_L)
	_r(img, 3, 9, 6, 1, INK2)
	_r(img, 11, 9, 6, 1, INK2)
	_r(img, 2, 13, 16, 1, RED)
	_r(img, 18, 12 + f * 4, 2, 2, INK2)
	_r(img, 3, 20, 14, 2, STEEL_D)
	return _outline(img)


func _frame_flame(f: int) -> Image:
	var img := _new(12, 16)
	var h := 13 if f == 0 else 11
	_oval(img, 1, 16 - h, 10, h + 2, Color(0.25, 0.45, 1.0, 0.9))
	_oval(img, 3, 16 - h + 3, 6, h - 1, Color(0.6, 0.85, 1.0, 0.95))
	_oval(img, 5, 16 - h + 6, 2, h - 5, WHITE)
	return img


func _frame_roach(f: int) -> Image:
	var img := _new(18, 10)
	var shell := Color("6a3a22")
	for i in 3:
		var lx := 5 + i * 3
		_line(img, Vector2i(lx, 6), Vector2i(lx + (1 if (i + f) % 2 == 0 else -1), 9), INK2)
	_oval(img, 1, 2, 13, 7, shell)
	_r(img, 7, 3, 1, 5, Color("4a2414"))
	_p(img, 4, 3, Color("9a5a3a"))
	_oval(img, 12, 3, 5, 5, Color("4a2414"))
	_p(img, 15, 4, WHITE)
	_line(img, Vector2i(15, 3), Vector2i(17, 0 + f), INK2)
	_line(img, Vector2i(14, 3), Vector2i(12, 0), INK2)
	return _outline(img)


func _frame_wasp(f: int) -> Image:
	var img := _new(16, 14)
	var wing := Color(0.85, 0.96, 1.0, 0.8)
	if f == 0:
		_oval(img, 4, 0, 5, 6, wing)
	else:
		_oval(img, 2, 3, 6, 4, wing)
	_oval(img, 2, 6, 9, 6, GOLD)
	_r(img, 4, 6, 1, 6, INK2)
	_r(img, 7, 6, 1, 6, INK2)
	_line(img, Vector2i(1, 9), Vector2i(0, 11), INK2)
	_oval(img, 10, 5, 5, 5, INK2)
	_p(img, 12, 6, RED_L)
	return _outline(img)


func _draw_minifridge() -> Image:
	var img := _new(18, 24)
	_r(img, 1, 0, 16, 24, Color("e8eef2"))
	_r(img, 1, 9, 16, 1, Color("b8c4cc"))
	_r(img, 13, 2, 1, 5, STEEL)
	_r(img, 13, 12, 1, 8, STEEL)
	_r(img, 4, 3, 5, 4, GOLD)
	_r(img, 5, 4, 3, 1, RED)
	_oval(img, 4, 13, 4, 4, RED)
	return _outline(img)


func _draw_beanpot() -> Image:
	var img := _new(22, 16)
	_r(img, 2, 5, 18, 10, Color("c0603a"))
	_r(img, 0, 5, 22, 2, Color("e0805a"))
	_oval(img, 4, 2, 14, 6, Color("8e2a22"))
	_p(img, 7, 3, RED_L)
	_p(img, 12, 4, RED_L)
	_r(img, 0, 8, 2, 3, Color("8a4028"))
	_r(img, 20, 8, 2, 3, Color("8a4028"))
	for i in 2:
		_line(img, Vector2i(8 + i * 5, 0), Vector2i(9 + i * 5, 2), Color(1, 1, 1, 0.6))
	return _outline(img)


func _draw_microwave() -> Image:
	var img := _new(44, 26)
	_r(img, 0, 0, 44, 26, Color("d9dee3"))
	_r(img, 3, 3, 28, 20, INK2)
	_r(img, 5, 5, 24, 16, Color(1.0, 0.85, 0.4, 0.35))
	_r(img, 34, 4, 7, 4, Color("1a3a2a"))
	_r(img, 35, 5, 5, 2, LIME)
	for i in 3:
		_oval(img, 35, 11 + i * 4, 3, 3, STEEL_D)
	return _outline(img)


func _draw_clock() -> Image:
	var img := _new(18, 18)
	_oval(img, 0, 0, 18, 18, RED)
	_oval(img, 2, 2, 14, 14, WHITE)
	_line(img, Vector2i(9, 9), Vector2i(9, 4), INK)
	_line(img, Vector2i(9, 9), Vector2i(13, 10), INK)
	for d in [Vector2i(9, 3), Vector2i(14, 9), Vector2i(9, 14), Vector2i(3, 9)]:
		_p(img, d.x, d.y, INK2)
	return _outline(img)


## Level 2 backdrop: green subway tiles and darker cabinets.
func _draw_bg_wall2() -> Image:
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("cfe3d4"))
	for ty in range(0, 180, 10):
		var off := 0 if (ty / 10) % 2 == 0 else 10
		for tx in range(-20, 320, 20):
			_r(img, tx + off + 1, ty + 1, 19, 9, Color("d9ecdf") if (tx / 20 + ty / 10) % 3 else Color("c4dccb"))
			_r(img, tx + off + 2, ty + 2, 6, 1, Color(1, 1, 1, 0.5))
	_r(img, 0, 100, 320, 6, Color("2f7d32"))
	_r(img, 0, 100, 320, 1, Color("6abf3b"))
	_r(img, 0, 0, 320, 44, Color("5a3420"))
	for cx in range(0, 320, 40):
		_r(img, cx + 2, 2, 36, 38, WOOD)
		_frame(img, cx + 6, 6, 28, 30, WOOD_D)
		_r(img, cx + 31, 24, 2, 8, GOLD)
	_r(img, 0, 42, 320, 3, INK2)
	for y in range(130, 180):
		_r(img, 0, y, 320, 1, Color(0.05, 0.1, 0.08, (y - 130) / 50.0 * 0.35))
	return img


# --- New interactions: sponge, plates and gates, steam, snails ------------------------

## Kitchen sponge: a bouncy block (yellow foam, green scourer on top).
func _draw_t_sponge() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 4, 16, 12, Color("f2cf4a"))
	_r(img, 0, 0, 16, 5, Color("3f9a4a"))
	_r(img, 0, 0, 16, 1, Color("6abf3b"))
	for d in [Vector2i(3, 8), Vector2i(9, 7), Vector2i(12, 11), Vector2i(5, 13), Vector2i(1, 11), Vector2i(14, 14)]:
		_r(img, d.x, d.y, 2, 1, Color("c9a030"))
	_r(img, 0, 4, 16, 1, Color("ffe89a"))
	_frame(img, 0, 0, 16, 16, Color("8a6a20"))
	return img


## Dish-rack gate: steel bars that slide up when a pressure plate is held down.
func _draw_t_gate() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 2, STEEL_D)
	_r(img, 0, 14, 16, 2, STEEL_D)
	for x in [2, 6, 10, 13]:
		_r(img, x, 0, 2, 16, STEEL)
		_p(img, x, 3, STEEL_L)
	return _outline(img)


## Pressure plate on the floor: 0 up, 1 pressed.
func _frame_plate(f: int) -> Image:
	var img := _new(18, 8)
	_r(img, 0, 5, 18, 3, STEEL_D)
	var top := 3 if f == 0 else 5
	_r(img, 2, top, 14, 7 - top, RED if f == 0 else LIME)
	_r(img, 3, top, 12, 1, RED_L if f == 0 else WHITE)
	return _outline(img)


## Kettle on a hot plate: its steam lifts the grandpa's umbrella.
func _draw_kettle() -> Image:
	var img := _new(22, 18)
	_r(img, 1, 15, 20, 3, Color("2b2d3a"))
	_r(img, 3, 14, 16, 1, RED)
	_oval(img, 3, 4, 16, 12, STEEL)
	_r(img, 4, 7, 2, 6, STEEL_L)
	_r(img, 9, 2, 4, 2, STEEL_D)
	_line(img, Vector2i(18, 9), Vector2i(21, 5), STEEL_D)
	_line(img, Vector2i(5, 5), Vector2i(8, 1), WOOD_D)
	_line(img, Vector2i(8, 1), Vector2i(14, 1), WOOD_D)
	_line(img, Vector2i(14, 1), Vector2i(17, 5), WOOD_D)
	return _outline(img)


func _frame_snail(f: int) -> Image:
	var img := _new(18, 12)
	_r(img, 1, 9, 15 + f, 3, Color("c9b48a"))
	_r(img, 1, 9, 15 + f, 1, Color("e9d8b4"))
	_oval(img, 3, 1, 11, 10, Color("a0663a"))
	_oval(img, 5, 3, 7, 6, Color("c98d55"))
	_oval(img, 7, 5, 3, 2, Color("6e4a2a"))
	_line(img, Vector2i(15 + f, 9), Vector2i(16 + f, 4), Color("c9b48a"))
	_p(img, 16 + f, 3, INK)
	return _outline(img)


## Level 3 exit: the lit doorway to the dining room where the family is.
func _draw_doorway() -> Image:
	var img := _new(30, 46)
	_r(img, 0, 0, 30, 46, WOOD_D)
	_r(img, 3, 3, 24, 43, Color("ffd27a"))
	_vgrad(img, 3, 3, 24, 43, Color("fff0c0"), Color("e8a040"), 5)
	_r(img, 6, 20, 18, 2, WOOD) # the table seen through the door
	_r(img, 8, 22, 2, 10, WOOD)
	_r(img, 20, 22, 2, 10, WOOD)
	_r(img, 12, 16, 6, 4, WHITE) # a plate
	_r(img, 0, 0, 30, 2, WOOD)
	return _outline(img)


## Wooden dining table top (level 3 tile).
func _draw_t_table() -> Image:
	var img := _new(16, 16)
	_r(img, 0, 0, 16, 16, WOOD)
	_r(img, 0, 0, 16, 3, WOOD_L)
	_r(img, 0, 0, 16, 1, WOOD_LL)
	_r(img, 0, 7, 16, 1, WOOD_D)
	_r(img, 0, 12, 16, 1, WOOD_D)
	_p(img, 5, 9, WOOD_D)
	_p(img, 11, 4, WOOD_D)
	return img


## Crate of "ugly" fruit and vegetables (interactive object).
func _draw_ugly_fruit() -> Image:
	var img := _new(26, 20)
	_r(img, 0, 8, 26, 12, WOOD_L)
	_frame(img, 0, 8, 26, 12, WOOD_D)
	_r(img, 2, 13, 22, 1, WOOD)
	_oval(img, 2, 1, 9, 10, RED)
	_oval(img, 5, 0, 5, 5, RED) # a bumpy tomato
	_oval(img, 10, 3, 7, 7, GOLD)
	_r(img, 15, 2, 9, 5, ORANGE) # a twisted carrot
	_p(img, 23, 1, GREEN_L)
	_p(img, 3, 3, RED_L)
	return _outline(img)


## Level 3 backdrop: the dining room at night (wallpaper, wainscot, moonlight).
func _draw_bg_wall3() -> Image:
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("3a3557"))
	for x in range(0, 320, 16):
		_r(img, x, 0, 6, 120, Color("433d63"))
		for y in range(10, 120, 24):
			_p(img, x + 11, y, Color("5a5280"))
			_p(img, x + 12, y + 1, Color("5a5280"))
	_r(img, 0, 118, 320, 4, WOOD_D)
	_r(img, 0, 122, 320, 58, Color("4a2c22"))
	for x in range(0, 320, 32):
		_frame(img, x + 4, 128, 24, 40, Color("3a2018"))
	for y in range(130, 180):
		_r(img, 0, y, 320, 1, Color(0.04, 0.03, 0.1, (y - 130) / 50.0 * 0.4))
	return img


## Dining-room window with the moon (level 3 background prop).
func _draw_moon_window() -> Image:
	var img := _new(40, 44)
	_r(img, 0, 0, 40, 44, WOOD_D)
	_vgrad(img, 3, 3, 34, 36, Color("1a2140"), Color("3b3470"), 5)
	_oval(img, 22, 7, 10, 10, Color("f4ecc8"))
	_oval(img, 25, 6, 9, 9, Color("1f2547"))
	for d in [Vector2i(8, 8), Vector2i(14, 20), Vector2i(30, 26), Vector2i(10, 30)]:
		_p(img, d.x, d.y, WHITE)
	_r(img, 19, 3, 2, 36, WOOD_D)
	_r(img, 3, 20, 34, 2, WOOD_D)
	_r(img, 0, 39, 40, 5, WOOD)
	_r(img, 0, 39, 40, 1, WOOD_L)
	return _outline(img)


# --- Finale: the family dinner -------------------------------------------------------

## Dining room under the lamp (finale background; the table is a separate sprite).
func _draw_bg_dining() -> Image:
	# Dining room under the lamp (the table is a separate sprite).
	var img := _new(320, 180)
	_r(img, 0, 0, 320, 180, Color("5b4a6e"))
	for x in range(0, 320, 16): # striped wallpaper with tiny flowers
		_r(img, x, 0, 6, 120, Color("66547a"))
		for y in range(10, 118, 22):
			_p(img, x + 11, y, Color("8a76a0"))
	_r(img, 0, 116, 320, 2, WOOD_L) # chair rail
	_r(img, 0, 118, 320, 6, WOOD_D)
	_r(img, 0, 124, 320, 56, Color("4a2c22")) # wooden floor
	for x in range(0, 320, 24):
		_r(img, x, 124, 1, 56, Color("3a2018"))
	_r(img, 40, 150, 240, 24, Color("7a3a3a")) # rug
	_frame(img, 44, 153, 232, 18, Color("c98d55"))
	# Window with the moon and curtains.
	_r(img, 24, 26, 56, 52, WOOD_D)
	_vgrad(img, 28, 30, 48, 44, Color("1a2140"), Color("3b3470"), 4)
	_oval(img, 56, 36, 12, 12, Color("f4ecc8"))
	_r(img, 51, 30, 2, 44, WOOD_D)
	_r(img, 18, 22, 10, 60, Color("8e3a3a"))
	_r(img, 76, 22, 10, 60, Color("8e3a3a"))
	_r(img, 16, 20, 72, 3, WOOD)
	# A family photo and a shelf with plates.
	_r(img, 108, 34, 22, 18, WOOD)
	_r(img, 110, 36, 18, 14, Color("c9b48a"))
	_oval(img, 113, 39, 4, 4, Color("8d5a3b"))
	_oval(img, 120, 38, 4, 4, Color("c68a5e"))
	_r(img, 112, 44, 14, 5, Color("3a8f8a"))
	_r(img, 196, 52, 52, 3, WOOD_L)
	for px in [202, 214, 226, 238]:
		_oval(img, px - 4, 42, 9, 10, Color("e8eef2"))
		_oval(img, px - 2, 44, 5, 6, Color("9aa6b2"))
	# Doorway to the kitchen.
	_r(img, 268, 40, 36, 84, WOOD_D)
	_r(img, 272, 44, 28, 80, Color("2a2238"))
	# Warm pool of lamp light.
	_line(img, Vector2i(160, 0), Vector2i(160, 20), INK2)
	_oval(img, 148, 18, 25, 10, Color("c98d55"))
	_r(img, 148, 23, 25, 5, Color(0, 0, 0, 0))
	_r(img, 157, 23, 7, 3, GOLD_L)
	_oval(img, 70, 20, 180, 150, Color(1.0, 0.85, 0.5, 0.16))
	_oval(img, 100, 40, 120, 100, Color(1.0, 0.85, 0.5, 0.12))
	return img


func _draw_table_big() -> Image:
	var img := _new(240, 46)
	_r(img, 0, 0, 240, 10, WOOD_L)
	_r(img, 0, 0, 240, 2, WOOD_LL)
	_r(img, 0, 10, 240, 6, WOOD)
	_r(img, 4, 10, 232, 3, CREAM) # tablecloth edge
	for x in range(4, 236, 8):
		_r(img, x, 13, 4, 2, RED)
	_r(img, 12, 16, 8, 30, WOOD_D)
	_r(img, 220, 16, 8, 30, WOOD_D)
	return _outline(img)


## A plate: empty, or with rice and beans to share.
func _draw_plate_empty() -> Image:
	var img := _new(22, 8)
	_oval(img, 0, 1, 22, 7, STEEL_L)
	_oval(img, 4, 2, 14, 4, WHITE)
	return _outline(img)


func _draw_plate_full() -> Image:
	# Rice and beans to share (no pickle on the plate).
	var img := _draw_plate_empty()
	_oval(img, 4, 0, 10, 5, WHITE)
	_p(img, 6, 1, CREAM)
	_oval(img, 12, 1, 6, 4, RED_D)
	_p(img, 13, 2, RED_L)
	return img



## Grandpa's umbrella, drawn apart from the 24x28 pickle frames (it does not fit
## inside them): red canopy with white panels and a scalloped rim, wooden shaft.
func _draw_umbrella() -> Image:
	var img := _new(26, 20)
	_oval(img, 1, 1, 24, 16, RED)
	_r(img, 1, 9, 24, 8, Color(0, 0, 0, 0)) # flat underside: keep the top half dome
	for sx in [5, 12, 19]:
		_oval(img, sx - 1, 2, 3, 7, WHITE if sx != 12 else RED_L)
	for sx in range(1, 25, 4): # scalloped rim
		_oval(img, sx, 7, 4, 3, RED_D)
	_r(img, 12, 0, 2, 2, WOOD_D) # tip
	_r(img, 12, 9, 1, 9, WOOD_D) # shaft
	_p(img, 13, 18, WOOD_D)
	_p(img, 14, 17, WOOD_D) # hook
	return _outline(img)


## Shows the umbrella over a grandpa sprite whenever it plays "glide". The hand
## position matches the grandpa's glide pose (frame pixel 16,12).
func attach_umbrella(s: AnimatedSprite2D) -> void:
	var u := Sprite2D.new()
	u.texture = tex("umbrella")
	s.add_child(u)
	var sync := func() -> void:
		u.visible = s.animation == "glide"
		u.position = s.offset + Vector2(-5.0 if s.flip_h else 4.0, -2.0 - 9.0)
	s.animation_changed.connect(sync)
	s.frame_changed.connect(sync)
	sync.call()



## Night garden (huerto) where Pepe and Pepín end up: stars, moon, the lit house
## window far away, a fence and vegetable beds on dark soil. Ground top: y 150.
func _draw_bg_garden() -> Image:
	var img := _new(320, 180)
	_vgrad(img, 0, 0, 320, 150, Color("141a38"), Color("3b3470"), 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 50:
		_p(img, rng.randi() % 320, rng.randi() % 80, Color(1, 1, 0.9, rng.randf_range(0.4, 1.0)))
	_oval(img, 40, 16, 20, 20, Color("f4efd2"))
	_oval(img, 46, 22, 4, 4, Color("d8d0a8"))
	_oval(img, 52, 18, 3, 3, Color("d8d0a8"))
	# The house far away, its kitchen window lit.
	_r(img, 210, 58, 90, 70, Color("2a2440"))
	for i in 12:
		_r(img, 204 + i * 4, 58 - i * 2, 102 - i * 8, 2, Color("3a2e50"))
	_r(img, 236, 80, 24, 20, WOOD_D)
	_vgrad(img, 238, 82, 20, 16, Color("ffe3a3"), Color("f0a050"), 3)
	_r(img, 247, 82, 2, 16, WOOD_D)
	_oval(img, 222, 66, 52, 52, Color(1.0, 0.8, 0.45, 0.10))
	# Fence.
	_r(img, 0, 112, 320, 3, WOOD)
	_r(img, 0, 128, 320, 3, WOOD)
	for x in range(4, 320, 14):
		_r(img, x, 104, 6, 46, WOOD_L)
		_r(img, x + 5, 104, 1, 46, WOOD)
		_r(img, x + 1, 102, 4, 2, WOOD_L)
	# Soil and vegetable beds.
	_r(img, 0, 150, 320, 30, Color("4a2c1e"))
	_r(img, 0, 150, 320, 2, Color("6a4430"))
	for x in range(10, 320, 26):
		_r(img, x, 160, 18, 4, Color("3a2016"))
		_oval(img, x + 2, 152, 7, 6, GREEN)
		_oval(img, x + 8, 151, 7, 7, GREEN_L)
		_p(img, x + 12, 155, ORANGE)
		_p(img, x + 5, 154, GREEN_D)
	return img
