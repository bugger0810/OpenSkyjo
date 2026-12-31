extends SceneTree
## Leichter Testlaeufer ohne externes Addon.
## Start: godot --headless --path . --script res://scripts/tests/run_tests.gd
## Jede Datei res://scripts/tests/test_*.gd muss von "GDScript" erben und
## eine Methode test_* enthalten. Die Methode besteht, wenn sie nicht fehlschlaegt.

const TESTS_DIR := "res://scripts/tests"


func _initialize() -> void:
	var total := 0
	var failed := 0
	var dir := DirAccess.open(TESTS_DIR)
	if dir == null:
		print("FEHLER: Testordner fehlt: ", TESTS_DIR)
		quit(1)
		return
	for file_name in dir.get_files():
		if file_name == "test_case.gd":
			continue
		if not (file_name.begins_with("test_") and file_name.ends_with(".gd")):
			continue
		var script: GDScript = load(TESTS_DIR + "/" + file_name)
		var suite: Object = script.new()
		for method in suite.get_method_list():
			if not str(method.name).begins_with("test_"):
				continue
			total += 1
			suite.before_each()
			suite.call(method.name)
			if suite.failures.is_empty():
				print("OK   ", file_name, "::", method.name)
			else:
				failed += 1
				print("FAIL ", file_name, "::", method.name)
				for failure in suite.failures:
					print("     ", failure)
		suite = null
	print("Tests: ", total, " | Fehlgeschlagen: ", failed)
	quit(1 if failed > 0 else 0)
