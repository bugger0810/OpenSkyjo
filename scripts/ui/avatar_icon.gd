class_name AvatarIcon
extends Control
## Kleines rundes Avatar-Symbol (Mensch oder Roboter) fuer HUD und Namensschilder.
## Rein gezeichnet, keine Textur noetig.

@export var is_bot: bool = false:
	set(value):
		is_bot = value
		queue_redraw()

@export var accent: Color = Color(0.659, 0.851, 0.745):
	set(value):
		accent = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	var s := minf(size.x, size.y)
	if s < 4.0:
		return
	var c := size * 0.5
	var r := s * 0.5 - 1.0
	draw_circle(c, r, Color(accent.r, accent.g, accent.b, 0.2))
	draw_arc(c, r - 1.0, 0.0, TAU, 40, Color(accent.r, accent.g, accent.b, 0.95), maxf(1.5, s * 0.07), true)
	_draw_glyph(c, s, Color(0.965, 0.945, 0.91))


func _draw_glyph(c: Vector2, s: float, ink: Color) -> void:
	if is_bot:
		var head := Rect2(c.x - s * 0.21, c.y - s * 0.13, s * 0.42, s * 0.31)
		_fill_rr(head, s * 0.09, ink)
		var eye := Color(0.09, 0.17, 0.19)
		draw_circle(Vector2(c.x - s * 0.085, c.y + s * 0.02), s * 0.045, eye)
		draw_circle(Vector2(c.x + s * 0.085, c.y + s * 0.02), s * 0.045, eye)
		draw_line(Vector2(c.x, c.y - s * 0.13), Vector2(c.x, c.y - s * 0.25), ink, maxf(1.5, s * 0.035), true)
		draw_circle(Vector2(c.x, c.y - s * 0.27), s * 0.035, ink)
		draw_circle(Vector2(c.x - s * 0.24, c.y + s * 0.03), s * 0.04, ink)
		draw_circle(Vector2(c.x + s * 0.24, c.y + s * 0.03), s * 0.04, ink)
	else:
		draw_circle(Vector2(c.x, c.y - s * 0.11), s * 0.11, ink)
		_fill_rr(Rect2(c.x - s * 0.19, c.y + s * 0.03, s * 0.38, s * 0.20), s * 0.10, ink)


func _fill_rr(rect: Rect2, radius: float, color: Color) -> void:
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
		for i in range(5):
			var angle := start + (PI * 0.5) * (float(i) / 4.0)
			pts.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(pts, color)
