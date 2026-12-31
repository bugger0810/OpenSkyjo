extends "res://scripts/tests/test_case.gd"
## Reine Layout- und Safe-Area-Mathematik (ohne UI-Knoten).


func test_canvas_size_matches_expand_math_for_all_target_aspects() -> void:
	# 16:9
	assert_eq(Responsive.canvas_size(Vector2(1280, 720)), Vector2(1280, 720), "16:9 bei 1280x720")
	# 21:9
	assert_eq(Responsive.canvas_size(Vector2(1680, 720)), Vector2(1680, 720), "21:9 bei 1680x720")
	assert_eq(Responsive.canvas_size(Vector2(2520, 1080)), Vector2(1680, 720), "21:9 bei 2520x1080")
	# 4:3
	assert_eq(Responsive.canvas_size(Vector2(960, 720)), Vector2(960, 720), "4:3 bei 960x720")
	var c43 := Responsive.canvas_size(Vector2(1024, 768))
	assert_true(c43.is_equal_approx(Vector2(960, 720)), "4:3 bei 1024x768: " + str(c43))
	# 9:16
	assert_eq(Responsive.canvas_size(Vector2(720, 1280)), Vector2(720, 1280), "9:16 bei 720x1280")
	assert_eq(Responsive.canvas_size(Vector2(1080, 1920)), Vector2(720, 1280), "9:16 bei 1080x1920")
	# 9:20
	assert_eq(Responsive.canvas_size(Vector2(720, 1600)), Vector2(720, 1600), "9:20 bei 720x1600")
	assert_eq(Responsive.canvas_size(Vector2(1080, 2400)), Vector2(720, 1600), "9:20 bei 1080x2400")
	# Quadrat
	assert_eq(Responsive.canvas_size(Vector2(900, 900)), Vector2(720, 720), "Quadrat bei 900x900")


func test_canvas_never_has_black_bars_and_keeps_aspect() -> void:
	var windows: Array[Vector2] = [
		Vector2(1280, 720), Vector2(1680, 720), Vector2(960, 720),
		Vector2(720, 1280), Vector2(720, 1600), Vector2(800, 450),
		Vector2(450, 1000), Vector2(1366, 768), Vector2(2560, 1440),
	]
	for window in windows:
		var canvas := Responsive.canvas_size(window)
		# Kein Balken: Canvas deckt mindestens eine Basisseite exakt ab,
		# die andere ist gleich oder groesser.
		assert_true(canvas.x >= 720.0 - 0.001 and canvas.y >= 720.0 - 0.001, "Canvas mindestens 720 in beiden Achsen (%s)" % window)
		assert_true(is_equal_approx(canvas.x, 720.0) or is_equal_approx(canvas.y, 720.0), "eine Achse bleibt exakt bei 720 (%s)" % window)
		# Keine Verzerrung: Seitenverhaeltnis bleibt gleich.
		assert_true(absf(canvas.x / canvas.y - window.x / window.y) < 0.001, "Seitenverhaeltnis bleibt (%s)" % window)


func test_invalid_window_size_falls_back_to_base() -> void:
	assert_eq(Responsive.canvas_size(Vector2.ZERO), Vector2(720, 720), "0x0")
	assert_eq(Responsive.canvas_size(Vector2(-10, 500)), Vector2(720, 720), "negativ")


func test_portrait_detection_uses_actual_aspect() -> void:
	assert_true(Responsive.is_portrait(Vector2(720, 1280)), "9:16 hochkant")
	assert_true(Responsive.is_portrait(Vector2(720, 1600)), "9:20 hochkant")
	assert_true(Responsive.is_portrait(Vector2(720, 721)), "leicht hochkant")
	assert_false(Responsive.is_portrait(Vector2(1280, 720)), "16:9 quer")
	assert_false(Responsive.is_portrait(Vector2(1680, 720)), "21:9 quer")
	assert_false(Responsive.is_portrait(Vector2(960, 720)), "4:3 quer")
	assert_false(Responsive.is_portrait(Vector2(720, 720)), "Quadrat zaehlt als quer")
	assert_eq(Responsive.layout_mode(Vector2(720, 1280)), "portrait", "Modus hochkant")
	assert_eq(Responsive.layout_mode(Vector2(1280, 720)), "landscape", "Modus quer")


