extends Control
## The Misstruck Coin - a Renaissance odd-coin assay puzzle.
## Screens: title, five mints, game plate (campaign or daily), die book, settings.

const E = preload("res://scripts/engine.gd")
const LEVELS_PATH := "res://data/levels.json"
const SAVE_PATH := "user://misstruck_coin_save.json"

const W := 360.0
const H := 640.0

const BG := Color("120b08")
const BG2 := Color("1d120c")
const VELVET := Color("2b130f")
const GOLD := Color("e3b85b")
const GOLD_HI := Color("ffe6a6")
const GOLD_DIM := Color("a98542")
const BRONZE := Color("a9713e")
const PAPER := Color("f1e4c6")
const PAPER_DIM := Color("c8b996")
const INK := Color("24160c")
const MUTED := Color("bca783")
const RED_WAX := Color("a33a31")
const GREEN_PAT := Color("6aa38c")
const PANEL := Color("21130d")
const PANEL_HI := Color("301a12")

const RIM_DEFECTS := ["extra_bead", "missing_bead"]

var data: Dictionary = {}
var mints: Array = []
var defects: Dictionary = {}
var levels: Array = []
var daily_map: Dictionary = {}
var palettes: Array = []

var font_title: Font
var font_title_semi: Font
var font_body: Font
var font_body_bold: Font

var screen := "title"
var level_index := 0
var level: Dictionary = {}
var state: Dictionary = {}
var is_daily := false
var daily_date := ""
var solved_now := false
var wrong_flash: Dictionary = {}
var shake_t := 0.0
var pulse_t := 0.0
var hint_pulse_t := 0.0
var clock_t := 0.0
var reset_armed_t := 0.0

var progress: Dictionary = {}
var today_override := ""
var seen_return := "title"

var buttons: Dictionary = {}
var coin_layout: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_fonts()
	_load_levels()
	_load_save()
	resized.connect(queue_redraw)
	set_process(true)
	_go_title()


func _load_fonts() -> void:
	font_title = ThemeDB.fallback_font
	font_title_semi = ThemeDB.fallback_font
	font_body = ThemeDB.fallback_font
	font_body_bold = ThemeDB.fallback_font
	var a = load("res://assets/fonts/NotoSerifDisplay-Bold.ttf")
	if a is Font:
		font_title = a
	var b = load("res://assets/fonts/NotoSerifDisplay-SemiBold.ttf")
	if b is Font:
		font_title_semi = b
	var c = load("res://assets/fonts/Lato-Regular.ttf")
	if c is Font:
		font_body = c
	var d = load("res://assets/fonts/Lato-Bold.ttf")
	if d is Font:
		font_body_bold = d
	palettes = [
		{"base": Color("d6a548"), "light": Color("ffe7a8"), "dark": Color("7c541a"), "deep": Color("3a2409"), "hot": Color("ffd37a")},
		{"base": Color("b9bbb2"), "light": Color("f4f2e4"), "dark": Color("5f625c"), "deep": Color("282b27"), "hot": Color("ecefe6")},
		{"base": Color("b17b48"), "light": Color("e9c091"), "dark": Color("5a381f"), "deep": Color("2a180d"), "hot": Color("efb47c")},
		{"base": Color("c8b277"), "light": Color("f6e8b8"), "dark": Color("6e5b32"), "deep": Color("342916"), "hot": Color("ffe9a8")},
		{"base": Color("cf9834"), "light": Color("ffda8b"), "dark": Color("5e3e0e"), "deep": Color("2f1c07"), "hot": Color("ffd37a")},
	]


func _load_levels() -> void:
	var f := FileAccess.open(LEVELS_PATH, FileAccess.READ)
	if f == null:
		push_error("levels.json missing")
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		data = parsed
		mints = data.get("mints", [])
		defects = data.get("defects", {})
		levels = data.get("levels", [])
		daily_map = data.get("daily", {})


func _normalize_progress() -> void:
	if typeof(progress) != TYPE_DICTIONARY:
		progress = {}
	for k in ["solved", "ratings", "daily", "seen"]:
		if typeof(progress.get(k)) != TYPE_DICTIONARY:
			progress[k] = {}
	var st = progress.get("settings")
	if typeof(st) != TYPE_DICTIONARY:
		st = {}
		progress["settings"] = st
	if typeof(st.get("sound")) != TYPE_BOOL:
		st["sound"] = true
	if typeof(progress.get("current")) != TYPE_FLOAT and typeof(progress.get("current")) != TYPE_INT:
		progress["current"] = 0


func _load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var parsed = JSON.parse_string(f.get_as_text())
		if typeof(parsed) == TYPE_DICTIONARY:
			progress = parsed
	_normalize_progress()


func _write_save() -> void:
	_normalize_progress()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(progress))


func _sound_on() -> bool:
	var st: Dictionary = progress.get("settings", {})
	return bool(st.get("sound", true))


func _today() -> String:
	if today_override != "":
		return today_override
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


# ------------------------------------------------------------------ navigation

func _go_title() -> void:
	screen = "title"
	solved_now = false
	reset_armed_t = 0.0
	queue_redraw()


func _go_chapters() -> void:
	screen = "chapters"
	solved_now = false
	queue_redraw()


func _go_settings() -> void:
	screen = "settings"
	solved_now = false
	reset_armed_t = 0.0
	queue_redraw()


func _go_diebook() -> void:
	screen = "diebook"
	solved_now = false
	queue_redraw()


func _start_at(idx: int) -> void:
	if levels.is_empty():
		return
	is_daily = false
	seen_return = "chapters"
	level_index = clampi(idx, 0, levels.size() - 1)
	progress["current"] = level_index
	_write_save()
	level = levels[level_index]
	_after_load()


func _start_daily() -> void:
	daily_date = _today()
	var key := E.date_key(daily_date)
	var d = daily_map.get(key, null)
	if typeof(d) != TYPE_DICTIONARY:
		var keys := daily_map.keys()
		keys.sort()
		d = daily_map[keys[0]]
	is_daily = true
	seen_return = "title"
	level = d
	_after_load()


