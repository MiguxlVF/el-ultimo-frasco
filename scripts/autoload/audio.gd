extends Node
## Chiptune synthesizer. Music loops and sound effects are rendered in code
## (square, triangle and noise voices) into AudioStreamWAV and cached.
## Tracks render on worker threads so menus never hitch.

const RATE := 22050
## Pre-rendered music and effects (dev/bake_audio.gd). When a file is here the
## game loads it instead of synthesizing: no waiting on web and phones.
const BAKED := "res://assets/audio/%s.res"
const SFX_NAMES := ["boing", "break", "card", "checkpoint", "djump", "drip", "hurt", "interact", "jump",
	"land", "lose", "pop", "seed", "stomp", "ui_back", "ui_move", "ui_ok", "win"]

# Tokens are eighth notes. "." = rest, "-" = hold the previous note.
# Drums: k = kick, s = snare, h = hi-hat.
const TRACKS := {
	"menu": {"bpm": 120, "wave": "square", "duty": 0.25, "lead_vol": 0.20, "bass_vol": 0.30,
		"lead": "E5 G5 C6 G5 A5 - G5 . F5 A5 C6 A5 G5 - E5 . D5 F5 A5 F5 E5 G5 C6 E5 D5 - G4 B4 C5 - - . E5 G5 C6 G5 A5 - G5 E5 F5 - A5 - G5 E5 C5 . D5 E5 F5 D5 B4 - G4 . C5 - E5 - C5 - - .",
		"bass": "C3 - G3 - C3 - G3 - F2 - C3 - F2 - C3 - D3 - A3 - D3 - A3 - G2 - D3 - G2 - B2 - C3 - G3 - C3 - G3 - F2 - C3 - F2 - A2 - G2 - D3 - G2 - B2 - C3 - G2 - C3 - - -",
		"drums": "k . h . s . h . k . h . s . h . k . h . s . h . k . h . s . h h k . h . s . h . k . h . s . h . k . h . s . h . k . h . s s h ."},
	"intro": {"bpm": 80, "wave": "triangle", "duty": 0.5, "lead_vol": 0.30, "bass_vol": 0.28,
		"lead": "A4 - C5 - E5 - D5 C5 B4 - - - G4 - - . F4 - A4 - C5 - B4 A4 E4 - - - - - . . A4 - C5 - E5 - G5 F5 E5 - - - D5 - C5 . D5 - C5 B4 A4 - G#4 - A4 - - - - - . .",
		"bass": "A2 - - - E3 - - - G2 - - - D3 - - - F2 - - - C3 - - - E2 - - - B2 - - - A2 - - - E3 - - - C3 - - - G2 - - - D3 - - - E2 - - - A2 - - - - - - .",
		"drums": ""},
	"lesson": {"bpm": 108, "wave": "square", "duty": 0.5, "lead_vol": 0.14, "bass_vol": 0.28,
		"lead": "F5 . A5 . C6 . A5 . G5 . Bb5 . D6 . Bb5 . A5 . C6 . F6 . C6 . G5 F5 E5 G5 F5 - . .",
		"bass": "F2 . C3 . F2 . C3 . G2 . D3 . G2 . D3 . F2 . C3 . A2 . C3 . C3 . G2 . F2 - . .",
		"drums": "k . h h s . h . k . h h s . h . k . h h s . h . k . h h s s h ."},
	"level1": {"bpm": 150, "wave": "square", "duty": 0.25, "lead_vol": 0.17, "bass_vol": 0.30,
		"lead": "E5 . E5 G5 . B5 A5 G5 F#5 . D5 . F#5 A5 G5 F#5 E5 . E5 G5 . B5 D6 B5 C6 . B5 A5 B5 - - . G5 . G5 A5 . B5 C6 B5 A5 . F#5 . D5 E5 F#5 A5 G5 F#5 E5 D5 E5 G5 B5 D6 E6 - B5 - E5 - . .",
		"bass": "E2 E3 E2 E3 E2 E3 E2 E3 D2 D3 D2 D3 D2 D3 D2 D3 C2 C3 C2 C3 C2 C3 C2 C3 B1 B2 B1 B2 B1 B2 B1 B2 C2 C3 C2 C3 C2 C3 C2 C3 D2 D3 D2 D3 D2 D3 D2 D3 E2 E3 E2 E3 D2 D3 D2 D3 E2 E3 E2 E3 B1 B2 B1 B2",
		"drums": "k h s h k k s h k h s h k k s h k h s h k k s h k h s h k s s s k h s h k k s h k h s h k k s h k h s h k k s h k h s h s s s s"},
	"level2": {"bpm": 132, "wave": "square", "duty": 0.5, "lead_vol": 0.13, "bass_vol": 0.32,
		"lead": "D5 . F5 G5 A5 . G5 F5 E5 . C5 . D5 E5 F5 . D5 . F5 G5 A5 . C6 A5 G5 - - . E5 - - . F5 . A5 . C6 . A5 G5 F5 . E5 . D5 . C5 . D5 E5 F5 G5 A5 G5 F5 E5 D5 - - - A4 - - .",
		"bass": "D2 . D3 . D2 . D3 . C2 . C3 . C2 . C3 . D2 . D3 . D2 . D3 . G2 . G3 . G2 . G3 . F2 . F3 . F2 . F3 . C2 . C3 . C2 . C3 . Bb1 . Bb2 . A1 . A2 . D2 . D3 . D2 - - .",
		"drums": "k . h k s . h . k . h k s . h . k . h k s . h . k . h k s s h . k . h k s . h . k . h k s . h . k . h k s . h . k k s s s . s s"},
	# Level 3: a calm night walk for the grandpa (G major, unhurried).
	"level3": {"bpm": 96, "wave": "triangle", "duty": 0.5, "lead_vol": 0.26, "bass_vol": 0.26,
		"lead": "B4 - D5 - G5 - F#5 E5 D5 - - - B4 - C5 - A4 - C5 - E5 - D5 C5 B4 - - - A4 - - . G4 - B4 - D5 - G5 - A5 G5 F#5 - E5 - D5 - C5 - E5 - G5 - F#5 E5 D5 - A4 - B4 - - - - .",
		"bass": "G2 - D3 - G2 - D3 - E2 - B2 - E2 - B2 - C2 - G2 - C2 - G2 - D2 - A2 - D2 - A2 - G2 - D3 - G2 - D3 - E2 - B2 - E2 - B2 - C2 - G2 - D2 - A2 - G2 - D3 - G2 - - -",
		"drums": "k . . . h . . . k . . . h . . . k . . . h . . . k . . . h . h . k . . . h . . . k . . . h . . . k . . . h . . . k . . . h . . ."},
	# The grandpa's decision and the family dinner.
	"finale": {"bpm": 72, "wave": "triangle", "duty": 0.5, "lead_vol": 0.30, "bass_vol": 0.26,
		"lead": "E5 - - - D5 C5 B4 - C5 - - - A4 - - . F4 - A4 - C5 - E5 D5 C5 - - - B4 - - . A4 - C5 - E5 - G5 - F5 - E5 - D5 - C5 - D5 - E5 - C5 - A4 - B4 - - - C5 - - .",
		"bass": "A2 - - - E3 - - - F2 - - - C3 - - - D2 - - - A2 - - - E2 - - - B2 - - - F2 - - - C3 - - - C2 - - - G2 - - - D2 - - - G2 - - - C2 - - - - - - .",
		"drums": ""},
}

