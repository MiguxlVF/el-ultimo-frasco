class_name Qr
## Minimal QR Code encoder: byte mode, error correction level L, versions 1-5
## (up to 106 bytes, enough for the UN link). Follows ISO/IEC 18004.

const DATA_CODEWORDS := [0, 19, 34, 55, 80, 108]
const EC_CODEWORDS := [0, 7, 10, 15, 20, 26]
const ALIGN := [[], [], [6, 18], [6, 22], [6, 26], [6, 30]]


## Returns the QR texture with a 4-module quiet zone; `px` pixels per module.
static func texture(text: String, px: int = 4) -> ImageTexture:
	var m := encode(text)
	var n := m.size()
	var img := Image.create_empty((n + 8) * px, (n + 8) * px, false, Image.FORMAT_RGB8)
	img.fill(Color.WHITE)
	for y in n:
		for x in n:
			if m[y][x]:
				img.fill_rect(Rect2i((x + 4) * px, (y + 4) * px, px, px), Color.BLACK)
	return ImageTexture.create_from_image(img)


## Returns the module matrix as rows of bools (true = dark).
static func encode(text: String) -> Array:
	var bytes := text.to_utf8_buffer()
	var ver := 1
	while ver <= 5 and bytes.size() + 2 > DATA_CODEWORDS[ver]:
		ver += 1
	assert(ver <= 5, "Text too long for this QR encoder")
	var data := _data_codewords(bytes, DATA_CODEWORDS[ver])
	data.append_array(_rs_remainder(data, _rs_divisor(EC_CODEWORDS[ver])))

	var size := ver * 4 + 17
	var mods := []
	var fn := []
	for y in size:
		mods.append([])
		fn.append([])
		for x in size:
			mods[y].append(false)
			fn[y].append(false)
	var setf := func(x: int, y: int, dark: bool) -> void:
		mods[y][x] = dark
		fn[y][x] = true

	for i in size: # timing patterns
		setf.call(6, i, i % 2 == 0)
		setf.call(i, 6, i % 2 == 0)
	for c in [[3, 3], [size - 4, 3], [3, size - 4]]: # finders + separators
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				var x: int = c[0] + dx
				var y: int = c[1] + dy
				if x >= 0 and y >= 0 and x < size and y < size:
					var d := maxi(absi(dx), absi(dy))
					setf.call(x, y, d != 2 and d != 4)
	var al: Array = ALIGN[ver]
	for ay in al:
		for ax in al:
			if (ax == 6 and ay == 6) or (ax == 6 and ay == al[-1]) or (ax == al[-1] and ay == 6):
				continue
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					setf.call(ax + dx, ay + dy, maxi(absi(dx), absi(dy)) != 1)
	_draw_format(mods, fn, 0, true) # reserve format areas

	# Zig-zag data placement.
	var i := 0
	var right := size - 1
	while right >= 1:
		if right == 6:
			right = 5
		for vert in size:
			for j in 2:
				var x := right - j
				var upward := ((right + 1) & 2) == 0
				var y := size - 1 - vert if upward else vert
				if not fn[y][x] and i < data.size() * 8:
					mods[y][x] = ((data[i >> 3] >> (7 - (i & 7))) & 1) == 1
					i += 1
		right -= 2

	# Pick the mask with the lowest penalty.
	var best := -1
	var best_score := 1 << 30
	for mask in 8:
		_apply_mask(mods, fn, mask)
		_draw_format(mods, fn, mask, false)
		var score := _penalty(mods)
		if score < best_score:
			best_score = score
			best = mask
		_apply_mask(mods, fn, mask) # XOR again to undo
	_apply_mask(mods, fn, best)
	_draw_format(mods, fn, best, false)
	return mods