func _after_load() -> void:
	state = E.initial_state(level)
	wrong_flash = {}
	solved_now = false
	shake_t = 0.0
	pulse_t = 0.0
	hint_pulse_t = 0.0
	if is_daily and progress["daily"].has(daily_date):
		state["solved"] = true
		solved_now = true
	screen = "game"
	queue_redraw()


func _process(delta: float) -> void:
	clock_t += delta
	var animating := false
	if pulse_t > 0.0:
		pulse_t = maxf(0.0, pulse_t - delta)
		animating = true
	if shake_t > 0.0:
		shake_t = maxf(0.0, shake_t - delta)
		animating = true
	if hint_pulse_t > 0.0:
		hint_pulse_t = maxf(0.0, hint_pulse_t - delta)
		animating = true
	if reset_armed_t > 0.0:
		reset_armed_t = maxf(0.0, reset_armed_t - delta)
		animating = true
	if screen == "title":
		animating = true
	if not wrong_flash.is_empty():
		var drop: Array = []
		for k in wrong_flash.keys():
			wrong_flash[k] = float(wrong_flash[k]) - delta
			if float(wrong_flash[k]) <= 0.0:
				drop.append(k)
		for k in drop:
			wrong_flash.erase(k)
		animating = true
	if screen == "game" and not solved_now and bool(state.get("hinted", false)):
		animating = true
	if animating:
		queue_redraw()


# ---------------------------------------------------------------- interactions

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer_down(event.position)
		accept_event()


func _pointer_down(pos: Vector2) -> void:
	pos -= _offsets()
	var hit_button := ""
	for id in buttons.keys():
		if (buttons[id] as Rect2).has_point(pos):
			hit_button = str(id)
			break
	if hit_button != "":
		_on_button(hit_button)
		return
	if screen != "game" or solved_now:
		return
	for c in coin_layout:
		var d: Vector2 = pos - (c["center"] as Vector2)
		if d.length() <= float(c["r"]):
			_tap_coin(int(c["index"]))
			return


func _tap_coin(index: int) -> void:
	if screen != "game" or solved_now:
		return
	var res := E.tap(level, state, index)
	if bool(res.get("correct", false)):
		_win_level()
		return
	wrong_flash[index] = 0.42
	shake_t = 0.22
	pulse_t = 0.18
	_play_thud()
	if bool(res.get("hinted", false)):
		hint_pulse_t = 1.0
		_play_tone(740.0, 0.08, 0.06)
	queue_redraw()


func _win_level() -> void:
	solved_now = true
	var rating := E.rating(state)
	if is_daily:
		progress["daily"][daily_date] = true
	else:
		progress["solved"][str(level_index)] = true
		progress["ratings"][str(level_index)] = rating
		var defect := str(level.get("defect", ""))
		if defect != "":
			progress["seen"][defect] = true
	_write_save()
	_play_chime()
	queue_redraw()


func _on_button(id: String) -> void:
	match id:
		"begin":
			_start_at(_first_unsolved())
		"chapters":
			_go_chapters()
		"daily":
			_start_daily()
		"diebook":
			_go_diebook()
		"settings":
			_go_settings()
		"back":
			if screen == "game":
				if is_daily:
					_go_title()
				else:
					_go_chapters()
			else:
				_go_title()
		"next":
			if is_daily:
				_go_title()
			elif level_index + 1 < levels.size():
				_start_at(level_index + 1)
			else:
				_go_chapters()
		"lamp":
			if screen == "game" and not solved_now:
				if E.light_lamp(state):
					hint_pulse_t = 1.0
					_play_tone(660.0, 0.06, 0.06)
					queue_redraw()
		"flip":
			if screen == "game" and not solved_now:
				E.flip_state(state)
				pulse_t = 0.2
				_play_click()
				queue_redraw()
		"sound":
			var st: Dictionary = progress["settings"]
			st["sound"] = not bool(st.get("sound", true))
			_write_save()
			if bool(st["sound"]):
				_play_tone(520.0, 0.04, 0.07)
			queue_redraw()
		"erase":
			if reset_armed_t > 0.0:
				progress["solved"] = {}
				progress["ratings"] = {}
				progress["daily"] = {}
				progress["seen"] = {}
				progress["current"] = 0
				reset_armed_t = 0.0
				_write_save()
				_play_tone(180.0, 0.07, 0.08)
			else:
				reset_armed_t = 4.0
			queue_redraw()
		_:
			if id.begins_with("mint:"):
				var mi := int(id.substr(5))
				_start_at(_first_unsolved_in_mint(mi))


func _play_tone(freq: float, dur: float, vol: float) -> void:
	if not _sound_on():
		return
	var p := AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.10
	p.stream = gen
	p.volume_db = -8.0
	add_child(p)
	p.play()
	var pb = p.get_stream_playback()
	if pb is AudioStreamGeneratorPlayback:
		var n := int(22050.0 * dur)
		for i in range(n):
			var env := 1.0 - float(i) / float(maxi(n - 1, 1))
			var s := sin(TAU * freq * float(i) / 22050.0)
			if s > 0.0:
				s = sqrt(s)
			else:
				s = -sqrt(-s)
			var v := s * vol * env
			pb.push_frame(Vector2(v, v))
	get_tree().create_timer(dur + 0.2).timeout.connect(p.queue_free)


func _play_click() -> void:
	_play_tone(980.0, 0.025, 0.05)
	_play_tone(1320.0, 0.035, 0.04)


func _play_thud() -> void:
	_play_tone(180.0, 0.06, 0.08)


func _play_chime() -> void:
	_play_tone(523.25, 0.10, 0.09)
	get_tree().create_timer(0.10).timeout.connect(func(): _play_tone(659.25, 0.10, 0.09))
	get_tree().create_timer(0.20).timeout.connect(func(): _play_tone(783.99, 0.16, 0.10))
	get_tree().create_timer(0.31).timeout.connect(func(): _play_tone(1046.5, 0.18, 0.08))