func test_typography_and_spacing_stay_readable() -> void:
	for size in [Vector2(1280, 720), Vector2(1680, 720), Vector2(960, 720), Vector2(720, 1280), Vector2(720, 1600), Vector2(720, 720)]:
		var title := Responsive.title_font_size(size)
		assert_true(title >= 48, "Titel gross genug (%s)" % size)
		assert_true(Responsive.page_margin(size) >= 20, "Seitenabstand (%s)" % size)
		assert_true(Responsive.block_separation(size) >= 24, "Blockabstand (%s)" % size)
	assert_true(Responsive.TOUCH_TARGET_MIN >= 48.0, "Touch-Ziel mindestens 48 px")
	# Schmale Hochkant-Formate bekommen etwas kleinere Schrift, bleiben aber lesbar.
	assert_true(Responsive.title_font_size(Vector2(360, 720)) >= 48, "kleiner Titel bleibt lesbar")


func test_safe_area_insets_on_notched_portrait_phone() -> void:
	var window := Rect2(0, 0, 720, 1600)
	var safe := Rect2(0, 80, 720, 1420)  # oben 80, unten 100
	var insets := Responsive.compute_insets(window, safe)
	assert_eq(insets, Vector4(0, 80, 0, 100), "oben und unten")


func test_safe_area_insets_on_landscape_notch_and_rounded_corners() -> void:
	var window := Rect2(0, 0, 1600, 720)
	var safe := Rect2(60, 0, 1480, 700)  # links 60, rechts 60, unten 20
	var insets := Responsive.compute_insets(window, safe)
	assert_eq(insets, Vector4(60, 0, 60, 20), "links, rechts, unten")


func test_safe_area_is_zero_on_normal_desktop_window() -> void:
	var screen_safe := Rect2(0, 0, 1920, 1080)
	var window := Rect2(200, 120, 1280, 720)
	assert_eq(Responsive.compute_insets(window, screen_safe), Vector4.ZERO, "Fenster innerhalb des sicheren Bereichs")
	# Fenster ragt ueber den Bildschirmrand: nur der sichtbare Unterschied zaehlt nicht negativ.
	var window_edge := Rect2(1800, 0, 400, 400)
	var insets := Responsive.compute_insets(window_edge, screen_safe)
	assert_eq(insets.x, 0.0, "links nie negativ")
	assert_eq(insets.z, 200.0, "rechts (280 px) auf die halbe Fensterbreite begrenzt")


func test_safe_area_rejects_broken_device_values() -> void:
	var window := Rect2(0, 0, 720, 1280)
	var broken := Responsive.compute_insets(window, Rect2(0, 0, 0, 0))
	assert_eq(broken.x, 0.0, "links bleibt 0")
	assert_eq(broken.z, 360.0, "rechts auf die halbe Fensterbreite begrenzt")
	assert_eq(broken.w, 640.0, "unten auf die halbe Fensterhoehe begrenzt")


func test_safe_insets_are_scaled_to_canvas_pixels() -> void:
	# Fenster 800x450 -> Canvas 1280x720 (Faktor 1.6).
	var window := Rect2(0, 0, 800, 450)
	var safe := Rect2(0, 20, 800, 400)  # oben 20, unten 30 in Fenster-Pixeln
	var canvas_insets := Responsive.safe_insets_canvas(window, safe, Vector2(1280, 720))
	assert_true(is_equal_approx(canvas_insets.y, 32.0), "oben 20 * 1.6 = 32")
	assert_true(is_equal_approx(canvas_insets.w, 48.0), "unten 30 * 1.6 = 48")
	assert_eq(canvas_insets.x, 0.0, "links 0")
	assert_eq(canvas_insets.z, 0.0, "rechts 0")


func test_safe_insets_are_zero_for_invalid_input() -> void:
	assert_eq(Responsive.safe_insets_canvas(Rect2(0, 0, 720, 1280), Rect2(0, 0, 0, 0), Vector2(720, 1280)), Vector4.ZERO, "leerer sicherer Bereich")
	assert_eq(Responsive.safe_insets_canvas(Rect2(0, 0, 0, 0), Rect2(0, 0, 720, 1280), Vector2(720, 1280)), Vector4.ZERO, "leeres Fenster")
	assert_eq(Responsive.pixel_to_canvas(Vector4(10, 10, 10, 10), Vector2.ZERO, Vector2(720, 720)), Vector4.ZERO, "Fenstergroesse 0")
