extends RefCounted
## Pure rules for The Misstruck Coin.
## Every plate is a field of identical coins with one mis-struck odd coin.
## The player may flip the whole field once or more and may light the assay lamp
## after which three wrong strikes also reveal the warm rim of the odd coin.

const OBVERSE_DEFECTS := [
	"missing_ring", "double_ring", "missing_petal", "extra_petal",
	"rotated_rosette", "lily_shift", "legend_tick",
]
const REVERSE_DEFECTS := [
	"extra_leaf", "missing_leaf", "branch_fork", "privy_dot", "mintmark_turn",
]
const RIM_DEFECTS := ["extra_bead", "missing_bead"]
const ALL_DEFECTS := [
	"missing_ring", "double_ring", "missing_petal", "extra_petal", "rotated_rosette",
	"lily_shift", "legend_tick", "extra_leaf", "missing_leaf", "branch_fork",
	"privy_dot", "mintmark_turn", "extra_bead", "missing_bead",
]


static func defect_face(defect: String) -> int:
	if defect in REVERSE_DEFECTS:
		return 1
	return 0


static func initial_state(level: Dictionary) -> Dictionary:
	return {
		"face": int(level.get("face", 0)),
		"wrong": 0,
		"hinted": false,
		"solved": false,
		"wrong_indices": [],
		"flips": 0,
	}


static func flip_state(state: Dictionary) -> void:
	state["face"] = 1 - int(state["face"])
	state["flips"] = int(state["flips"]) + 1


static func light_lamp(state: Dictionary) -> bool:
	if bool(state["solved"]) or bool(state["hinted"]):
		return false
	state["hinted"] = true
	return true


static func tap(level: Dictionary, state: Dictionary, index: int) -> Dictionary:
	var out := {"correct": false, "solved": false, "hinted": false, "wrong": int(state["wrong"])}
	if bool(state["solved"]):
		out["solved"] = true
		out["already"] = true
		return out
	if index == int(level["odd"]):
		state["solved"] = true
		out["correct"] = true
		out["solved"] = true
		return out
	var wrong_list: Array = state["wrong_indices"]
	if not wrong_list.has(index):
		wrong_list.append(index)
	state["wrong"] = int(state["wrong"]) + 1
	if int(state["wrong"]) >= 3 and not bool(state["hinted"]):
		state["hinted"] = true
		out["hinted"] = true
	out["wrong"] = int(state["wrong"])
	out["hinted"] = bool(state["hinted"])
	return out


static func rating(state: Dictionary) -> String:
	if not bool(state["solved"]):
		return ""
	if int(state["wrong"]) == 0 and not bool(state["hinted"]):
		return "FLAWLESS"
	return "CLEARED"


static func date_key(date_iso: String) -> String:
	if date_iso.length() < 10:
		return "01-01"
	return date_iso.substr(5, 5)


static func long_date(date_iso: String) -> String:
	var parts := date_iso.split("-")
	if parts.size() != 3:
		return date_iso
	var months := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var mi := clampi(int(parts[1]) - 1, 0, 11)
	return "%d %s %d" % [int(parts[2]), months[mi], int(parts[0])]


static func mint_level_range(mint: int, total: int) -> Dictionary:
	var lo := mint * 24
	var hi := mini(total, lo + 24)
	return {"lo": lo, "hi": hi}


static func stage_label(cols: int, rows: int) -> String:
	return "%d x %d" % [cols, rows]