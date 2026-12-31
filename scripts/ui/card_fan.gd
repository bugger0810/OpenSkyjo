extends Control
## Deko-Kartenfaecher fuer das Hauptmenue: zeichnet fuenf eigene Karten
## aufgefaechert mit weichem Schatten. Rein gezeichnet, keine Szene noetig.

const CARD_ASPECT := 1.38
const CARD_TEX := [
	"res://assets/cards/card_-2.png",
	"res://assets/cards/card_0.png",
	"res://assets/cards/card_7.png",
	"res://assets/cards/card_10.png",
	"res://assets/cards/card_12.png",
]
const ANGLES_DEG := [-26.0, -13.0, 0.0, 13.0, 26.0]
const DRAW_ORDER := [0, 4, 1, 3, 2]
const SHADOW := Color(0.0, 0.02, 0.03, 0.38)

var _textures: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for path in CARD_TEX:
		var tex: Texture2D = null
		if ResourceLoader.exists(path):
			tex = load(path) as Texture2D
		_textures.append(tex)
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0 or _textures.is_empty():
		return
	var h := size.y * 0.7
	var w := h / CARD_ASPECT
	var cx := size.x * 0.5
	var base_y := size.y * 0.44
	for idx in DRAW_ORDER:
		var tex: Texture2D = _textures[idx]
		if tex == null:
			continue
		var k := float(idx) - 2.0
		var angle := deg_to_rad(float(ANGLES_DEG[idx]))
		var pos := Vector2(cx + k * w * 0.64, base_y + absf(k) * h * 0.055)
		# Schatten (leicht versetzt und vergroessert, dunkel eingefaerbt)
		draw_set_transform(pos + Vector2(0, 5), angle, Vector2.ONE)
		draw_texture_rect(tex, Rect2(-w * 0.5 - 3.0, -h * 0.5 - 2.0, w + 6.0, h + 6.0), false, SHADOW)
		draw_set_transform(pos, angle, Vector2.ONE)
		draw_texture_rect(tex, Rect2(-w * 0.5, -h * 0.5, w, h), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