func _mint_levels(mi: int) -> Array:
	var out: Array = []
	for i in range(levels.size()):
		if int(levels[i].get("mint", -1)) == mi:
			out.append(i)
	return out


func _mint_solved(mi: int) -> int:
	var n := 0
	for i in _mint_levels(mi):
		if progress["solved"].has(str(i)):
			n += 1
	return n


func _first_unsolved_in_mint(mi: int) -> int:
	var idxs := _mint_levels(mi)
	for i in idxs:
		if not progress["solved"].has(str(i)):
			return i
	if idxs.size() > 0:
		return int(idxs[0])
	return 0


func _first_unsolved() -> int:
	for i in range(levels.size()):
		if not progress["solved"].has(str(i)):
			return i
	return 0


func _solved_total() -> int:
	var n := 0
	for i in range(levels.size()):
		if progress["solved"].has(str(i)):
			n += 1
	return n


func _flawless_total() -> int:
	var n := 0
	for k in progress["ratings"].keys():
		if str(progress["ratings"][k]) == "FLAWLESS":
			n += 1
	return n


# ---------------------------------------------------------------------- drawing

func _offsets() -> Vector2:
	var vw := size.x
	var vh := size.y
	if vw <= 0.0:
		vw = W
	if vh <= 0.0:
		vh = H
	return Vector2((vw - W) * 0.5, (vh - H) * 0.5)


func _draw() -> void:
	buttons.clear()
	coin_layout.clear()
	var o := _offsets()
	draw_set_transform(o, 0.0, Vector2.ONE)
	_draw_backdrop(o)
	match screen:
		"title":
			_draw_title()
		"chapters":
			_draw_chapters()
		"game":
			_draw_game()
		"diebook":
			_draw_diebook()
		"settings":
			_draw_settings()
	_draw_frame_overlay(o)


func _draw_backdrop(o: Vector2) -> void:
	var cw := maxf(size.x, W)
	var ch := maxf(size.y, H)
	draw_rect(Rect2(-o.x, -o.y, cw, ch), BG)
	# velvet gradient glow
	draw_circle(Vector2(180, 240), 280.0, Color(VELVET, 0.55))
	draw_circle(Vector2(180, 180), 180.0, Color(Color("3a1b12"), 0.35))
	draw_circle(Vector2(40, 600), 180.0, Color(Color("3d1b13"), 0.28))
	# guilloche corner rings
	for center in [Vector2(12, 12), Vector2(348, 12), Vector2(12, 628), Vector2(348, 628)]:
		for rr in [42.0, 58.0, 74.0]:
			_draw_ring(center, rr, Color(GOLD, 0.055), 1.0, 48)


func _draw_frame_overlay(o: Vector2) -> void:
	var cw := maxf(size.x, W)
	var ch := maxf(size.y, H)
	# fine screen-edge vignette bars
	draw_line(Vector2(-o.x, 8), Vector2(cw - o.x, 8), Color(GOLD, 0.22), 1.0)
	draw_line(Vector2(-o.x, ch - o.y - 8), Vector2(cw - o.x, ch - o.y - 8), Color(GOLD, 0.12), 1.0)
	draw_line(Vector2(8, -o.y), Vector2(8, ch - o.y), Color(GOLD, 0.10), 1.0)
	draw_line(Vector2(cw - 8, -o.y), Vector2(cw - 8, ch - o.y), Color(GOLD, 0.10), 1.0)


func _draw_ring(center: Vector2, radius: float, color: Color, width: float = 1.0, segs: int = 36) -> void:
	draw_arc(center, radius, 0.0, TAU, segs, color, width, true)


func _panel(rect: Rect2, fill: Color, border: Color, border_w: int = 1, radius: int = 8) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_right = border_w
	sb.border_width_top = border_w
	sb.border_width_bottom = border_w
	draw_style_box(sb, rect)


func _button(id: String, rect: Rect2, label: String, primary: bool = false, small: bool = false) -> void:
	buttons[id] = rect
	if primary:
		_panel(rect, Color(GOLD, 0.96), GOLD_HI, 1, 8)
		_text_c(font_body_bold, label, rect.position.x + rect.size.x * 0.5, rect.position.y + rect.size.y * 0.5 + 5.0, 14.0 if small else 16.0, INK)
	else:
		_panel(rect, Color(PANEL_HI, 0.90), Color(GOLD_DIM, 0.75), 1, 8)
		_text_c(font_body_bold, label, rect.position.x + rect.size.x * 0.5, rect.position.y + rect.size.y * 0.5 + 5.0, 11.0 if small else 13.0, GOLD_HI)


func _text_l(font: Font, text: String, x: float, baseline: float, fsize: float, color: Color) -> void:
	draw_string(font, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize)), color)


func _text_r(font: Font, text: String, x_right: float, baseline: float, fsize: float, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize))).x
	draw_string(font, Vector2(x_right - w, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize)), color)


func _text_c(font: Font, text: String, cx: float, baseline: float, fsize: float, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize))).x
	draw_string(font, Vector2(cx - w * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize)), color)


func _spaced_c(font: Font, text: String, cx: float, baseline: float, fsize: float, color: Color, gap: float) -> void:
	var total := 0.0
	for i in range(text.length()):
		total += font.get_string_size(text.substr(i, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize))).x
	total += gap * float(maxi(0, text.length() - 1))
	var x := cx - total * 0.5
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		draw_string(font, Vector2(x, baseline), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize)), color)
		x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fsize))).x + gap


func _header(label: String, back_label: String = "< BACK") -> void:
	_panel(Rect2(12, 14, 76, 30), Color(PANEL, 0.88), Color(GOLD_DIM, 0.65), 1, 15)
	buttons["back"] = Rect2(12, 14, 76, 30)
	_text_c(font_body_bold, back_label, 50, 34, 10.5, GOLD_HI)
	_text_c(font_title_semi, label, 180, 37, 14.0, GOLD_HI)
	draw_line(Vector2(20, 52), Vector2(340, 52), Color(GOLD, 0.28), 1.0)


