class_name SaveSystem
extends RefCounted
## JSON saves, 3 slots (assumption — doc §20 leaves slots undecided).
## Files: user://saves/slot_1.json … slot_3.json. Versioned so old saves
## can be migrated later (see docs/dev/SUGGESTED_ADDITIONS.md §15).

const SAVE_VERSION := 1
const SLOT_COUNT := 3

static func slot_path(slot: int) -> String:
	return "user://saves/slot_%d.json" % clampi(slot, 1, SLOT_COUNT)

static func save_game(slot: int, data: Dictionary) -> Dictionary:
	var dir := DirAccess.open("user://")
	if dir == null:
		return {"ok": false, "reason": "no_user_dir"}
	if not DirAccess.dir_exists_absolute("user://saves"):
		var err: Error = DirAccess.make_dir_absolute("user://saves")
		if err != OK:
			return {"ok": false, "reason": "mkdir_failed"}
	var payload := {"version": SAVE_VERSION, "data": data}
	var text: String = JSON.stringify(payload)
	var file := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if file == null:
		return {"ok": false, "reason": "open_failed"}
	file.store_string(text)
	file.close()
	return {"ok": true, "path": slot_path(slot)}

static func load_game(slot: int) -> Dictionary:
	var path: String = slot_path(slot)
	if not FileAccess.file_exists(path):
		return {"ok": false, "reason": "no_save"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "reason": "open_failed"}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed == null or not (parsed is Dictionary):
		return {"ok": false, "reason": "corrupt"}
	if int(parsed.get("version", 0)) != SAVE_VERSION:
		return {"ok": false, "reason": "version_mismatch",
			"version": int(parsed.get("version", 0))}
	return {"ok": true, "data": parsed.get("data", {})}

static func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))
