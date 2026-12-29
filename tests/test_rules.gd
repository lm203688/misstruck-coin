extends SceneTree
## Headless rules + data integrity tests for The Misstruck Coin.

const E = preload("res://scripts/engine.gd")


func _check(cond: bool, msg: String, fails_ref: Array, total_ref: Array) -> void:
	total_ref[0] += 1
	if not cond:
		print("FAIL ", msg)
		fails_ref[0] += 1


func _initialize() -> void:
	var fails := [0]
	var total := [0]
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels.json"))
	var mints: Array = parsed["mints"]
	var defects: Dictionary = parsed["defects"]
	var levels: Array = parsed["levels"]
	var daily: Dictionary = parsed["daily"]

	# engine micro-checks
	_check(E.date_key("2026-12-29") == "12-29", "date_key", fails, total)
	_check(E.long_date("2026-12-29") == "29 DEC 2026", "long_date", fails, total)
	_check(E.defect_face("branch_fork") == 1, "reverse defect face", fails, total)
	_check(E.defect_face("missing_ring") == 0, "obverse defect face", fails, total)
	_check(E.rating({"solved": false, "wrong": 0, "hinted": false}) == "", "unsolved rating", fails, total)
	_check(E.rating({"solved": true, "wrong": 0, "hinted": false}) == "FLAWLESS", "flawless rating", fails, total)
	_check(E.rating({"solved": true, "wrong": 1, "hinted": false}) == "CLEARED", "cleared rating", fails, total)

	_check(levels.size() == 120, "120 campaign plates", fails, total)
	_check(mints.size() == 5, "5 mints", fails, total)
	_check(defects.size() == 14, "14 catalogue faults", fails, total)
	_check(daily.size() == 366, "366 daily keys", fails, total)
	_check(daily.has("02-29"), "leap day daily key", fails, total)
	var counts := {}
	for lv in levels:
		var mi := int(lv["mint"])
		counts[mi] = int(counts.get(mi, 0)) + 1
	for mi in range(5):
		_check(int(counts.get(mi, 0)) == 24, "mint %d has 24 plates" % mi, fails, total)

	var used := {}
	var sizes := {}
	for li in range(levels.size()):
		var lv: Dictionary = levels[li]
		_check(int(lv["id"]) == li, "plate id order %d" % li, fails, total)
		var cols := int(lv["cols"])
		var rows := int(lv["rows"])
		var cnt := int(lv["count"])
		_check(cols * rows == cnt, "plate %d count" % li, fails, total)
		_check(cnt >= 9 and cnt <= 36, "plate %d size range" % li, fails, total)
		sizes["%dx%d" % [cols, rows]] = true
		var odd := int(lv["odd"])
		_check(odd >= 0 and odd < cnt, "plate %d odd in range" % li, fails, total)
		var defect := str(lv["defect"])
		_check(defects.has(defect), "plate %d known defect %s" % [li, defect], fails, total)
		used[defect] = true
		_check(E.defect_face(defect) == int(lv["defect_side"]), "plate %d defect side" % li, fails, total)
		_check(int(lv["face"]) in [0, 1], "plate %d face binary" % li, fails, total)

		# fresh flawless solve
		var st := E.initial_state(lv)
		_check(int(st["face"]) == int(lv["face"]) and int(st["wrong"]) == 0 and not bool(st["solved"]), "plate %d initial state" % li, fails, total)
		E.flip_state(st)
		_check(int(st["face"]) == 1 - int(lv["face"]), "plate %d flip toggles" % li, fails, total)
		E.flip_state(st)
		_check(int(st["face"]) == int(lv["face"]) and int(st["flips"]) == 2, "plate %d flip back" % li, fails, total)
		var r0 := E.tap(lv, st, odd)
		_check(bool(r0["correct"]) and bool(r0["solved"]) and bool(st["solved"]), "plate %d odd solve" % li, fails, total)
		_check(E.rating(st) == "FLAWLESS", "plate %d flawless" % li, fails, total)
		var again := E.tap(lv, st, odd)
		_check(bool(again.get("already", false)), "plate %d already solved ignored" % li, fails, total)

		# three wrong strikes light the lamp
		var st2 := E.initial_state(lv)
		var w1 := (odd + 1) % cnt
		var w2 := (odd + 2) % cnt
		var w3 := (odd + 3) % cnt
		var res1 := E.tap(lv, st2, w1)
		_check(not bool(res1["correct"]) and int(res1["wrong"]) == 1 and not bool(res1["hinted"]), "plate %d wrong 1" % li, fails, total)
		var res1b := E.tap(lv, st2, w1)
		_check(int(res1b["wrong"]) == 2 and st2["wrong_indices"].size() == 1, "plate %d repeat wrong counts once in list" % li, fails, total)
		var res2 := E.tap(lv, st2, w2)
		_check(int(res2["wrong"]) == 3 and bool(res2["hinted"]), "plate %d third strike hints" % li, fails, total)
		var res3 := E.tap(lv, st2, w3)
		_check(int(res3["wrong"]) == 4 and bool(st2["hinted"]), "plate %d stays hinted" % li, fails, total)
		E.tap(lv, st2, odd)
		_check(E.rating(st2) == "CLEARED", "plate %d hinted clear rating" % li, fails, total)

		# manual lamp
		var st3 := E.initial_state(lv)
		var lit := E.light_lamp(st3)
		_check(lit and bool(st3["hinted"]), "plate %d lamp" % li, fails, total)
		_check(not E.light_lamp(st3), "plate %d lamp idempotent" % li, fails, total)
		E.tap(lv, st3, odd)
		_check(E.rating(st3) == "CLEARED", "plate %d lamp rating" % li, fails, total)

		# difficulty shape: earlier plates of each mint no larger than later
		if li % 24 > 0:
			var prev: Dictionary = levels[li - 1]
			_check(int(lv["count"]) >= int(prev["count"]), "plate %d non-shrinking" % li, fails, total)

	_check(sizes.size() == 8, "8 distinct grid sizes", fails, total)
	_check(used.size() == 14, "all 14 faults used in campaign", fails, total)

	for k in daily.keys():
		var d: Dictionary = daily[k]
		_check(int(d["mint"]) in [0, 1, 2, 3, 4], "daily %s mint" % str(k), fails, total)
		_check(defects.has(str(d["defect"])), "daily %s defect" % str(k), fails, total)
		_check(int(d["odd"]) >= 0 and int(d["odd"]) < int(d["count"]), "daily %s odd" % str(k), fails, total)
		_check(int(d["cols"]) * int(d["rows"]) == int(d["count"]), "daily %s count" % str(k), fails, total)
		var dst := E.initial_state(d)
		E.tap(d, dst, int(d["odd"]))
		_check(bool(dst["solved"]) and E.rating(dst) == "FLAWLESS", "daily %s solvable" % str(k), fails, total)

	var rng_daily_sizes := {}
	for k in daily.keys():
		var d: Dictionary = daily[k]
		rng_daily_sizes["%dx%d" % [int(d["cols"]), int(d["rows"])]] = true
	_check(rng_daily_sizes.size() == 4, "daily 4 grid sizes", fails, total)

	print("TESTS %d checks, %d fails" % [total[0], fails[0]])
	quit(0 if fails[0] == 0 else 1)