# ------------------------------------------------------------------- coin art

func _rot(p: Vector2, ang: float) -> Vector2:
	var ca := cos(ang)
	var sa := sin(ang)
	return Vector2(p.x * ca - p.y * sa, p.x * sa + p.y * ca)


func _leaf_poly(center: Vector2, ang: float, length: float, width: float) -> PackedVector2Array:
	var pts := [Vector2(0, -length * 0.52), Vector2(width * 0.55, 0), Vector2(0, length * 0.52), Vector2(-width * 0.55, 0)]
	var out := PackedVector2Array()
	for p in pts:
		out.append(center + _rot(p, ang))
	return out


func _draw_rosette(center: Vector2, r: float, petals: int, rotation: float, col: Color, deep: Color) -> void:
	for layer in [1, 0]:
		var c := deep if layer == 1 else col
		var off := Vector2(r * 0.04, r * 0.05) if layer == 1 else Vector2.ZERO
		for i in range(petals):
			var ang := rotation + TAU * float(i) / float(petals)
			var p := center + off + Vector2(cos(ang), sin(ang)) * r * 0.62
			draw_circle(p, r * 0.28, c)
		draw_circle(center + off, r * 0.30, c)
	draw_circle(center + Vector2(-r * 0.12, -r * 0.14), r * 0.18, Color(1, 1, 1, 0.35))


func _draw_lily(center: Vector2, r: float, col: Color, deep: Color) -> void:
	var center_poly := PackedVector2Array([
		Vector2(0, -0.42), Vector2(0.12, -0.15), Vector2(0.10, 0.22), Vector2(0, 0.32), Vector2(-0.10, 0.22), Vector2(-0.12, -0.15)
	])
	for layer in [1, 0]:
		var c := deep if layer == 1 else col
		var off := Vector2(r * 0.055, r * 0.065) if layer == 1 else Vector2.ZERO
		var pts := PackedVector2Array()
		for p in center_poly:
			pts.append(center + off + p * r)
		draw_colored_polygon(pts, c)
		for sign in [-1.0, 1.0]:
			var side := _leaf_poly(center + off + Vector2(sign * r * 0.12, r * 0.10), sign * 0.62, r * 0.60, r * 0.29)
			draw_colored_polygon(side, c)
		var band := PackedVector2Array([
			center + off + Vector2(-r * 0.20, r * 0.14), center + off + Vector2(r * 0.20, r * 0.14),
			center + off + Vector2(r * 0.17, r * 0.25), center + off + Vector2(-r * 0.17, r * 0.25)
		])
		draw_colored_polygon(band, c)


func _draw_mintmark(center: Vector2, r: float, mint_idx: int, col: Color, rotated: bool) -> void:
	var flip := -1.0 if rotated else 1.0
	if mint_idx == 0:
		for dx in [-0.20, 0.0, 0.20]:
			var p := center + Vector2(dx * r * flip, -absf(dx) * r * 0.55 * flip)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 0.11), p + Vector2(r * 0.085, r * 0.08), p + Vector2(-r * 0.085, r * 0.08)]), col)
	elif mint_idx == 1:
		for dx in [-0.24, 0.0, 0.24]:
			draw_circle(center + Vector2(dx * r * flip, 0), r * 0.09, col)
	elif mint_idx == 2:
		draw_line(center + Vector2(-r * 0.24 * flip, 0), center + Vector2(r * 0.24 * flip, 0), col, maxf(1.0, r * 0.09), true)
		draw_line(center + Vector2(0, -r * 0.24 * flip), center + Vector2(0, r * 0.24 * flip), col, maxf(1.0, r * 0.09), true)
	elif mint_idx == 3:
		draw_arc(center, r * 0.18, 0, TAU, 20, col, maxf(1.0, r * 0.09), true)
	else:
		for dx in [-0.22, 0.0, 0.22]:
			draw_line(center + Vector2(dx * r, -r * 0.20 * flip), center + Vector2(dx * r, r * 0.20 * flip), col, maxf(1.0, r * 0.085), true)


