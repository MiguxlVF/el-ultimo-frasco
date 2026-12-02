extends Node
## Global state: settings, saved progress, input map and screen changes.

signal settings_changed

const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://save.cfg"
const LAST_LEVEL := 3

var settings := {"master": 0.8, "music": 0.7, "sfx": 0.8, "touch": "auto", "fullscreen": false}
var progress := {"unlocked": 1, "facts": [], "best_seeds": {}}
var main: Node # set by main.gd


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	_load()
	apply_settings()


## Switches screen with a fade. Screens are listed in main.gd.
func goto(screen: String, args: Dictionary = {}) -> void:
	main.change_screen(screen, args)


## The story is linear: a new game starts with the intro, a saved one goes on
## with the next chapter. Facts found stay in the recipe book.
func continue_story() -> void:
	var n: int = progress.unlocked
	if n >= 2 and n <= LAST_LEVEL:
		goto("chapter", {"level": n})
	else:
		new_game()


func new_game() -> void:
	progress.unlocked = 1
	save_progress()
	goto("intro")


func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func use_touch() -> bool:
	match settings.touch:
		"on":
			return true
		"off":
			return false
	return is_mobile() # touch emulation makes desktop report a touchscreen, so trust the platform


func apply_settings() -> void:
	Audio.set_volume("Master", settings.master)
	Audio.set_volume("Music", settings.music)
	Audio.set_volume("SFX", settings.sfx)
	# Dev screenshots keep the window size given on the command line.
	if not is_mobile() and not OS.has_feature("web") and not is_dev_run():
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)
	settings_changed.emit()


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	apply_settings()
	_save(SETTINGS_PATH, "settings", settings)


func unlock_fact(id: String) -> bool:
	if id in progress.facts:
		return false
	progress.facts.append(id)
	save_progress()
	return true


func complete_level(level: int, seeds: int) -> void:
	progress.unlocked = maxi(progress.unlocked, level + 1)
	var key := str(level)
	progress.best_seeds[key] = maxi(progress.best_seeds.get(key, 0), seeds)
	save_progress()


func save_progress() -> void:
	if not is_dev_run(): # scripted test runs must never touch the player's save
		_save(SAVE_PATH, "progress", progress)


## True when the game runs a scripted dev screenshot (see main.gd).
func is_dev_run() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			return true
	return false


func _save(path: String, section: String, data: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for k in data:
		cfg.set_value(section, k, data[k])
	cfg.save(path)


func _load() -> void:
	for pair in [[SETTINGS_PATH, "settings", settings], [SAVE_PATH, "progress", progress]]:
		var cfg := ConfigFile.new()
		if cfg.load(pair[0]) != OK:
			continue
		var target: Dictionary = pair[2]
		for k in target:
			# Keep defaults when a saved value is missing or has the wrong type.
			var v: Variant = cfg.get_value(pair[1], k, target[k])
			if typeof(v) == typeof(target[k]):
				target[k] = v


func _setup_input() -> void:
	var map := {
		"move_left": [KEY_LEFT, KEY_A, JOY_BUTTON_DPAD_LEFT, [JOY_AXIS_LEFT_X, -1.0]],
		"move_right": [KEY_RIGHT, KEY_D, JOY_BUTTON_DPAD_RIGHT, [JOY_AXIS_LEFT_X, 1.0]],
		"move_down": [KEY_DOWN, KEY_S, JOY_BUTTON_DPAD_DOWN, [JOY_AXIS_LEFT_Y, 1.0]],
		"jump": [KEY_SPACE, KEY_W, KEY_UP, KEY_Z, JOY_BUTTON_A],
		"action": [KEY_E, KEY_X, KEY_SHIFT, JOY_BUTTON_X],
		"pause": [KEY_ESCAPE, KEY_P, JOY_BUTTON_START],
	}
	for action in map:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.4)
		for code in map[action]:
			var ev: InputEvent
			if code is Array:
				ev = InputEventJoypadMotion.new()
				ev.axis = code[0]
				ev.axis_value = code[1]
			elif code < 32: # joypad buttons are small ints; every key code is >= 32 (space)
				ev = InputEventJoypadButton.new()
				ev.button_index = code
			else:
				ev = InputEventKey.new()
				ev.physical_keycode = code
			InputMap.action_add_event(action, ev)
