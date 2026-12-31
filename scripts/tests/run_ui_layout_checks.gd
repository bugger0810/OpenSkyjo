extends SceneTree
## Prueft das Hauptmenue bei mehreren Fenstergroessen und beim dynamischen
## Umschalten (headless, ohne Bildausgabe).
## Start: godot --headless --path . --script res://scripts/tests/run_ui_layout_checks.gd

const CASES := [
	["16:9", Vector2i(1280, 720)],
	["21:9", Vector2i(1680, 720)],
	["4:3", Vector2i(960, 720)],
	["9:16", Vector2i(720, 1280)],
	["9:20", Vector2i(720, 1600)],
	["Quadrat", Vector2i(900, 900)],
]

var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if condition:
		print("OK   ", message)
	else:
		_failed += 1
		print("FAIL ", message)


func _wait_frames(count: int) -> void:
	for i in count:
		await process_frame


func _verify(label: String, window_size: Vector2i, main: Control) -> void:
	var canvas := root.get_visible_rect().size
	var expected_canvas := Responsive.canvas_size(Vector2(window_size))
	_check(canvas.is_equal_approx(expected_canvas), "%s: Canvas %s == erwartet %s" % [label, str(canvas), str(expected_canvas)])
	_check(main.size.is_equal_approx(canvas), "%s: Hauptknoten fuellt die Canvas (%s)" % [label, str(main.size)])

	var background: ColorRect = main.get_node("Background") as ColorRect
	_check(background.size.is_equal_approx(canvas), "%s: Hintergrund deckt die Canvas komplett (keine Balken)" % label)

	var content := main.get_node("%Content") as BoxContainer
	var title := main.get_node("%Title") as Label
	var actions := main.get_node("%Actions") as VBoxContainer
	var header := main.find_child("Header", true, false) as VBoxContainer
	var button := main.find_child("StartButton", true, false) as Button
	var page_margin := main.get_node("%PageMargin") as MarginContainer
	var portrait := Responsive.is_portrait(canvas)

	_check(content.vertical == portrait, "%s: Anordnung %s nach Seitenverhaeltnis" % [label, "hochkant" if portrait else "quer"])
	_check(title.get_theme_font_size("font_size") == Responsive.title_font_size(canvas), "%s: Titelschriftgroesse %d" % [label, title.get_theme_font_size("font_size")])
	_check(page_margin.get_theme_constant("margin_left") >= 20, "%s: Seitenabstand links (%d)" % [label, page_margin.get_theme_constant("margin_left")])

	# Touch-Flaeche
	_check(button.size.x >= 64.0 and button.size.y >= 64.0, "%s: Startknopf %s ist gross genug fuer Touch" % [label, str(button.size)])

	# Alles innerhalb der Canvas, nichts abgeschnitten.
	var header_rect := header.get_global_rect()
	var actions_rect := actions.get_global_rect()
	var canvas_rect := Rect2(Vector2.ZERO, canvas)
	for entry in [["Header", header_rect], ["Actions", actions_rect]]:
		var rect: Rect2 = entry[1]
		_check(canvas_rect.encloses(rect.grow(-0.5)), "%s: %s liegt vollstaendig in der Canvas (%s)" % [label, entry[0], str(rect)])

	# Keine Ueberlappung und Reihenfolge je nach Modus.
	_check(not header_rect.grow(-1.0).intersects(actions_rect.grow(-1.0)), "%s: Header und Actions ueberlappen nicht" % label)
	if portrait:
		_check(header_rect.end.y <= actions_rect.position.y + 0.5, "%s: hochkant untereinander" % label)
	else:
		_check(header_rect.end.x <= actions_rect.position.x + 0.5, "%s: quer nebeneinander" % label)


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main := packed.instantiate() as Control
	root.add_child(main)

	for case in CASES:
		var label: String = case[0]
		var window_size: Vector2i = case[1]
		root.size = window_size
		await _wait_frames(4)
		_verify(label, window_size, main)

	# Dynamischer Fensterwechsel quer -> hoch -> quer -> 21:9.
	for dynamic in [["dynamisch 9:16", Vector2i(720, 1280)], ["dynamisch 4:3", Vector2i(960, 720)], ["dynamisch 21:9", Vector2i(1680, 720)]]:
		root.size = dynamic[1]
		await _wait_frames(4)
		_verify(dynamic[0], dynamic[1], main)

	print("UI-Layout-Checks: fehlgeschlagen = ", _failed)
	quit(1 if _failed > 0 else 0)
