extends Control
## Setup-Seite: Name, Spieleranzahl, Bot-Stufe. Startet die Partie ueber GameSession.

@onready var content: BoxContainer = %Content
@onready var title_label: Label = %Title
@onready var page_margin: MarginContainer = %PageMargin
@onready var name_edit: LineEdit = %NameEdit
@onready var count_option: OptionButton = %CountOption
@onready var level_option: OptionButton = %LevelOption
@onready var back_button: Button = %BackButton
@onready var start_button: Button = %StartButton


func _ready() -> void:
	resized.connect(_apply_layout)
	_apply_layout()
	back_button.pressed.connect(_on_back_pressed)
	start_button.pressed.connect(_on_start_pressed)
	start_button.grab_focus()


func _apply_layout() -> void:
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	var portrait := Responsive.is_portrait(viewport_size)
	content.vertical = portrait
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 16 if portrait else 28)
	title_label.add_theme_font_size_override("font_size", Responsive.heading_font_size(viewport_size))
	var margin := Responsive.page_margin(viewport_size)
	page_margin.add_theme_constant_override("margin_left", margin)
	page_margin.add_theme_constant_override("margin_right", margin)
	page_margin.add_theme_constant_override("margin_top", margin)
	page_margin.add_theme_constant_override("margin_bottom", margin)


## Baut die Spielerliste: Sitz 0 ist der Mensch, danach Bots.
func build_player_infos() -> Array:
	var player_name := name_edit.text.strip_edges()
	if player_name == "":
		player_name = "Spieler"
	var total_players := count_option.selected + 2
	var infos: Array = [{"name": player_name, "is_bot": false}]
	for i in range(1, total_players):
		infos.append({"name": "Bot %d" % i, "is_bot": true})
	return infos


func _on_start_pressed() -> void:
	var level := "easy"
	if level_option.item_count > 0 and level_option.selected >= 0:
		level = level_option.get_item_text(level_option.selected).to_lower()
	GameSession.start_new_game(build_player_infos(), level)
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
