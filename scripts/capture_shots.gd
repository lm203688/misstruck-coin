extends SceneTree
## Deterministic screenshot + pointer-hit driver for The Misstruck Coin.
## Run with a real window, e.g.
##   MSC_SHOT_DIR=shots godot --path . --resolution 360x640 --script scripts/capture_shots.gd
## Window sizes 360x640 (portrait), 360x780 (tall) and 480x640 (tablet/wide)
## are supported; the design column centers itself on larger canvases.

const E = preload("res://scripts/engine.gd")

var main: Control
var out_dir := ""
var tag := ""
var pointer_ok := false


func _initialize() -> void:
	out_dir = OS.get_environment("MSC_SHOT_DIR")
	if out_dir == "":
		out_dir = "res://shots"
	tag = OS.get_environment("MSC_SHOT_TAG")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _shot(name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(name)
	var err := img.save_png(path)
	print("SHOT ", tag, " ", name, " ", img.get_width(), "x", img.get_height(), " err=", err)


func _solve_current() -> void:
	E.tap(main.level, main.state, int(main.level["odd"]))
	main._win_level()
	main.pulse_t = 0.0
	main.hint_pulse_t = 0.0
	main.shake_t = 0.0
	main.wrong_flash = {}


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)
	main.today_override = "2026-12-29"
	main.progress = {
		"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": false}, "current": 0,
	}
	main._normalize_progress()
	main._go_title()
	main.clock_t = 0.8
	await _frames(2)
	await _shot("01_title.png")

	# first plate, fresh (3x3 Florence)
	main._start_at(0)
	await _frames(3)
	await _shot("02_plate_01_fresh.png")

	# pointer path: tap a wrong coin through the real hit map
	await _frames(2)
	if main.coin_layout.is_empty():
		print("POINTER FAIL no coin layout")
	else:
		var o: Vector2 = main._offsets()
		var odd := int(main.level["odd"])
		var wrong_idx := (odd + 1) % int(main.level["count"])
		for c in main.coin_layout:
			if int(c["index"]) == wrong_idx:
				var target: Vector2 = o + (c["center"] as Vector2)
				main._pointer_down(target)
				break
		pointer_ok = int(main.state["wrong"]) == 1
		print("POINTER ", tag, " ok=", pointer_ok, " wrong=", main.state["wrong"])
	main._start_at(0)
	await _frames(2)

	# manual lamp lit on plate 1
	main._start_at(0)
	await _frames(2)
	main._on_button("lamp")
	main.hint_pulse_t = 0.8
	main.clock_t = 0.55
	await _frames(2)
	await _shot("03_plate_01_lamp.png")

	# plate 1 flawless solve
	main._start_at(0)
	await _frames(2)
	_solve_current()
	await _frames(2)
	await _shot("04_plate_01_solved.png")

	# two wrong strikes: red flash on the tapped wrong coins
	main._start_at(3)
	await _frames(2)
	var odd3 := int(main.level["odd"])
	main._tap_coin((odd3 + 1) % int(main.level["count"]))
	main._tap_coin((odd3 + 2) % int(main.level["count"]))
	main.clock_t = 0.25
	await _frames(1)
	await _shot("05_two_strikes.png")

	# hidden defect on plate 10 (reverse shown, fault on obverse)
	main._start_at(9)
	await _frames(3)
	await _shot("06_plate_10_reverse.png")
	main._on_button("flip")
	main.pulse_t = 0.0
	await _frames(2)
	await _shot("07_plate_10_obverse.png")

	# dense 6x6 plate 23 (London)
	main._start_at(118)
	await _frames(3)
	await _shot("08_plate_23_dense.png")

	# Venice mid-size plate 15 (5x5)
	main._start_at(38)
	await _frames(3)
	await _shot("09_venice_plate_15.png")

	# chapters with believable mid-game marks
	main.progress["solved"] = {}
	main.progress["ratings"] = {}
	main.progress["seen"] = {}
	for i in range(10):
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = "FLAWLESS" if i % 3 != 0 else "CLEARED"
	for i in range(24, 30):
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = "FLAWLESS" if i % 4 == 0 else "CLEARED"
	for i in range(48, 51):
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = "CLEARED"
	main.progress["solved"]["72"] = true
	main.progress["ratings"]["72"] = "FLAWLESS"
	for k in ["missing_ring", "extra_leaf", "extra_bead", "missing_petal", "rotated_rosette", "branch_fork", "extra_petal", "lily_shift", "double_ring", "mintmark_turn"]:
		main.progress["seen"][k] = true
	main._go_chapters()
	await _frames(2)
	await _shot("10_five_mints.png")

	# die book with ten faults exposed
	main._go_diebook()
	await _frames(2)
	await _shot("11_die_book.png")

	# daily assay for 29 Dec 2026
	main._start_daily()
	await _frames(3)
	await _shot("12_daily_assay.png")
	_solve_current()
	await _frames(2)
	await _shot("13_daily_solved.png")

	# settings
	main._go_settings()
	await _frames(2)
	await _shot("14_settings.png")

	# clean demo save so the local user profile has no demo marks
	main.progress = {
		"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": true}, "current": 0,
	}
	main._write_save()
	await _frames(1)
	print("CAPTURE DONE ", tag, " pointer_ok=", pointer_ok)
	quit(0 if pointer_ok else 2)
