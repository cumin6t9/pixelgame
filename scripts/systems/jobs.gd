class_name JobSystem
extends RefCounted
## Per-job independent XP (locked decision). Job XP gives higher pay,
## faster work, new tasks, promotions, and global reputation — it NEVER
## improves physical attributes. Safe jobs pay less and progress slower;
## adventuring pays more and is riskier.

const XP_PER_SHIFT := 10
const XP_PER_LEVEL := 100
const PROMOTION_LEVELS := {3: "Apprentice", 6: "Worker", 10: "Master"}

const JOBS := {
	"bakery": {"id": "bakery", "name": "Bakery", "base_pay": 8,
		"risky": false, "tasks": ["Knead dough", "Bake bread", "Serve customers", "Manage the oven"]},
	"blacksmith": {"id": "blacksmith", "name": "Blacksmith", "base_pay": 10,
		"risky": false, "tasks": ["Pump bellows", "Forge nails", "Forge tools", "Forge weapons"]},
	"farming": {"id": "farming", "name": "Farming", "base_pay": 7,
		"risky": false, "tasks": ["Water crops", "Harvest wheat", "Tend livestock", "Manage fields"]},
	"adventuring": {"id": "adventuring", "name": "Adventuring", "base_pay": 25,
		"risky": true, "tasks": ["Clear thugs from the road", "Escort a merchant", "Explore the old mine", "Hunt in the forest"]},
}

var xp: Dictionary = {}  # job_id -> int
var employed: Dictionary = {}  # job_id -> bool (can be lost, e.g. SCP-686)
var shifts_worked: Dictionary = {}

func _init() -> void:
	for job_id in JOBS:
		xp[job_id] = 0
		employed[job_id] = true
		shifts_worked[job_id] = 0

func level(job_id: String) -> int:
	return int(xp.get(job_id, 0)) / XP_PER_LEVEL + 1

func rank(job_id: String) -> String:
	var lvl: int = level(job_id)
	var rank_name := "Novice"
	for threshold in PROMOTION_LEVELS:
		if lvl >= threshold:
			rank_name = PROMOTION_LEVELS[threshold]
	return rank_name

func pay_per_shift(job_id: String) -> int:
	var base: int = int(JOBS[job_id]["base_pay"])
	return int(round(base * (1.0 + 0.1 * (level(job_id) - 1))))

func efficiency(job_id: String) -> float:
	return 1.0 + 0.05 * (level(job_id) - 1)

func current_task(job_id: String) -> String:
	var tasks: Array = JOBS[job_id]["tasks"]
	var idx: int = mini(level(job_id) - 1, tasks.size() - 1)
	return String(tasks[idx])

## Perform one shift (~30 in-game minutes). Returns pay and XP gained.
## Returns {"ok": false} if not employed in that job.
func work_shift(job_id: String) -> Dictionary:
	if not bool(employed.get(job_id, true)):
		return {"ok": false, "reason": "not_employed"}
	if not JOBS.has(job_id):
		return {"ok": false, "reason": "unknown_job"}
	xp[job_id] = int(xp.get(job_id, 0)) + XP_PER_SHIFT
	shifts_worked[job_id] = int(shifts_worked.get(job_id, 0)) + 1
	return {"ok": true, "pay": pay_per_shift(job_id), "xp": XP_PER_SHIFT,
		"level": level(job_id), "rank": rank(job_id),
		"task": current_task(job_id)}

func lose_job(job_id: String) -> void:
	employed[job_id] = false

func rehire(job_id: String) -> void:
	employed[job_id] = true

## Global reputation: sum of all job levels (locked: global, not per-job).
func global_reputation() -> int:
	var total := 0
	for job_id in xp:
		total += level(job_id)
	return total

func to_dict() -> Dictionary:
	return {"xp": xp, "employed": employed, "shifts_worked": shifts_worked}

func from_dict(d: Dictionary) -> void:
	for job_id in JOBS:
		xp[job_id] = int(d.get("xp", {}).get(job_id, 0))
		employed[job_id] = bool(d.get("employed", {}).get(job_id, true))
		shifts_worked[job_id] = int(d.get("shifts_worked", {}).get(job_id, 0))