const NOTE_INDEX := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

var current_track := ""
var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _tracks: Dictionary = {}
var _sfx: Dictionary = {}
var _lock := Mutex.new()
var _tasks: Array[int] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = "SFX"
	_ambience.volume_db = -14.0
	add_child(_ambience)
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)
	# Pre-render every track on worker threads. A web build without threads
	# would run them all on the main thread at start, so there each track
	# renders the first time it plays instead.
	if ResourceLoader.exists(BAKED % "menu") or (OS.has_feature("web") and not OS.has_feature("threads")):
		return
	for name in TRACKS:
		_tasks.append(WorkerThreadPool.add_task(_track.bind(name)))


## Quitting while a track still renders would free this node under the worker.
func _exit_tree() -> void:
	for id in _tasks:
		WorkerThreadPool.wait_for_task_completion(id)


## linear volume 0..1 for "Master", "Music" or "SFX".
func set_volume(bus: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


func play_music(name: String) -> void:
	if name == current_track and _music.playing:
		return
	current_track = name
	var tw := create_tween()
	if _music.playing:
		tw.tween_property(_music, "volume_db", -40.0, 0.4)
	tw.tween_callback(func() -> void:
		_music.stream = _track(name)
		_music.volume_db = 0.0
		_music.play())


func stop_music() -> void:
	current_track = ""
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, 0.6)
	tw.tween_callback(_music.stop)


