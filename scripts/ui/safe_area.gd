class_name SafeArea
extends MarginContainer
## Haelt seinen Inhalt aus den sicheren Randbereichen des Geraets heraus
## (Notch, Rundecken, Statusleiste, Gestenleiste). Gilt fuer alle Plattformen:
## Auf Desktop und Web ist der sichere Bereich meist das ganze Fenster und
## damit 0. Die eigentliche Rechnung liegt in Responsive (testbar).

## Zusaetzlicher Abstand in Canvas-Pixeln zu den Geraeteraendern.
@export var extra_margin: int = 0


func _ready() -> void:
	if get_viewport() != null:
		get_viewport().size_changed.connect(apply_safe_area)
	apply_safe_area()


func apply_safe_area() -> void:
	var insets := current_canvas_insets()
	var left := ceili(insets.x) + extra_margin
	var top := ceili(insets.y) + extra_margin
	var right := ceili(insets.z) + extra_margin
	var bottom := ceili(insets.w) + extra_margin
	add_theme_constant_override("margin_left", left)
	add_theme_constant_override("margin_top", top)
	add_theme_constant_override("margin_right", right)
	add_theme_constant_override("margin_bottom", bottom)


func current_canvas_insets() -> Vector4:
	var viewport := get_viewport()
	if viewport == null:
		return Vector4.ZERO
	var window_size_i := DisplayServer.window_get_size()
	if window_size_i.x <= 0 or window_size_i.y <= 0:
		return Vector4.ZERO
	var window_rect := Rect2(Vector2(DisplayServer.window_get_position()), Vector2(window_size_i))
	var safe_rect := Rect2(DisplayServer.get_display_safe_area())
	var canvas_size_px := viewport.get_visible_rect().size
	return Responsive.safe_insets_canvas(window_rect, safe_rect, canvas_size_px)
