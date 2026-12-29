extends SceneTree
## Headless UI flow test for The Misstruck Coin.

const E = preload("res://scripts/engine.gd")

var main: Control
var fails := 0
var checks := 0


func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)

	main.today_override = "2026-12-29"
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {}, "settings": {"sound": false}, "current": 0}
	main._normalize_progress()
	main._go_title()
	await _frames(2)
	_ck(main.screen == "title", "boot to title")
	_ck(main.font_title != null and main.font_body != null, "fonts loaded")
	_ck(main.levels.size() == 120 and main.mints.size() == 5 and main.daily_map.size() == 366, "data loaded")

	# begin starts plate 1
	main._on_button("begin")
	await _frames(1)
	_ck(main.screen == "game" and not main.is_daily and main.level_index == 0, "begin starts plate 1")
	_ck(int(main.level["cols"]) == 3 and int(main.level["rows"]) == 3, "plate 1 is 3x3")
	_ck(int(main.state["wrong"]) == 0 and not bool(main.state["hinted"]), "initial state clean")

	# flip changes visible face and counts flips
	var f0 := int(main.state["face"])
	main._on_button("flip")
	_ck(int(main.state["face"]) == 1 - f0 and int(main.state["flips"]) == 1, "flip toggles face")
	main._on_button("flip")
	_ck(int(main.state["face"]) == f0 and int(main.state["flips"]) == 2, "second flip returns")

	# wrong taps and auto lamp on the third
	var odd := int(main.level["odd"])
	var cnt := int(main.level["count"])
	main._tap_coin((odd + 1) % cnt)
	_ck(int(main.state["wrong"]) == 1 and not bool(main.state["hinted"]), "first wrong strike")
	_ck(main.wrong_flash.has((odd + 1) % cnt), "wrong flash recorded")
	main._tap_coin((odd + 2) % cnt)
	_ck(int(main.state["wrong"]) == 2 and not bool(main.state["hinted"]), "second wrong strike")
	main._tap_coin((odd + 3) % cnt)
	_ck(int(main.state["wrong"]) == 3 and bool(main.state["hinted"]), "third strike lights lamp")
	main._tap_coin(odd)
	await _frames(1)
	_ck(main.solved_now, "odd coin solves plate")
	_ck(str(main.progress["ratings"]["0"]) == "CLEARED", "hinted solve is cleared")
	_ck(main.progress["seen"].has(str(main.level["defect"])), "fault catalog unlocks")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(main.SAVE_PATH))
	_ck(typeof(saved) == TYPE_DICTIONARY and saved["solved"].has("0"), "save contains solved plate 0")
	# tapping after solve is locked
	var wrong_before := int(main.state["wrong"])
	main._tap_coin((odd + 1) % cnt)
	_ck(int(main.state["wrong"]) == wrong_before, "solved plate ignores taps")

	# next plate via button
	main._on_button("next")
	await _frames(1)
	_ck(main.level_index == 1 and not main.solved_now, "next goes to plate 2")

	# lamp then flawless? lamp marks cleared
	main._on_button("lamp")
	_ck(bool(main.state["hinted"]), "manual lamp sets hinted")
	main._tap_coin(int(main.level["odd"]))
	_ck(str(main.progress["ratings"]["1"]) == "CLEARED", "lamp solve cleared")
	main._on_button("next")
	await _frames(1)
	_ck(main.level_index == 2, "next goes to plate 3")
	main._tap_coin(int(main.level["odd"]))
	_ck(str(main.progress["ratings"]["2"]) == "FLAWLESS", "clean solve is flawless")
	_ck(main._flawless_total() == 1, "flawless counter")

	# chapters screen and mint start picks first unsolved in Florence
	main._go_chapters()
	await _frames(1)
	_ck(main.screen == "chapters", "chapters screen")
	_ck(main._mint_solved(0) == 3, "firenze count 3")
	main._on_button("mint:0")
	await _frames(1)
	_ck(main.screen == "game" and main.level_index == 3, "mint tile resumes first unsolved")

	# go to London via mint tile starts at 96
	main._go_chapters()
	main._on_button("mint:4")
	await _frames(1)
	_ck(main.level_index == 96, "London tile starts at plate 1 of mint")
	_ck(int(main.level["mint"]) == 4, "mint 4 loaded")

	# hidden defect plate 10: reverse shown but fault on obverse; flipping reveals
	main._start_at(9)
	await _frames(1)
	_ck(int(main.level["defect_side"]) == 0 and int(main.state["face"]) == 1, "plate 10 starts on reverse")
	main._on_button("flip")
	_ck(int(main.state["face"]) == 0, "flip reveals obverse fault")

	# die book screen
	main._go_diebook()
	await _frames(1)
	_ck(main.screen == "diebook", "die book screen")
	_ck(main.progress["seen"].size() >= 2, "die book has unlocked entries")

	# daily assay for 29 Dec 2026
	main._on_button("daily")
	await _frames(1)
	_ck(main.screen == "game" and main.is_daily and main.daily_date == "2026-12-29", "daily opens")
	main._tap_coin(int(main.level["odd"]))
	await _frames(1)
	_ck(main.solved_now and main.progress["daily"].has("2026-12-29"), "daily solved recorded")
	main._on_button("next")
	_ck(main.screen == "title", "daily done returns title")

	# settings sound toggle and erase requires second press
	main._on_button("settings")
	_ck(main.screen == "settings", "settings screen")
	var s_before := bool(main.progress["settings"]["sound"])
	main._on_button("sound")
	var s_after := bool(main.progress["settings"]["sound"])
	_ck(s_after != s_before, "sound toggles")
	main._on_button("erase")
	_ck(main.reset_armed_t > 0.0 and main.progress["solved"].size() > 0, "erase first press arms only")
	main._on_button("erase")
	_ck(main.progress["solved"].is_empty() and main.progress["daily"].is_empty() and main.progress["seen"].is_empty(), "erase second press clears progress")
	_ck(bool(main.progress["settings"]["sound"]) == s_after, "erase keeps sound setting")

	# clean demo save
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {}, "settings": {"sound": true}, "current": 0}
	main._write_save()
	await _frames(1)
	print("SMOKE UI %d checks, %d fails" % [checks, fails])
	quit(0 if fails == 0 else 1)