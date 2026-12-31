extends Control
## Startmenue. Die Anordnung folgt dem tatsaechlichen Seitenverhaeltnis:
## hochkant untereinander, quer nebeneinander. Keine Plattformabfragen.

@onready var content: BoxContainer = %Content
@onready var title_label: Label = %Title
@onready var page_margin: MarginContainer = %PageMargin


func _ready() -> void:
	resized.connect(_apply_layout)
	_apply_layout()


func _apply_layout() -> void:
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	var portrait := Responsive.is_portrait(viewport_size)
	content.vertical = portrait
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", Responsive.block_separation(viewport_size))
	title_label.add_theme_font_size_override("font_size", Responsive.title_font_size(viewport_size))
	var margin := Responsive.page_margin(viewport_size)
	page_margin.add_theme_constant_override("margin_left", margin)
	page_margin.add_theme_constant_override("margin_right", margin)
	page_margin.add_theme_constant_override("margin_top", margin)
	page_margin.add_theme_constant_override("margin_bottom", margin)
