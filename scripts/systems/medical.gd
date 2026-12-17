class_name MedicalSystem
extends RefCounted
## Injuries and sickness by severity (scale 1-3 — assumption; doc §6
## leaves the scale undecided). Severity 1: potions/food can heal.
## Severity 2: clinic visit or specific cure. Severity 3: clinic
## procedure. SCP-686 can never be treated medically (locked).

const CLINIC_VISIT_PRICE := 25
const CLINIC_PROCEDURE_PRICE := 80

# conditions: name -> {"severity": int, "kind": "injury"/"sickness"/"curse"}
var conditions: Dictionary = {}

func add_condition(cond_name: String, severity: int, kind: String) -> void:
	conditions[cond_name] = {"severity": clampi(severity, 1, 3), "kind": kind}

func remove_condition(cond_name: String) -> void:
	conditions.erase(cond_name)

func needs_professional(cond_name: String) -> bool:
	if not conditions.has(cond_name):
		return false
	return int(conditions[cond_name]["severity"]) >= 2

func treatment_price(cond_name: String) -> int:
	if not conditions.has(cond_name):
		return 0
	var sev: int = int(conditions[cond_name]["severity"])
	if sev >= 3:
		return CLINIC_PROCEDURE_PRICE
	if sev == 2:
		return CLINIC_VISIT_PRICE
	return 0

## Pay for treatment at the clinic. Returns false if unaffordable or
## if the condition is untreatable (SCP-686 is never treatable).
func treat(cond_name: String, economy: Economy) -> Dictionary:
	if cond_name == "scp686_condition":
		return {"ok": false, "reason": "untreatable"}
	if not conditions.has(cond_name):
		return {"ok": false, "reason": "unknown_condition"}
	var price: int = treatment_price(cond_name)
	if price > 0 and not economy.spend(price):
		return {"ok": false, "reason": "cannot_afford"}
	conditions.erase(cond_name)
	return {"ok": true, "price": price}

func worst_severity() -> int:
	var worst := 0
	for cond_name in conditions:
		worst = maxi(worst, int(conditions[cond_name]["severity"]))
	return worst

func to_dict() -> Dictionary:
	return {"conditions": conditions}

func from_dict(d: Dictionary) -> void:
	conditions = d.get("conditions", {})