func _draw_coin(center: Vector2, r: float, face: int, defect: String, mint_idx: int, is_odd: bool, hinted: bool, wrong_t: float, solved_ring: bool) -> void:
	var pal: Dictionary = palettes[mint_idx % palettes.size()]
	var base: Color = pal["base"]
	var light: Color = pal["light"]
	var dark: Color = pal["dark"]
	var deep: Color = pal["deep"]
	var hot: Color = pal["hot"]
	var shown_defect := ""
	if is_odd and defect != "":
		if defect in RIM_DEFECTS or face == E.defect_face(defect):
			shown_defect = defect
	# hint halo
	if hinted and is_odd:
		var pulse := 0.5 + 0.5 * sin(clock_t * 4.2)
		draw_circle(center, r * 1.26, Color(hot, 0.09 + 0.07 * pulse))
		_draw_ring(center, r * 1.20, Color(hot, 0.55 + 0.30 * pulse), 1.6, 36)
	# drop shadow
	draw_circle(center + Vector2(0, r * 0.10), r * 1.03, Color(0, 0, 0, 0.38))
	# outer metal rim
	draw_circle(center, r, deep)
	draw_circle(center, r * 0.935, base)
	# rim top-left sheen
	draw_arc(center, r * 0.90, -2.72, -1.30, 18, Color(light, 0.58), r * 0.10, true)
	draw_arc(center, r * 0.90, 0.45, 1.25, 10, Color(hot, 0.24), r * 0.07, true)
	# rim beading
	var bead_count := 20
	if shown_defect == "extra_bead":
		bead_count = 21
	elif shown_defect == "missing_bead":
		bead_count = 19
	for i in range(bead_count):
		var ang := -PI * 0.5 + TAU * float(i) / float(bead_count)
		var bp := center + Vector2(cos(ang), sin(ang)) * r * 0.875
		draw_circle(bp, maxf(0.48, r * 0.043), Color(deep, 0.92))
		draw_circle(bp + Vector2(-r * 0.014, -r * 0.016), maxf(0.26, r * 0.022), Color(light, 0.55))
	# inner field
	draw_circle(center, r * 0.785, Color(base.darkened(0.10), 1.0))
	draw_circle(center + Vector2(-r * 0.10, -r * 0.14), r * 0.55, Color(light, 0.08))
	# ring(s)
	var has_ring := shown_defect != "missing_ring"
	if has_ring:
		_draw_ring(center, r * 0.70, Color(dark, 0.95), maxf(0.7, r * 0.055), 32)
		draw_arc(center, r * 0.665, -2.6, -1.1, 14, Color(light, 0.33), maxf(0.5, r * 0.022), true)
	if shown_defect == "double_ring":
		_draw_ring(center, r * 0.61, Color(dark, 0.95), maxf(0.55, r * 0.038), 32)
	# legend ticks
	var tick_count := 12
	if shown_defect == "legend_tick":
		tick_count = 13
	for i in range(tick_count):
		var ang := -PI * 0.5 + TAU * (float(i) + 0.5) / float(tick_count)
		var p1 := center + Vector2(cos(ang), sin(ang)) * r * 0.72
		var p2 := center + Vector2(cos(ang), sin(ang)) * r * 0.775
		draw_line(p1, p2, Color(dark, 0.85), maxf(0.45, r * 0.028), true)
	# face emblems
	if face == 0:
		# rosette at twelve o'clock
		var petals := 6
		var rot := -PI * 0.5
		if shown_defect == "extra_petal":
			petals = 7
		elif shown_defect == "missing_petal":
			petals = 5
		elif shown_defect == "rotated_rosette":
			rot += PI / 6.0
		var rose_c := center + Vector2(0, -r * 0.44)
		_draw_rosette(rose_c, r * 0.30, petals, rot, Color(dark, 0.95), Color(deep, 0.85))
		# central lily
		var lily_c := center + Vector2(0, r * 0.03)
		if shown_defect == "lily_shift":
			lily_c += Vector2(r * 0.145, -r * 0.055)
		_draw_lily(lily_c, r, Color(light, 0.93), Color(deep, 0.72))
		# small denomination dots under lily
		for dx in [-0.18, 0.18]:
			draw_circle(center + Vector2(dx * r, r * 0.42), maxf(0.45, r * 0.032), Color(dark, 0.8))
	else:
		# reverse: shield at center, olive wreath around it
		var shield_c := center + Vector2(0, -r * 0.05)
		var shield := PackedVector2Array([
			shield_c + Vector2(0, -r * 0.31), shield_c + Vector2(r * 0.23, -r * 0.17),
			shield_c + Vector2(r * 0.20, r * 0.12), shield_c + Vector2(0, r * 0.34),
			shield_c + Vector2(-r * 0.20, r * 0.12), shield_c + Vector2(-r * 0.23, -r * 0.17)
		])
		draw_colored_polygon(shield, Color(deep, 0.62))
		var inner := PackedVector2Array([
			shield_c + Vector2(0, -r * 0.23), shield_c + Vector2(r * 0.16, -r * 0.12),
			shield_c + Vector2(r * 0.14, r * 0.08), shield_c + Vector2(0, r * 0.24),
			shield_c + Vector2(-r * 0.14, r * 0.08), shield_c + Vector2(-r * 0.16, -r * 0.12)
		])
		draw_colored_polygon(inner, Color(base.lightened(0.08), 0.9))
		# wreath stems and leaves
		var leaf_count := 8
		var leaf_span := 0.46
		for side in [-1.0, 1.0]:
			var sf: float = float(side)
			var pts := PackedVector2Array()
			for k in range(19):
				var t: float = float(k) / 18.0
				# arc from near bottom centre up the side
				var a: float = PI * 0.5 - sf * 0.18 + sf * t * PI * 0.66
				var rr: float = r * (0.59 - 0.05 * t)
				pts.append(center + Vector2(cos(a), sin(a)) * rr)
			draw_polyline(pts, Color(deep, 0.80), maxf(0.65, r * 0.04), true)
		for k in range(4):
			for side in [-1.0, 1.0]:
				var sf: float = float(side)
				var t: float = (float(k) + 0.62) / 4.55
				var a: float = PI * 0.5 - sf * 0.18 + sf * t * PI * 0.66
				var rr: float = r * (0.585 - 0.05 * t)
				var lc: Vector2 = center + Vector2(cos(a), sin(a)) * rr
				var tangent_a: float = a + sf * PI * 0.5
				_draw_leaf(lc, tangent_a, r * leaf_span * (1.0 - 0.08 * k), r * 0.145, Color(light, 0.95), Color(deep, 0.72), sf > 0.0 and k == 3 and shown_defect == "extra_leaf")
				if sf > 0.0 and k == 3 and shown_defect == "missing_leaf":
					# overdraw the missing leaf in field tone
					draw_circle(lc, r * 0.115, Color(base.darkened(0.12), 1.0))
		if shown_defect == "extra_leaf":
			var ea := PI * 0.5 - 0.18 + 0.92 * PI * 0.66
			var ep := center + Vector2(cos(ea), sin(ea)) * r * 0.545 + Vector2(-r * 0.08, -r * 0.13)
			_draw_leaf(ep, ea + PI * 0.5, r * 0.42, r * 0.13, Color(light, 0.95), Color(deep, 0.72), false)
		if shown_defect == "branch_fork":
			var fp := center + Vector2(-r * 0.42, -r * 0.18)
			draw_line(fp, fp + Vector2(-r * 0.23, -r * 0.15), Color(deep, 0.92), maxf(0.8, r * 0.055), true)
			draw_line(fp + Vector2(-r * 0.03, 0), fp + Vector2(-r * 0.19, r * 0.06), Color(light, 0.55), maxf(0.45, r * 0.022), true)
		var mm := center + Vector2(0, r * 0.38)
		_draw_mintmark(mm, r * 0.78, mint_idx, Color(deep, 0.9), shown_defect == "mintmark_turn")
		if shown_defect == "privy_dot":
			draw_circle(center + Vector2(r * 0.29, r * 0.33), maxf(0.65, r * 0.06), Color(deep, 0.92))
			draw_circle(center + Vector2(r * 0.29 - r * 0.015, r * 0.33 - r * 0.02), maxf(0.28, r * 0.025), Color(light, 0.6))
	# specular glint
	draw_circle(center + Vector2(-r * 0.40, -r * 0.50), r * 0.09, Color(1, 1, 1, 0.30))
	# wrong tap flash
	if wrong_t > 0.0:
		draw_circle(center, r * 1.05, Color(RED_WAX, 0.22 * (wrong_t / 0.42)))
		_draw_ring(center, r * 1.06, Color(RED_WAX, 0.85 * (wrong_t / 0.42)), 1.5, 32)
		# small x at upper-right
		var xc := center + Vector2(r * 0.70, -r * 0.70)
		draw_line(xc + Vector2(-3, -3), xc + Vector2(3, 3), Color(PAPER, 0.85), 1.5, true)
		draw_line(xc + Vector2(3, -3), xc + Vector2(-3, 3), Color(PAPER, 0.85), 1.5, true)
	if solved_ring and is_odd:
		_draw_ring(center, r * 1.12, Color(hot, 0.95), 2.0, 36)


