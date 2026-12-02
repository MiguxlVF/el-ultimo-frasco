extends SceneTree
## Checks every level map: 15 equal rows per segment, one start, one exit,
## one fact card per level fact, and every fact and object id exists.
## Run: tools/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/level_check.gd

const KNOWN := ".#~B=^MVafdochkEPJjbp123456WSRXCTFqzYLGUginD"


func _initialize() -> void: # after the autoloads, so the player script compiles
	var errors: Array[String] = []
	for level in LevelData.LEVELS:
		var data: Dictionary = LevelData.LEVELS[level]
		var all := ""
		for si in data.segments.size():
			var seg: Array = data.segments[si]
			if seg.size() != 15:
				errors.append("level %d segment %d: %d rows, expected 15" % [level, si, seg.size()])
			for r in seg.size():
				var line: String = seg[r]
				if line.length() != (seg[0] as String).length():
					errors.append("level %d segment %d row %d: width %d, expected %d" % [level, si, r, line.length(), (seg[0] as String).length()])
				for ch in line:
					if not ch in KNOWN:
						errors.append("level %d segment %d row %d: unknown tile '%s'" % [level, si, r, ch])
				all += line
		for pair in [["P", 1], ["E", 1]]:
			if all.count(pair[0]) != pair[1]:
				errors.append("level %d: %d '%s', expected %d" % [level, all.count(pair[0]), pair[0], pair[1]])
		var cards := all.count("c") + all.count("i")
		if cards != Content.LEVEL_FACTS[level].size():
			errors.append("level %d: %d fact cards, %d facts" % [level, cards, Content.LEVEL_FACTS[level].size()])
		for id in Content.LEVEL_FACTS[level]:
			if not Content.FACTS.has(id):
				errors.append("level %d: unknown fact '%s'" % [level, id])
		errors.append_array(_low_ceilings(level, data.character))
		if not Content.HINT_KEYS.has(data.character) or not Content.HINT_TOUCH.has(data.character):
			errors.append("level %d: no controls hint for '%s'" % [level, data.character])
	for key in Content.OBJECT_FACTS:
		if not Content.FACTS.has(Content.OBJECT_FACTS[key]):
			errors.append("object %s: unknown fact" % key)
	for e in errors:
		printerr(e)
	print("level_check: %d levels, %d errors" % [LevelData.LEVELS.size(), errors.size()])
	quit(1 if errors.size() > 0 else 0)


## Floor spots where the level's pickle cannot stand up: the free space above
## the floor is shorter than the character. A tunnel with such a spot traps him.
func _low_ceilings(level: int, character: String) -> Array[String]:
	var out: Array[String] = []
	var solid := "#~BSRXYD"
	var grid := LevelData.grid(level)
	var stats: Dictionary = load("res://scripts/level/player.gd").STATS # loaded here: it needs the autoloads
	var tall: float = (stats[character].size as Vector2).y
	var need := floori(tall / 16.0) + 1 # tiles of free space needed (16 px tall needs 2: no squeezing)
	for r in range(1, grid.size() - 1):
		for c in grid[r].length():
			if grid[r][c] in solid or not grid[r + 1][c] in solid:
				continue # only empty cells standing on a solid tile
			var free := 0
			var y := r
			while y >= 0 and not grid[y][c] in solid:
				free += 1
				y -= 1
			if y >= 0 and free < need:
				out.append("level %d: col %d row %d: only %d tile(s) of headroom, %s needs %d" % [level, c, r, free, character, need])
	return out
