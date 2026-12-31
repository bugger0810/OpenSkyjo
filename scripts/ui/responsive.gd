class_name Responsive
extends RefCounted
## Reine Rechenfunktionen fuer das responsive Layout.
## Keine UI-Knoten, keine Plattformabfragen: alles haengt nur von der
## tatsaechlichen Groesse und dem Seitenverhaeltnis ab (gut testbar).

## Quadratische Basisaufloesung (siehe project.godot).
const BASE_SIZE := Vector2(720.0, 720.0)
## Kleinste Touch-Flaeche in Canvas-Pixeln.
const TOUCH_TARGET_MIN := 64.0


## Sichtbare Canvas-Groesse bei "canvas_items" + "expand" + "fractional":
## scale = min(fenster / basis), canvas = fenster / scale.
static func canvas_size(window_size: Vector2, base_size: Vector2 = BASE_SIZE) -> Vector2:
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return base_size
	var scale_factor: float = minf(window_size.x / base_size.x, window_size.y / base_size.y)
	return window_size / scale_factor


## Hochkant, sobald die tatsaechliche Flaeche hoeher als breit ist.
## Quadratisch zaehlt als quer (breite Anordnung mit Platz auf beiden Seiten).
static func is_portrait(viewport_size: Vector2) -> bool:
	return viewport_size.y > viewport_size.x


static func layout_mode(viewport_size: Vector2) -> String:
	return "portrait" if is_portrait(viewport_size) else "landscape"


## Titelgroesse: in schmalen Hochkant-Formaten etwas kleiner.
static func title_font_size(viewport_size: Vector2) -> int:
	if is_portrait(viewport_size):
		return 52 if viewport_size.x < 420.0 else 60
	return 72


## Ueberschrift fuer Unterseiten (Setup, Ergebnis).
static func heading_font_size(viewport_size: Vector2) -> int:
	if is_portrait(viewport_size):
		return 38 if viewport_size.x < 420.0 else 46
	return 46


## Seitenabstand des Inhalts (Canvas-Pixel). Hochkant schmaler, damit die
## volle Breite nutzbar bleibt.
static func page_margin(viewport_size: Vector2) -> int:
	if is_portrait(viewport_size):
		return 20 if viewport_size.x < 420.0 else 28
	return 32


## Seitenabstand fuer den Spieltisch (mehr Platz fuer Karten).
static func game_page_margin(viewport_size: Vector2) -> int:
	if is_portrait(viewport_size):
		return 10 if viewport_size.x < 420.0 else 14
	return 16


## Abstand zwischen den Hauptbloecken.
static func block_separation(viewport_size: Vector2) -> int:
	return 32 if is_portrait(viewport_size) else 56


## Randbereiche (Notches, Rundecken, Statusleiste) in Fenster-Pixeln.
## window_rect: Rect2(Position, Groesse) des Fensters auf dem Bildschirm.
## safe_rect: sicherer Bereich des Displays (DisplayServer.get_display_safe_area).
## Rueckgabe: Vector4(links, oben, rechts, unten), nie negativ, nie mehr als
## die Haelfte einer Fensterseite (Schutz vor fehlerhaften Geraetewerten).
static func compute_insets(window_rect: Rect2, safe_rect: Rect2) -> Vector4:
	var left := maxf(0.0, safe_rect.position.x - window_rect.position.x)
	var top := maxf(0.0, safe_rect.position.y - window_rect.position.y)
	var right := maxf(0.0, window_rect.end.x - safe_rect.end.x)
	var bottom := maxf(0.0, window_rect.end.y - safe_rect.end.y)
	var max_x := window_rect.size.x * 0.5
	var max_y := window_rect.size.y * 0.5
	return Vector4(minf(left, max_x), minf(top, max_y), minf(right, max_x), minf(bottom, max_y))


## Rechnet Fenster-Pixel in Canvas-Pixel um (Stretch-Faktor heraus).
static func pixel_to_canvas(pixel_insets: Vector4, window_size: Vector2, canvas_size_px: Vector2) -> Vector4:
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Vector4.ZERO
	var sx := canvas_size_px.x / window_size.x
	var sy := canvas_size_px.y / window_size.y
	return Vector4(pixel_insets.x * sx, pixel_insets.y * sy, pixel_insets.z * sx, pixel_insets.w * sy)


## Kombiniert beide Schritte: sichere Raender in Canvas-Pixeln.
static func safe_insets_canvas(window_rect: Rect2, safe_rect: Rect2, canvas_size_px: Vector2) -> Vector4:
	if window_rect.size.x <= 0.0 or window_rect.size.y <= 0.0 or safe_rect.size.x <= 0.0 or safe_rect.size.y <= 0.0:
		return Vector4.ZERO
	return pixel_to_canvas(compute_insets(window_rect, safe_rect), window_rect.size, canvas_size_px)