func _draw_leaf(center: Vector2, ang: float, length: float, width: float, col: Color, deep: Color, skip: bool = false) -> void:
	if skip:
		return
	var pts := _leaf_poly(center + Vector2(length * 0.05, length * 0.06), ang, length, width)
	draw_colored_polygon(pts, deep)
	var main_pts := _leaf_poly(center, ang, length, width)
	draw_colored_polygon(main_pts, col)
	# center vein
	var tip := center + _rot(Vector2(length * 0.30, 0), ang)
	var tail := center + _rot(Vector2(-length * 0.30, 0), ang)
	draw_line(tail, tip, Color(deep, 0.55), maxf(0.4, width * 0.08), true)


# --------------------------------------------------------------------- screens

func _draw_title() -> void:
	_spaced_c(font_body_bold, "COMPILE ERRORS  ·  VOLUME II", 180, 32, 9.5, GOLD, 1.6)
	var cx := 180.0 + sin(clock_t * 0.8) * 2.0
	var cy := 148.0 + sin(clock_t * 1.5) * 1.5
	draw_circle(Vector2(180, 150), 96.0, Color(GOLD, 0.06))
	_draw_ring(Vector2(180, 150), 92.0, Color(GOLD, 0.16), 1.0, 48)
	_draw_coin(Vector2(cx, cy), 70.0, 1, "branch_fork", 0, false, false, 0.0, false)
	# small companion coins
	_draw_coin(Vector2(88, 176), 19.0, 0, "", 1, false, false, 0.0, false)
	_draw_coin(Vector2(275, 172), 19.0, 0, "", 2, false, false, 0.0, false)
	_text_c(font_title, "THE", 180, 282, 19.0, GOLD_HI)
	_text_c(font_title, "MISSTRUCK", 180, 332, 43.0, PAPER)
	_text_c(font_title, "COIN", 180, 384, 45.0, GOLD_HI)
	_spaced_c(font_body_bold, "FIVE MINTS  ·  ONE FALSE STRIKE", 180, 407, 9.8, MUTED, 1.1)
	_text_c(font_body, "Plates sealed  %d / 120   ·   Flawless  %d" % [_solved_total(), _flawless_total()], 180, 428, 10.5, PAPER_DIM)
	_button("begin", Rect2(46, 446, 268, 46), "ENTER THE MINT", true)
	_button("chapters", Rect2(46, 502, 131, 38), "FIVE MINTS", false, true)
	_button("diebook", Rect2(183, 502, 131, 38), "DIE BOOK", false, true)
	_button("daily", Rect2(46, 548, 131, 38), "DAILY ASSAY", false, true)
	_button("settings", Rect2(183, 548, 131, 38), "SETTINGS", false, true)
	_text_c(font_body, "120 plates  ·  no account  ·  offline", 180, 616, 9.5, Color(MUTED, 0.72))


func _draw_chapters() -> void:
	_header("THE FIVE MINTS")
	_text_c(font_body, "One workshop at a time. Every plate hides a single mis-struck coin.", 180, 78, 10.2, MUTED)
	var y := 96.0
	for mi in range(mints.size()):
		var m: Dictionary = mints[mi]
		var rect := Rect2(16, y, 328, 88)
		var hover := false
		_panel(rect, Color(PANEL, 0.88), Color(GOLD_DIM, 0.55), 1, 9)
		buttons["mint:%d" % mi] = rect
		var pal: Dictionary = palettes[mi % palettes.size()]
		draw_circle(Vector2(56, y + 44), 32, Color(pal["base"], 0.10))
		_draw_coin(Vector2(56, y + 44), 26, 0, "", mi, false, false, 0.0, false)
		_text_l(font_title, str(m["name"]), 98, y + 31, 21.0, PAPER)
		_text_l(font_body_bold, "%s  ·  %s" % [str(m["year"]), str(m["metal"]).to_upper()], 98, y + 49, 9.4, GOLD)
		_text_l(font_body, str(m["seal"]) + "  ·  " + str(m["motto"]), 98, y + 66, 8.3, MUTED)
		var got := _mint_solved(mi)
		_text_r(font_body_bold, "%d / 24" % got, 332, y + 28, 11.5, GOLD_HI)
		var bar_bg := Rect2(276, y + 42, 54, 5)
		_panel(bar_bg, Color(GOLD_DIM, 0.20), Color.TRANSPARENT, 0, 2)
		if got > 0:
			_panel(Rect2(276, y + 42, 54.0 * float(got) / 24.0, 5), GOLD, Color.TRANSPARENT, 0, 2)
		_text_r(font_body, "PLATE %02d" % clampi(got + 1, 1, 24), 332, y + 68, 8.7, MUTED)
		y += 96.0
	_button("diebook", Rect2(16, 584, 156, 36), "DIE BOOK  %d / 14" % progress["seen"].size(), false, true)
	_button("back", Rect2(188, 584, 156, 36), "BACK TO TITLE", false, true)


