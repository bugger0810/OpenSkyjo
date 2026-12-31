class_name CardView
extends Control
## Karten-Baustein. Zeigt die Kartenbilder aus assets/cards/ (Rueckseite und
## Front je Wert) und zeichnet den Wahl-/Auswahl-Rahmen als Overlay.
## Wird in Szenen als card.tscn instanziert.

## Wird beim Druecken (Maus/Touch) auf einer waehlbaren Karte ausgeloest.
## click vs. Ziehen entscheidet der Spieltisch anhand der Bewegung.
signal card_pressed(card_view: CardView)

const ASPECT := 1.38
const RADIUS := 0.11
const PLAYABLE_COLOR := Color(0.659, 0.851, 0.745, 1.0)
const SELECTED_COLOR := Color(1.0, 0.82, 0.639, 1.0)
const MARKER_SHADOW := Color(0.055, 0.106, 0.145, 0.55)
const MARKER_INSET := 0.045
const DIM_MODULATE := Color(1.0, 1.0, 1.0, 0.55)
const EMPTY_FILL := Color(0.02, 0.06, 0.075, 0.34)
const EMPTY_LINE := Color(0.659, 0.851, 0.745, 0.16)

const TEX_BACK := "res://assets/cards/card_back.png"
const TEX_FACE_PATTERN := "res://assets/cards/card_%d.png"

## Wert, der im Editor als Vorschau erscheint.
@export var preview_value: int = 7:
	set(value):
		preview_value = value
		current_value = value
		queue_redraw()

var current_value: int = 7
var is_face_up: bool = true
var is_playable: bool = false
var is_selected: bool = false
## Leerer Platz (Reihe entfernt): belegt weiter seinen Platz im Raster.
var is_empty: bool = false

static var _textures: Dictionary = {}


func _ready() -> void:
	current_value = preview_value
	resized.connect(queue_redraw)
	queue_redraw()


func show_value(value: int, face_up: bool) -> void:
	current_value = value
	is_face_up = face_up
	is_empty = false
	queue_redraw()


func show_empty() -> void:
	is_empty = true
	is_playable = false
	is_selected = false
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	queue_redraw()


func set_playable(on: bool) -> void:
	is_playable = on
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW
	queue_redraw()


func set_selected(on: bool) -> void:
	is_selected = on
	queue_redraw()


func set_dimmed(on: bool) -> void:
	modulate = DIM_MODULATE if on else Color.WHITE


func _gui_input(event: InputEvent) -> void:
	var pressed_here := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		pressed_here = mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed
	elif event is InputEventScreenTouch:
		pressed_here = (event as InputEventScreenTouch).pressed
	if pressed_here and is_playable and not is_empty:
		card_pressed.emit(self)
		accept_event()


# --- Zeichnen ----------------------------------------------------------------

func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	if is_empty:
		_draw_empty_slot()
		return
	_draw_shadow()
	var texture := _card_texture(current_value, is_face_up)
	if texture != null:
		draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false)
	if is_selected or is_playable:
		_draw_marker()


## Dezenter leerer Platz, damit das Raster nicht zusammenrutscht.
func _draw_empty_slot() -> void:
	var w := size.x
	var radius := w * RADIUS
	var inset := w * 0.045
	var rect := Rect2(Vector2.ZERO, size).grow(-inset)
	draw_colored_polygon(_rr_points(rect, radius - inset, 6), EMPTY_FILL)
	var border := _rr_points(rect, radius - inset, 6)
	border.append(border[0])
	draw_polyline(border, EMPTY_LINE, maxf(1.5, w * 0.02), true)


## Weicher Schatten unter der Karte (zwei gestapelte, dunkle Rundrechtecke).
func _draw_shadow() -> void:
	var w := size.x
	var radius := w * RADIUS
	var soft := Rect2(Vector2(0.0, w * 0.045), size).grow(w * 0.035)
	draw_colored_polygon(_rr_points(soft, radius + w * 0.03), Color(0.0, 0.01, 0.02, 0.16))
	var tight := Rect2(Vector2(0.0, w * 0.025), size).grow(w * 0.012)
	draw_colored_polygon(_rr_points(tight, radius), Color(0.0, 0.01, 0.02, 0.26))


func _card_texture(value: int, face_up: bool) -> Texture2D:
	var key := TEX_BACK if not face_up else (TEX_FACE_PATTERN % value)
	if _textures.has(key):
		return _textures[key]
	var texture: Texture2D = null
	if ResourceLoader.exists(key):
		texture = load(key) as Texture2D
	if texture == null and face_up:
		# Rueckfall auf die Rueckseite, falls ein Wert-Bild fehlt.
		texture = _card_texture(value, false)
	_textures[key] = texture
	return texture


func _draw_marker() -> void:
	var w := size.x
	var radius := w * RADIUS
	var color := SELECTED_COLOR if is_selected else PLAYABLE_COLOR
	var width := maxf(2.0, w * (0.085 if is_selected else 0.06))
	var inset := w * MARKER_INSET
	var frame_rect := Rect2(Vector2.ZERO, size).grow(-inset)
	var frame_radius := maxf(2.0, radius - inset)
	# Weicher Glueh-Rand, dunkler Schattenrand fuer Kontrast, dann der Rahmen.
	_stroke_rr(frame_rect, frame_radius, Color(color.r, color.g, color.b, 0.22), width + maxf(4.0, w * 0.14))
	_stroke_rr(frame_rect, frame_radius, MARKER_SHADOW, width + maxf(2.0, w * 0.05))
	_stroke_rr(frame_rect, frame_radius, color, width)


func _rr_points(rect: Rect2, radius: float, steps: int = 5) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	var pts := PackedVector2Array()
	var corners := [
		[rect.position + Vector2(rect.size.x - r, r), -PI * 0.5],
		[rect.position + Vector2(rect.size.x - r, rect.size.y - r), 0.0],
		[rect.position + Vector2(r, rect.size.y - r), PI * 0.5],
		[rect.position + Vector2(r, r), PI],
	]
	for corner in corners:
		var center: Vector2 = corner[0]
		var start: float = corner[1]
		for i in range(steps + 1):
			var angle := start + (PI * 0.5) * (float(i) / steps)
			pts.append(center + Vector2(cos(angle), sin(angle)) * r)
	return pts


func _stroke_rr(rect: Rect2, radius: float, color: Color, width: float) -> void:
	var pts := _rr_points(rect, radius)
	pts.append(pts[0])
	draw_polyline(pts, color, width, true)