func set_ambience(on: bool) -> void:
	if on and not _ambience.playing:
		if not _sfx.has("_hum"):
			_sfx["_hum"] = _baked("_hum") if _baked("_hum") else _render_hum()
		_ambience.stream = _sfx["_hum"]
		_ambience.play()
	elif not on:
		_ambience.stop()


func sfx(name: String, pitch: float = 1.0) -> void:
	if not _sfx.has(name):
		var b := _baked(name)
		_sfx[name] = b if b else _render_sfx(name)
	for p in _sfx_pool:
		if not p.playing:
			p.stream = _sfx[name]
			p.pitch_scale = pitch
			p.play()
			return


# --- Music rendering -----------------------------------------------------------

func _baked(name: String) -> AudioStreamWAV:
	var path := BAKED % name
	return load(path) if ResourceLoader.exists(path) else null


func _track(name: String) -> AudioStreamWAV:
	_lock.lock()
	var s: AudioStreamWAV = _tracks.get(name)
	_lock.unlock()
	if s:
		return s
	s = _baked(name)
	if s:
		_lock.lock()
		_tracks[name] = s
		_lock.unlock()
		return s
	# Render outside the lock: the menu never waits for another track to finish.
	# At worst a track renders twice; the first copy stored wins.
	var fresh := _render_track(TRACKS[name])
	_lock.lock()
	if not _tracks.has(name):
		_tracks[name] = fresh
	s = _tracks[name]
	_lock.unlock()
	return s


func _render_track(spec: Dictionary) -> AudioStreamWAV:
	var step := 60.0 / float(spec.bpm) / 2.0
	var lead: PackedStringArray = spec.lead.split(" ", false)
	var bass: PackedStringArray = spec.bass.split(" ", false)
	var drums: PackedStringArray = spec.drums.split(" ", false)
	var steps := maxi(lead.size(), maxi(bass.size(), drums.size()))
	var buf := PackedFloat32Array()
	buf.resize(int(steps * step * RATE))
	_voice(buf, lead, step, spec.wave, spec.duty, spec.lead_vol)
	_voice(buf, bass, step, "triangle", 0.5, spec.bass_vol)
	_drums(buf, drums, step)
	return _to_wav(buf, true)


func _freq(note: String) -> float:
	var n: int = NOTE_INDEX[note[0]]
	var i := 1
	if note[i] == "#":
		n += 1
		i += 1
	elif note[i] == "b":
		n -= 1
		i += 1
	var midi := 12 * (int(note.substr(i)) + 1) + n
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


func _voice(buf: PackedFloat32Array, tokens: PackedStringArray, step: float, wave: String, duty: float, vol: float) -> void:
	var i := 0
	while i < tokens.size():
		var t := tokens[i]
		if t == "." or t == "-":
			i += 1
			continue
		var dur := 1
		while i + dur < tokens.size() and tokens[i + dur] == "-":
			dur += 1
		_tone(buf, int(i * step * RATE), dur * step * 0.92, _freq(t), _freq(t), wave, duty, vol)
		i += dur


func _drums(buf: PackedFloat32Array, tokens: PackedStringArray, step: float) -> void:
	for i in tokens.size():
		var start := int(i * step * RATE)
		match tokens[i]:
			"k":
				_tone(buf, start, 0.09, 150.0, 45.0, "sine", 0.5, 0.55)
			"s":
				_noise(buf, start, 0.12, 0.22)
				_tone(buf, start, 0.06, 190.0, 160.0, "triangle", 0.5, 0.15)
			"h":
				_noise(buf, start, 0.03, 0.08)


func _wave(phase: float, wave: String, duty: float) -> float:
	var ph := phase - floorf(phase)
	match wave:
		"square":
			return 1.0 if ph < duty else -1.0
		"triangle":
			return 4.0 * absf(ph - 0.5) - 1.0
		_:
			return sin(ph * TAU)


## Adds a tone (with linear pitch slide f0 -> f1) and a short attack/release envelope.
func _tone(buf: PackedFloat32Array, start: int, dur: float, f0: float, f1: float, wave: String, duty: float, vol: float) -> void:
	var n := int(dur * RATE)
	var phase := 0.0
	var release := maxi(1, int(n * 0.3))
	for j in n:
		var idx := start + j
		if idx >= buf.size():
			break
		var t := float(j) / n
		var env := minf(1.0, j / 60.0) * (1.0 if j < n - release else float(n - j) / release)
		phase += lerpf(f0, f1, t) / RATE
		buf[idx] += _wave(phase, wave, duty) * vol * env