static func _data_codewords(bytes: PackedByteArray, capacity: int) -> PackedByteArray:
	var bits: Array[int] = []
	var push := func(v: int, n: int) -> void:
		for k in range(n - 1, -1, -1):
			bits.append((v >> k) & 1)
	push.call(0b0100, 4) # byte mode
	push.call(bytes.size(), 8)
	for b in bytes:
		push.call(b, 8)
	push.call(0, mini(4, capacity * 8 - bits.size()))
	while bits.size() % 8 != 0:
		bits.append(0)
	var out := PackedByteArray()
	for k in range(0, bits.size(), 8):
		var v := 0
		for j in 8:
			v = (v << 1) | bits[k + j]
		out.append(v)
	var pad := 0xEC
	while out.size() < capacity:
		out.append(pad)
		pad = 0x11 if pad == 0xEC else 0xEC
	return out


static func _gf_mul(x: int, y: int) -> int:
	var z := 0
	for k in range(7, -1, -1):
		z = (z << 1) ^ ((z >> 7) * 0x11D)
		z ^= ((y >> k) & 1) * x
	return z


static func _rs_divisor(degree: int) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(degree)
	result[degree - 1] = 1
	var root := 1
	for k in degree:
		for j in degree:
			result[j] = _gf_mul(result[j], root)
			if j + 1 < degree:
				result[j] ^= result[j + 1]
		root = _gf_mul(root, 0x02)
	return result


static func _rs_remainder(data: PackedByteArray, divisor: PackedByteArray) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(divisor.size())
	for b in data:
		var factor := b ^ result[0]
		result.remove_at(0)
		result.append(0)
		for k in divisor.size():
			result[k] ^= _gf_mul(divisor[k], factor)
	return result


static func _draw_format(mods: Array, fn: Array, mask: int, reserve: bool) -> void:
	var size := mods.size()
	var data := (1 << 3) | mask # level L = 01
	var rem := data
	for k in 10:
		rem = (rem << 1) ^ ((rem >> 9) * 0x537)
	var bits := ((data << 10) | rem) ^ 0x5412
	var put := func(x: int, y: int, k: int) -> void:
		mods[y][x] = ((bits >> k) & 1) == 1
		if reserve:
			fn[y][x] = true
	for k in 6:
		put.call(8, k, k)
	put.call(8, 7, 6)
	put.call(8, 8, 7)
	put.call(7, 8, 8)
	for k in range(9, 15):
		put.call(14 - k, 8, k)
	for k in 8:
		put.call(size - 1 - k, 8, k)
	for k in range(8, 15):
		put.call(8, size - 15 + k, k)
	mods[size - 8][8] = true # dark module
	fn[size - 8][8] = true


static func _apply_mask(mods: Array, fn: Array, mask: int) -> void:
	var size := mods.size()
	for y in size:
		for x in size:
			if fn[y][x]:
				continue
			var inv := false
			match mask:
				0: inv = (x + y) % 2 == 0
				1: inv = y % 2 == 0
				2: inv = x % 3 == 0
				3: inv = (x + y) % 3 == 0
				4: inv = (x / 3 + y / 2) % 2 == 0
				5: inv = x * y % 2 + x * y % 3 == 0
				6: inv = (x * y % 2 + x * y % 3) % 2 == 0
				7: inv = ((x + y) % 2 + x * y % 3) % 2 == 0
			if inv:
				mods[y][x] = not mods[y][x]


## Simplified penalty (runs, 2x2 blocks, balance); any mask is valid, this only improves scanning.
static func _penalty(mods: Array) -> int:
	var size := mods.size()
	var score := 0
	var dark := 0
	for y in size:
		for x in size:
			if mods[y][x]:
				dark += 1
			if x < size - 1 and y < size - 1:
				var c: bool = mods[y][x]
				if mods[y][x + 1] == c and mods[y + 1][x] == c and mods[y + 1][x + 1] == c:
					score += 3
	for horizontal in [true, false]:
		for a in size:
			var run := 1
			for b in range(1, size):
				var cur: bool = mods[a][b] if horizontal else mods[b][a]
				var prev: bool = mods[a][b - 1] if horizontal else mods[b - 1][a]
				if cur == prev:
					run += 1
					if run == 5:
						score += 3
					elif run > 5:
						score += 1
				else:
					run = 1
	score += absi(dark * 20 - size * size * 10) / (size * size) * 10
	return score