func _draw_diebook() -> void:
	_header("DIE BOOK")
	var total_faults := defects.size()
	_text_c(font_body, "Faults you have exposed on sealed plates. %d / %d catalogued." % [progress["seen"].size(), total_faults], 180, 78, 10.0, MUTED)
	var keys: Array = []
	for k in ["missing_ring", "double_ring", "missing_petal", "extra_petal", "rotated_rosette", "lily_shift", "legend_tick", "extra_leaf", "missing_leaf", "branch_fork", "privy_dot", "mintmark_turn", "extra_bead", "missing_bead"]:
		if defects.has(k):
			keys.append(k)
	var col_w := 164.0
	var row_h := 66.0
	var start_y := 88.0
	for i in range(keys.size()):
		var k := str(keys[i])
		var info: Dictionary = defects[k]
		var col := i % 2
		var row := i / 2
		var x := 16.0 + col * (col_w + 12.0)
		var y := start_y + row * (row_h + 5.0)
		var rect := Rect2(x, y, col_w, row_h)
		var unlocked: bool = progress["seen"].has(k)
		_panel(rect, Color(PANEL, 0.86) if unlocked else Color("170e0a"), Color(GOLD_DIM, 0.55) if unlocked else Color("3d2b1c"), 1, 7)
		var face := int(info.get("face", 0))
		var pal_i := i % mints.size()
		if unlocked:
			_draw_coin(Vector2(x + 29, y + 33), 21.0, face, k, pal_i, true, false, 0.0, false)
			_text_l(font_title_semi, str(info.get("name", k)), x + 58, y + 25, 11.0, PAPER)
			_text_l(font_body_bold, ("OBVERSE" if face == 0 else "REVERSE"), x + 58, y + 42, 8.0, GOLD)
			_text_l(font_body, str(info.get("note", "")).substr(0, 24), x + 58, y + 55, 7.2, MUTED)
		else:
			draw_circle(Vector2(x + 29, y + 33), 21.0, Color("291810"))
			_text_c(font_title, "?", x + 29, y + 40, 20.0, Color(GOLD_DIM, 0.6))
			_text_l(font_title_semi, "UNSTRUCK", x + 58, y + 28, 11.5, Color(GOLD_DIM, 0.8))
			_text_l(font_body, "Seal a plate to reveal.", x + 58, y + 45, 7.8, Color(MUTED, 0.6))
	_button("back", Rect2(92, 588, 176, 36), "BACK TO TITLE", false, true)


func _draw_settings() -> void:
	_header("SETTINGS")
	# sound
	_panel(Rect2(20, 82, 320, 70), Color(PANEL, 0.88), Color(GOLD_DIM, 0.55), 1, 9)
	_text_l(font_title_semi, "Sound", 38, 111, 18.0, PAPER)
	_text_l(font_body, "Struck-metal clicks, assay chimes and low thuds.", 38, 130, 9.2, MUTED)
	var sound_on := _sound_on()
	_panel(Rect2(258, 100, 68, 32), Color(GOLD, 0.95) if sound_on else Color("2a1a12"), GOLD_HI if sound_on else Color(GOLD_DIM, 0.7), 1, 16)
	buttons["sound"] = Rect2(258, 100, 68, 32)
	_text_c(font_body_bold, "ON" if sound_on else "OFF", 292, 121, 12.0, INK if sound_on else MUTED)
	# offline note
	_panel(Rect2(20, 168, 320, 112), Color(PANEL, 0.70), Color(GOLD_DIM, 0.35), 1, 9)
	_text_l(font_title_semi, "The assayer's pledge", 38, 197, 16.0, GOLD_HI)
	_text_l(font_body, "No account. No network. No purchases.", 38, 220, 10.4, PAPER_DIM)
	_text_l(font_body, "Your sealed plates stay on this device only.", 38, 238, 10.4, PAPER_DIM)
	_text_l(font_body, "Sound is synthesised on the fly; no audio files.", 38, 256, 9.4, MUTED)
	# erase
	_panel(Rect2(20, 296, 320, 92), Color(PANEL, 0.70), Color(RED_WAX, 0.45), 1, 9)
	_text_l(font_title_semi, "Erase progress", 38, 323, 16.0, PAPER)
	_text_l(font_body, "Clears sealed plates, ratings, daily assays", 38, 343, 8.9, MUTED)
	_text_l(font_body, "and the die book.", 38, 357, 8.9, MUTED)
	buttons["erase"] = Rect2(250, 316, 78, 34)
	_panel(Rect2(250, 316, 78, 34), Color(RED_WAX, 0.30), Color(RED_WAX, 0.9), 1, 6)
	_text_c(font_body_bold, "HOLD" if reset_armed_t <= 0.0 else "SURE?", 289, 338, 10.5, PAPER)
	_button("back", Rect2(92, 588, 176, 36), "BACK TO TITLE", false, true)