func _noise(buf: PackedFloat32Array, start: int, dur: float, vol: float) -> void:
	var n := int(dur * RATE)
	var rng := RandomNumberGenerator.new() # own generator: tracks render on several threads
	rng.seed = start
	for j in n:
		var idx := start + j
		if idx >= buf.size():
			break
		buf[idx] += rng.randf_range(-1.0, 1.0) * vol * (1.0 - float(j) / n)


func _to_wav(buf: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = buf.size()
	return s


# --- Sound effects ---------------------------------------------------------------

func _render_sfx(name: String) -> AudioStreamWAV:
	var buf := PackedFloat32Array()
	buf.resize(int(0.7 * RATE))
	match name:
		"jump":
			_tone(buf, 0, 0.13, 300.0, 720.0, "square", 0.25, 0.3)
		"djump":
			_tone(buf, 0, 0.11, 520.0, 1100.0, "square", 0.125, 0.28)
		"land":
			_noise(buf, 0, 0.05, 0.25)
		"seed":
			_tone(buf, 0, 0.05, 988.0, 988.0, "square", 0.5, 0.22)
			_tone(buf, int(0.05 * RATE), 0.09, 1319.0, 1319.0, "square", 0.5, 0.22)
		"card":
			for i in 4:
				_tone(buf, int(i * 0.06 * RATE), 0.07, [1047.0, 1319.0, 1568.0, 2093.0][i], [1047.0, 1319.0, 1568.0, 2093.0][i], "square", 0.25, 0.2)
		"hurt":
			_tone(buf, 0, 0.28, 420.0, 110.0, "square", 0.5, 0.3)
			_noise(buf, 0, 0.12, 0.2)
		"stomp":
			_tone(buf, 0, 0.12, 240.0, 70.0, "square", 0.5, 0.3)
			_noise(buf, 0, 0.06, 0.25)
		"checkpoint":
			for i in 3:
				_tone(buf, int(i * 0.08 * RATE), 0.1, [784.0, 1047.0, 1319.0][i], [784.0, 1047.0, 1319.0][i], "triangle", 0.5, 0.4)
		"ui_move":
			_tone(buf, 0, 0.035, 880.0, 880.0, "square", 0.5, 0.15)
		"ui_ok":
			_tone(buf, 0, 0.09, 660.0, 990.0, "square", 0.25, 0.22)
		"ui_back":
			_tone(buf, 0, 0.09, 660.0, 440.0, "square", 0.25, 0.22)
		"interact":
			_tone(buf, 0, 0.05, 1200.0, 1200.0, "triangle", 0.5, 0.35)
			_tone(buf, int(0.05 * RATE), 0.08, 1600.0, 1600.0, "triangle", 0.5, 0.35)
		"drip":
			_tone(buf, 0, 0.07, 1400.0, 600.0, "sine", 0.5, 0.25)
		"boing":
			_tone(buf, 0, 0.25, 180.0, 760.0, "sine", 0.5, 0.45)
			_tone(buf, int(0.05 * RATE), 0.2, 360.0, 1200.0, "triangle", 0.5, 0.2)
		"break":
			_noise(buf, 0, 0.18, 0.35)
			_tone(buf, 0, 0.14, 160.0, 60.0, "square", 0.5, 0.25)
		"pop":
			_tone(buf, 0, 0.08, 200.0, 900.0, "sine", 0.5, 0.4)
		"win":
			var notes := [523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0]
			buf.resize(int(1.2 * RATE))
			for i in notes.size():
				_tone(buf, int(i * 0.12 * RATE), 0.16 if i < 5 else 0.4, notes[i], notes[i], "square", 0.25, 0.22)
		"lose":
			buf.resize(int(1.0 * RATE))
			for i in 3:
				_tone(buf, int(i * 0.18 * RATE), 0.22, [392.0, 330.0, 262.0][i], [392.0, 330.0, 262.0][i] * 0.97, "triangle", 0.5, 0.4)
	return _to_wav(buf, false)


## Low fridge hum for kitchen levels: 165 full cycles of 55 Hz in 3 s loops seamlessly.
func _render_hum() -> AudioStreamWAV:
	var buf := PackedFloat32Array()
	buf.resize(3 * RATE)
	var lp := 0.0
	for i in buf.size():
		lp = lp * 0.985 + _rng.randf_range(-1.0, 1.0) * 0.015
		buf[i] = sin(TAU * 55.0 * i / RATE) * 0.12 + sin(TAU * 110.0 * i / RATE) * 0.04 + lp * 1.5
	return _to_wav(buf, true)