func _draw_game() -> void:
	var mint_idx := int(level.get("mint", 0))
	var m: Dictionary = mints[mint_idx % mints.size()]
	var is_obverse := int(state.get("face", 0)) == 0
	var pal: Dictionary = palettes[mint_idx % palettes.size()]
	# header
	if is_daily:
		_header("DAILY ASSAY", "< TITLE")
	else:
		_header("%s  ·  %s" % [str(m["name"]).to_upper(), str(m["code"])], "< MINTS")
	# title block
	if is_daily:
		_text_c(font_title, "TODAY'S MISSTRUCK COIN", 180, 78, 20.0, PAPER)
		_text_c(font_body_bold, E.long_date(daily_date) + "  ·  " + str(m["name"]).to_upper() + "  ·  " + str(m["metal"]).to_upper(), 180, 97, 9.0, GOLD)
	else:
		_text_c(font_title, str(m["name"]).to_upper(), 180, 79, 25.0, PAPER)
		_text_c(font_body_bold, "%s  ·  PLATE %02d / 24  ·  %s" % [str(m["metal"]).to_upper(), int(level.get("plate", 1)), str(m["seal"]).to_upper()], 180, 98, 9.0, GOLD)
	# status row
	var strikes := int(state.get("wrong", 0))
	var max_dots := 3
	_text_l(font_body_bold, "STRIKES", 22, 122, 8.8, MUTED)
	for i in range(max_dots):
		var dx := 76.0 + i * 16.0
		var dy := 117.0
		var lit := strikes > i
		draw_circle(Vector2(dx, dy), 4.8, RED_WAX if lit else Color("3a251a"))
		_draw_ring(Vector2(dx, dy), 4.8, Color(GOLD_DIM, 0.65), 1.0, 16)
		if lit:
			draw_circle(Vector2(dx - 1.2, dy - 1.2), 1.2, Color(PAPER, 0.55))
	var face_txt := "OBVERSE · LILY" if is_obverse else "REVERSE · BRANCH"
	_text_r(font_body_bold, face_txt, 338, 122, 8.8, GOLD_HI)
	if bool(state.get("hinted", false)):
		_text_c(font_body_bold, "LAMP LIT · WARM RIM MARKED", 180, 141, 8.3, GOLD_HI)
	# board
	var cols := int(level.get("cols", 4))
	var rows := int(level.get("rows", 4))
	var odd := int(level.get("odd", -1))
	var defect := str(level.get("defect", ""))
	var area_x := 16.0
	var area_y := 150.0
	var area_w := 328.0
	var area_h := 342.0
	var cell := minf(area_w / float(cols), area_h / float(rows))
	var board_w := cell * float(cols)
	var board_h := cell * float(rows)
	var x0 := 180.0 - board_w * 0.5
	var y0 := area_y + (area_h - board_h) * 0.5
	var coin_r := minf(cell * 0.435, 42.0)
	# soft assay dish behind coins
	_panel(Rect2(x0 - 8, y0 - 8, board_w + 16, board_h + 16), Color("1a0f0a", 0.55), Color(GOLD, 0.14), 1, 14)
	var shake := 0.0
	if shake_t > 0.0:
		shake = sin(shake_t * 90.0) * 2.2
	for i in range(cols * rows):
		var c := i % cols
		var rr := i / cols
		var cpos := Vector2(x0 + (float(c) + 0.5) * cell + shake, y0 + (float(rr) + 0.5) * cell)
		var wt := float(wrong_flash.get(i, 0.0))
		coin_layout.append({"index": i, "center": cpos, "r": coin_r})
		_draw_coin(cpos, coin_r, int(state.get("face", 0)), defect, mint_idx, i == odd, bool(state.get("hinted", false)), wt, solved_now)
	# face caption under board
	_text_c(font_body, "Tap the coin that was struck from the wrong die.  Flip the field to read the other face.", 180, 513, 8.8, MUTED)
	# bottom controls
	if not solved_now:
		_button("lamp", Rect2(22, 548, 150, 46), "LAMP", false)
		_button("flip", Rect2(188, 548, 150, 46), "FLIP FACE", true)
		_text_c(font_body, "Three wrong strikes light the lamp for you.", 180, 617, 9.2, Color(MUTED, 0.78))
	else:
		_button("lamp", Rect2(22, 548, 150, 46), "LAMP", false)
		_button("flip", Rect2(188, 548, 150, 46), "FLIP FACE", true)
		_draw_solved_panel(mint_idx, m)


func _draw_solved_panel(mint_idx: int, m: Dictionary) -> void:
	var rating := E.rating(state)
	var defect := str(level.get("defect", ""))
	var info: Dictionary = defects.get(defect, {"name": defect, "note": ""})
	var face := E.defect_face(defect)
	var panel := Rect2(34, 204, 292, 266)
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.34))
	_panel(panel, Color("1a0d08", 0.97), GOLD, 1, 12)
	_panel(Rect2(panel.position.x + 6, panel.position.y + 6, panel.size.x - 12, panel.size.y - 12), Color(PANEL, 0.4), Color(GOLD, 0.32), 1, 8)
	_draw_coin(Vector2(180, 252), 34.0, face, defect, mint_idx, true, false, 0.0, false)
	_text_c(font_title, "STRUCK TRUE", 180, 316, 26.0, GOLD_HI)
	# rating ribbon
	var is_flawless := rating == "FLAWLESS"
	_panel(Rect2(107, 327, 146, 25), Color(GOLD, 0.94) if is_flawless else Color("3a2b20"), GOLD_HI if is_flawless else Color(GOLD_DIM, 0.8), 1, 12)
	_text_c(font_body_bold, "FLAWLESS SCAN" if is_flawless else "CLEARED", 180, 344, 10.8, INK if is_flawless else PAPER_DIM)
	_text_c(font_title_semi, str(info.get("name", defect)), 180, 379, 17.5, PAPER)
	_text_c(font_body, str(info.get("note", "")), 180, 398, 9.6, MUTED)
	_text_c(font_body_bold, ("OBVERSE" if face == 0 else "REVERSE") + "  ·  " + str(m["name"]).to_upper() + "  ·  " + str(m["metal"]).to_upper(), 180, 418, 8.8, GOLD)
	if is_daily:
		_button("next", Rect2(100, 432, 160, 26), "DONE", true, true)
	else:
		_button("next", Rect2(50, 432, 160, 26), "NEXT PLATE", true, true)
		_button("back", Rect2(218, 432, 92, 26), "MINTS", false, true)
	# keep bottom controls hidden under modal; present only modal buttons
	buttons.erase("lamp")
	buttons.erase("flip")