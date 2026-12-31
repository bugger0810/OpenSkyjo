extends Control
## Spieltisch: eigene Auslage unten, Gegner im Kreis (oben/links/rechts gedreht),
## Stapel in der Tischmitte, HUD-Leiste unten (Punkte, Runde, Zug, Menue),
## Drag and Drop, animierter Gegnerfokus (nur ansehen) und Bot-Zuege.
## Alle Knoten kommen aus der Szene; dieses Script setzt Lage/Groesse nach
## Seitenverhaeltnis und fuellt alles aus der RulesEngine.

const PLAYER_SEAT := 0
const BOT_DELAY := 0.45
const CARD_GAP := 8.0
const CARD_ASPECT := 1.38
const MAX_OPPONENTS := 3
const CARD_SCENE_PATH := "res://scenes/card.tscn"
const FIELD_PAD := 10.0
const BADGE_W := 64.0
const BADGE_H := 58.0
const BADGE_GAP := 8.0
const STATUS_BAR_HEIGHT := 64.0
const STATUS_BAR_HEIGHT_PORTRAIT := 64.0
const DRAG_THRESHOLD := 10.0
const FOCUS_STATE_NONE := 0
const FOCUS_STATE_OPENING := 1
const FOCUS_STATE_OPEN := 2
const FOCUS_STATE_CLOSING := 3
const FOCUS_OPEN_TIME := 0.34
const FOCUS_CLOSE_TIME := 0.28
const FOCUS_DIM_ALPHA := 0.5
const SEAT_ROTATIONS := {"top": PI, "left": PI * 0.5, "right": -PI * 0.5}
const SEAT_COLORS := [
	Color(0.659, 0.851, 0.745),
	Color(0.91, 0.79, 0.54),
	Color(0.87, 0.55, 0.48),
	Color(0.53, 0.72, 0.9),
]
const SCORE_ACTIVE := Color(1.0, 0.82, 0.639)
const SCORE_IDLE := Color(0.965, 0.945, 0.91)
const MUTED := Color(0.74, 0.82, 0.8)

@onready var page_margin: MarginContainer = %PageMargin
@onready var game_root: Control = %GameRoot
@onready var board: Control = %Board
@onready var player_field: Panel = %PlayerField
@onready var player_badge: Control = %PlayerBadge
@onready var player_area: Control = %PlayerArea
@onready var player_grid: GridContainer = %PlayerGrid
@onready var piles: Control = %Piles
@onready var stock_card: CardView = %StockCard
@onready var discard_card: CardView = %DiscardCard
@onready var drawn_box: Control = %DrawnBox
@onready var drawn_card: CardView = %DrawnCard
@onready var throw_button: Button = %ThrowButton
@onready var focus_layer: Control = %FocusLayer
@onready var focus_dim: ColorRect = %FocusDim
@onready var focus_view: Control = %FocusView
@onready var focus_header: Control = %FocusHeader
@onready var focus_name: Label = %FocusName
@onready var focus_close: Button = %FocusClose
@onready var focus_grid: GridContainer = %FocusGrid
@onready var status_bar: PanelContainer = %StatusBar
@onready var status_row: Control = %StatusBarRow
@onready var center_info: Control = %CenterInfo
@onready var score_left: HBoxContainer = %ScoreLeft
@onready var score_right: HBoxContainer = %ScoreRight
@onready var round_label: Label = %RoundLabel
@onready var turn_label: Label = %TurnLabel
@onready var menu_button: Button = %MenuButton
@onready var bot_timer: Timer = %BotTimer
@onready var round_result: Control = %RoundResult

var engine: RulesEngine
var state: GameState
## Wartezeit zwischen Bot-Schritten in Sekunden (Tests setzen das kleiner).
var bot_delay: float = BOT_DELAY
var bot := SimpleBot.new()
var _bot_rng := RandomNumberGenerator.new()
var _player_cards: Array = []    # [col][row] -> CardView
var _opponent_cards: Array = []  # [opponent_index] -> Array[CardView] (row-major)
var _opponent_panels: Array = [] # [opponent_index] -> GridContainer
var _opponent_frames: Array = [] # [opponent_index] -> Panel
var _opponent_badges: Array = [] # [opponent_index] -> Control
var _score_rows: Array = []      # [player_index] -> HBoxContainer
var _card_size := Vector2.ZERO
var _pile_card_size := Vector2(60, 83)
var _page_margin_value := 14.0
var _viewport := Vector2.ZERO
var _score_layout_count := -1
var _field_idle_style: StyleBoxFlat
var _field_active_style: StyleBoxFlat

# Drag and Drop
var _press_view: CardView = null
var _press_pos := Vector2.ZERO
var _dragging := false
var _hover_view: CardView = null
var _drag_ghost: CardView = null
var _tap_start := Vector2.ZERO
var _tap_candidate := false

# Gegnerfokus
var _focus_state := FOCUS_STATE_NONE
var _focus_opponent := -1
var _focus_tween: Tween = null
var _focus_cards: Array = []
var _focus_size := Vector2.ZERO
var _focus_grid_size := Vector2.ZERO
var _focus_target_center := Vector2.ZERO
var _focus_press := false


func _ready() -> void:
	engine = GameSession.engine
	if engine == null:
		# Direktstart ohne Setup (z. B. aus dem Editor): Standardpartie.
		GameSession.start_new_game([{"name": "Du", "is_bot": false}, {"name": "Bot 1", "is_bot": true}], "easy")
		engine = GameSession.engine
	state = engine.state
	_bot_rng.seed = 20261231
	_collect_nodes()
	_build_field_styles()
	_connect_signals()
	resized.connect(_apply_layout)
	_apply_layout()
	_refresh()
	_advance_flow()


func _connect_signals() -> void:
	stock_card.card_pressed.connect(_on_card_pressed)
	discard_card.card_pressed.connect(_on_card_pressed)
	drawn_card.card_pressed.connect(_on_card_pressed)
	throw_button.pressed.connect(_on_throw_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	bot_timer.timeout.connect(_on_bot_timer_timeout)
	round_result.next_pressed.connect(_on_next_round_pressed)
	round_result.menu_pressed.connect(_on_menu_pressed)


func _collect_nodes() -> void:
	_player_cards = []
	var columns := int(state.config.columns)
	var rows := int(state.config.rows)
	for col in columns:
		var column: Array = []
		for row in rows:
			var view := player_grid.get_node("Slot%d" % (row * columns + col)) as CardView
			view.card_pressed.connect(_on_card_pressed)
			column.append(view)
		_player_cards.append(column)
	_opponent_cards = []
	_opponent_panels = []
	_opponent_frames = []
	_opponent_badges = []
	for o in MAX_OPPONENTS:
		var panel := board.get_node("Opponent%d" % o) as GridContainer
		_opponent_panels.append(panel)
		_opponent_frames.append(board.get_node("OpponentFrame%d" % o))
		_opponent_badges.append(board.get_node("OpponentBadge%d" % o))
		var views: Array = []
		for child in panel.get_children():
			if child is CardView:
				views.append(child)
		_opponent_cards.append(views)
	_score_rows = []
	for i in 4:
		_score_rows.append(status_row.get_node("Score%d" % i))
	_focus_cards = []
	for child in focus_grid.get_children():
		if child is CardView:
			_focus_cards.append(child)


# --- Layout ------------------------------------------------------------------

## Rahmen-Stile fuer das eigene Feld: ruhig bei Gegnerzug, golden bei eigenem Zug.
func _build_field_styles() -> void:
	_field_idle_style = StyleBoxFlat.new()
	_field_idle_style.bg_color = Color(0.03, 0.075, 0.09, 0.4)
	_field_idle_style.border_color = Color(0.659, 0.851, 0.745, 0.3)
	_field_idle_style.set_border_width_all(1)
	_field_idle_style.set_corner_radius_all(20)
	_field_idle_style.shadow_color = Color(0.0, 0.02, 0.03, 0.32)
	_field_idle_style.shadow_size = 16
	_field_idle_style.shadow_offset = Vector2(0, 8)
	_field_active_style = StyleBoxFlat.new()
	_field_active_style.bg_color = Color(0.05, 0.105, 0.115, 0.5)
	_field_active_style.border_color = Color(0.965, 0.847, 0.604, 0.72)
	_field_active_style.set_border_width_all(2)
	_field_active_style.set_corner_radius_all(20)
	_field_active_style.shadow_color = Color(0.96, 0.78, 0.45, 0.22)
	_field_active_style.shadow_size = 22
	_field_active_style.shadow_offset = Vector2(0, 6)

## Sitzplaetze der Gegner (Sitz 1..n-1) als Himmelsrichtung auf dem Tisch:
## 2 Spieler gegenueber (oben, auf dem Kopf), 3 Spieler links/rechts,
## 4 Spieler im Kreis (links, oben, rechts). Der Mensch sitzt immer unten.
static func seat_directions(player_count: int) -> Array:
	if player_count <= 2:
		return ["top"]
	if player_count == 3:
		return ["left", "right"]
	return ["left", "top", "right"]


func _apply_layout() -> void:
	if board == null:
		return
	var viewport_size := size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = get_viewport_rect().size
	var margin := Responsive.game_page_margin(viewport_size)
	_page_margin_value = float(margin)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		page_margin.add_theme_constant_override(side, margin)
	var portrait := Responsive.is_portrait(viewport_size)
	var avail := Vector2(viewport_size.x - 2.0 * margin, viewport_size.y - 2.0 * margin)
	_viewport = viewport_size
	# Zuerst die HUD-Inhalte an die Breite anpassen (setzt Mindestbreiten),
	# danach die Leiste selbst setzen, sonst bleibt sie auf alter Mindestbreite.
	if state != null:
		_arrange_score_rows(state.players.size())
		_refresh_score_bar()
	var bar_h := maxf(STATUS_BAR_HEIGHT_PORTRAIT if portrait else STATUS_BAR_HEIGHT, status_bar.get_combined_minimum_size().y)
	status_bar.position = Vector2(0.0, avail.y - bar_h)
	status_bar.size = Vector2(avail.x, bar_h)
	board.position = Vector2.ZERO
	board.size = Vector2(avail.x, maxf(avail.y - bar_h - 6.0, 180.0))
	focus_layer.position = Vector2(-float(margin), -float(margin))
	focus_layer.size = viewport_size
	_layout_board(portrait)
	_layout_focus(portrait)
	if _focus_state == FOCUS_STATE_OPEN:
		_apply_focus_target()


func _layout_board(portrait: bool) -> void:
	var bw := board.size.x
	var bh := board.size.y
	var center_x := bw * 0.5
	var player_count := state.players.size() if state != null else 4
	var seats := seat_directions(player_count)
	var equal_fields := player_count <= 2

	# Stapelgroesse (Ziehstapel als Rueckseite, Ablage offen, ggf. gezogene Karte)
	var pile_w := 72.0 if portrait else 60.0
	var pile_h := roundf(pile_w * CARD_ASPECT)
	_pile_card_size = Vector2(pile_w, pile_h)
	stock_card.custom_minimum_size = _pile_card_size
	stock_card.size = _pile_card_size
	discard_card.custom_minimum_size = _pile_card_size
	discard_card.size = _pile_card_size
	drawn_card.custom_minimum_size = _pile_card_size
	drawn_card.size = _pile_card_size
	drawn_box.size = drawn_box.get_combined_minimum_size()
	var slot_h := pile_h
	var pile_gap := 12.0 if portrait else 10.0
	var visible_slots: Array = [stock_card, discard_card]
	if drawn_box.visible:
		visible_slots.append(drawn_box)
	var total_w := visible_slots.size() * pile_w + (visible_slots.size() - 1) * pile_gap

	var throw_size := throw_button.get_combined_minimum_size()
	throw_button.size = throw_size

	# 1vs1 auf breiten Querflaechen: eigene Auslage gross links, Gegner gross
	# rechts, Stapel in der Mitte. Fuellt den Tisch und macht die Karten gross.
	if player_count == 2 and not portrait and bw >= bh * 1.35:
		_layout_duel_wide(bw, bh, pile_w, slot_h, pile_gap, visible_slots, throw_size)
		return

	var top_panel := _panel_for_seat(seats, "top")
	var top_frame := _frame_for_seat(seats, "top")
	var top_badge := _badge_for_seat(seats, "top")

	var human_hw := 44.0
	var opp_hw := 34.0 if portrait else 32.0
	var throw_below := portrait
	var block_h := slot_h

	if portrait:
		human_hw = clampf((bw - 12.0 - BADGE_W - BADGE_GAP - 2.0 * FIELD_PAD - 3.0 * CARD_GAP) / 4.0, 44.0, 96.0)
		if equal_fields:
			opp_hw = human_hw
	else:
		# Abwerfen-Knopf quer rechts neben die Stapel, wenn Platz ist; sonst darunter.
		var right_limit := bw - 2.0
		if seats.has("right"):
			var f_right := (_opponent_panels[0] as Control).size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
			right_limit = bw - 2.0 - f_right.y - 10.0
		var total_w3 := 3.0 * pile_w + 2.0 * pile_gap
		var side_space := right_limit - (center_x + total_w3 * 0.5)
		throw_below = side_space < throw_size.x + 10.0
		if equal_fields:
			block_h = slot_h + (throw_size.y + 4.0 if throw_below else 0.0)
			var fh := floorf((bh - block_h - 28.0) * 0.5)
			var ch := floorf((fh - 2.0 * FIELD_PAD - 2.0 * CARD_GAP) / 3.0)
			human_hw = clampf(floorf(ch / CARD_ASPECT), 40.0, 96.0)
			var hw_w := floorf((bw - 12.0 - BADGE_W - BADGE_GAP - 2.0 * FIELD_PAD - 3.0 * CARD_GAP) / 4.0)
			human_hw = minf(human_hw, hw_w)
			opp_hw = human_hw

	# Kartengroessen setzen (alle Gegner gleich; bei 1vs1 so gross wie eigene)
	for views in _opponent_cards:
		_set_cards_size(views, opp_hw)
	for panel in _opponent_panels:
		(panel as Control).size = (panel as Control).get_combined_minimum_size()

	if not portrait and not equal_fields:
		block_h = slot_h + (throw_size.y + 4.0 if throw_below else 0.0)
		var top_bottom_pre := 2.0
		if top_panel != null:
			top_bottom_pre = 2.0 + top_panel.size.y + 2.0 * FIELD_PAD + 8.0
		var human_top_pre := top_bottom_pre + block_h + 8.0
		var avail_h := bh - human_top_pre - 2.0
		var ch_h := (avail_h - 2.0 * FIELD_PAD - 2.0 * CARD_GAP) / 3.0
		var hw_h := floorf(ch_h / CARD_ASPECT)
		var hw_w := floorf((bw - 12.0 - BADGE_W - BADGE_GAP - 2.0 * FIELD_PAD - 3.0 * CARD_GAP) / 4.0)
		human_hw = clampf(minf(hw_h, minf(hw_w, 96.0)), 36.0, 96.0)

	# Eigenes Feld unten (aufrecht), mit Rahmen und Namensschild links
	_place_player_human(center_x, human_hw, bh)
	var human_top := player_field.position.y - 8.0

	# Oberes Feld (gegenueber, 180 Grad gedreht)
	var top_bottom := 2.0
	if top_panel != null:
		var fsize := top_panel.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
		_place_field(top_panel, top_frame, top_badge, Vector2(center_x, 2.0 + fsize.y * 0.5), float(SEAT_ROTATIONS["top"]), "left")
		top_bottom = 2.0 + fsize.y + 8.0

	# Stapel in der Mitte zwischen oberem Feld und eigener Auslage
	if throw_below:
		block_h = slot_h + throw_size.y + 4.0
	var gap := maxf(human_top - top_bottom, block_h)
	var block_top := top_bottom + maxf((gap - block_h) * 0.5, 0.0)
	_place_piles(center_x, block_top, slot_h, visible_slots, pile_gap, pile_w)
	if throw_below:
		throw_button.position = Vector2(center_x - throw_size.x * 0.5, piles.position.y + slot_h + 4.0)
	else:
		throw_button.position = Vector2(piles.position.x + piles.size.x + 10.0, piles.position.y + (slot_h - throw_size.y) * 0.5)

	# Seitliche Gegnerfelder (links +90, rechts -90), Namensschild darueber
	var middle_y := piles.position.y + slot_h * 0.5
	for i in _opponent_panels.size():
		var panel := _opponent_panels[i] as Control
		var frame := _opponent_frames[i] as Control
		var badge := _opponent_badges[i] as Control
		if i >= seats.size():
			panel.rotation = 0.0
			frame.rotation = 0.0
			frame.visible = false
			badge.visible = false
			continue
		var seat: String = seats[i]
		if seat == "top":
			continue
		var fsize := panel.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
		var rotated_w := fsize.y
		var cx := 2.0 + rotated_w * 0.5 if seat == "left" else bw - 2.0 - rotated_w * 0.5
		# Schild steht aufrecht ueber dem Feld: oben genug Platz lassen.
		var side_y := maxf(middle_y, 2.0 + BADGE_H + 2.0 + fsize.x * 0.5)
		_place_field(panel, frame, badge, Vector2(cx, side_y), float(SEAT_ROTATIONS[seat]), "above")


## 1vs1 breit: eigene Auslage aufrecht links, Gegnerfeld rechts (-90 Grad),
## Stapel senkrecht mittig zwischen beiden, Abwerfen-Knopf unter den Stapeln.
func _layout_duel_wide(bw: float, bh: float, pile_w: float, slot_h: float, pile_gap: float, visible_slots: Array, throw_size: Vector2) -> void:
	var center := Vector2(bw * 0.5, bh * 0.5)
	var side_pad := 10.0
	var mid_gap := 18.0
	var piles_w := 3.0 * pile_w + 2.0 * pile_gap
	var badge_room := 2.0 + BADGE_H + 4.0
	# Breite: Schild + eigenes Feld + Stapel + Gegnerfeld (gedreht) + Raender.
	var fixed_w := 2.0 * side_pad + BADGE_W + BADGE_GAP + 3.0 * CARD_GAP + 4.0 * FIELD_PAD + 2.0 * mid_gap + piles_w + CARD_ASPECT * (2.0 * CARD_GAP + 2.0 * FIELD_PAD)
	var by_width := (bw - fixed_w) / (4.0 + 3.0 * CARD_ASPECT)
	# Hoehe: Gegnerfeld gedreht (Breite wird Hoehe) braucht Platz fuers Schild.
	var by_height_badge := (bh - badge_room - 3.0 * CARD_GAP - 2.0 * FIELD_PAD) / 4.0
	var by_height_own := ((bh - 4.0 - 2.0 * CARD_GAP - 2.0 * FIELD_PAD) / 3.0) / CARD_ASPECT
	var cw := clampf(floorf(minf(by_width, minf(by_height_badge, by_height_own))), 44.0, 150.0)
	# Stapel wachsen mit den Karten mit (bleiben aber schmaler als eine Karte),
	# danach die Kartenbreite mit dem groesseren Stapelblock neu berechnen.
	var wide_pile_w := clampf(roundf(cw * 0.62), 60.0, 84.0)
	var wide_piles_w := 3.0 * wide_pile_w + 2.0 * pile_gap
	var fixed_wide := 2.0 * side_pad + BADGE_W + BADGE_GAP + 3.0 * CARD_GAP + 4.0 * FIELD_PAD + 2.0 * mid_gap + wide_piles_w + CARD_ASPECT * (2.0 * CARD_GAP + 2.0 * FIELD_PAD)
	cw = clampf(floorf(minf((bw - fixed_wide) / (4.0 + 3.0 * CARD_ASPECT), minf(by_height_badge, by_height_own))), 44.0, 150.0)
	var wide_pile_size := Vector2(wide_pile_w, roundf(wide_pile_w * CARD_ASPECT))
	_pile_card_size = wide_pile_size
	stock_card.custom_minimum_size = wide_pile_size
	stock_card.size = wide_pile_size
	discard_card.custom_minimum_size = wide_pile_size
	discard_card.size = wide_pile_size
	drawn_card.custom_minimum_size = wide_pile_size
	drawn_card.size = wide_pile_size
	drawn_box.size = drawn_box.get_combined_minimum_size()
	var wide_slot_h := wide_pile_size.y
	var target := Vector2(cw, roundf(cw * CARD_ASPECT))
	if not target.is_equal_approx(_card_size):
		_card_size = target
		for column in _player_cards:
			for view in column:
				(view as CardView).custom_minimum_size = target
	_set_cards_size(_opponent_cards[0] as Array, cw)
	for panel in _opponent_panels:
		(panel as Control).size = (panel as Control).get_combined_minimum_size()

	# Eigene Auslage links, aufrecht, Schild links daneben.
	player_area.size = player_area.get_combined_minimum_size()
	var fsize := player_area.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
	var frame_x := side_pad + BADGE_W + BADGE_GAP
	var frame_y := (bh - fsize.y) * 0.5
	player_field.size = fsize
	player_field.position = Vector2(frame_x, frame_y)
	player_area.position = Vector2(frame_x + FIELD_PAD, frame_y + FIELD_PAD)
	player_badge.size = Vector2(BADGE_W, BADGE_H)
	player_badge.position = Vector2(side_pad, frame_y + fsize.y * 0.5 - BADGE_H * 0.5)

	# Gegnerfeld rechts, um -90 Grad gedreht, Schild aufrecht darueber.
	for i in _opponent_panels.size():
		var panel := _opponent_panels[i] as Control
		var frame := _opponent_frames[i] as Control
		var badge := _opponent_badges[i] as Control
		if i == 0:
			var ofsize := panel.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
			var ocx := bw - side_pad - ofsize.y * 0.5
			_place_field(panel, frame, badge, Vector2(ocx, center.y), float(SEAT_ROTATIONS["right"]), "above")
		else:
			panel.rotation = 0.0
			frame.rotation = 0.0
			frame.visible = false
			badge.visible = false

	# Stapel senkrecht mittig, Abwerfen-Knopf darunter.
	var block_h := wide_slot_h + 8.0 + throw_size.y
	var block_top := (bh - block_h) * 0.5
	_place_piles(center.x, block_top, wide_slot_h, visible_slots, pile_gap, wide_pile_w)
	throw_button.position = Vector2(center.x - throw_size.x * 0.5, block_top + wide_slot_h + 8.0)


func _place_player_human(center_x: float, card_w: float, bh: float) -> void:
	var target := Vector2(card_w, roundf(card_w * CARD_ASPECT))
	if not target.is_equal_approx(_card_size):
		_card_size = target
		for column in _player_cards:
			for view in column:
				(view as CardView).custom_minimum_size = target
	player_area.size = player_area.get_combined_minimum_size()
	var fsize := player_area.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
	var group_w := BADGE_W + BADGE_GAP + fsize.x
	var frame_x := center_x - group_w * 0.5 + BADGE_W + BADGE_GAP
	var frame_y := bh - fsize.y - 2.0
	player_field.size = fsize
	player_field.position = Vector2(frame_x, frame_y)
	player_area.position = Vector2(frame_x + FIELD_PAD, frame_y + FIELD_PAD)
	player_badge.size = Vector2(BADGE_W, BADGE_H)
	player_badge.position = Vector2(center_x - group_w * 0.5, frame_y + fsize.y * 0.5 - BADGE_H * 0.5)


## Setzt Rahmen, Raster und Namensschild eines Gegnerfelds.
## badge_side: "left" (aufrecht links neben dem Feld) oder "above" (aufrecht darueber).
func _place_field(grid: Control, frame: Control, badge: Control, center: Vector2, angle: float, badge_side: String) -> void:
	var fsize := grid.size + Vector2(2.0 * FIELD_PAD, 2.0 * FIELD_PAD)
	frame.size = fsize
	frame.pivot_offset = fsize * 0.5
	frame.position = center - fsize * 0.5
	frame.rotation = angle
	frame.visible = grid.visible
	grid.pivot_offset = grid.size * 0.5
	grid.position = center - grid.size * 0.5
	grid.rotation = angle
	badge.size = Vector2(BADGE_W, BADGE_H)
	if badge_side == "left":
		var half_w := fsize.x * 0.5
		badge.position = Vector2(center.x - half_w - BADGE_GAP - BADGE_W, center.y - BADGE_H * 0.5)
	else:
		var half_h := fsize.x * 0.5
		badge.position = Vector2(center.x - BADGE_W * 0.5, center.y - half_h - BADGE_H - 2.0)


func _place_piles(center_x: float, block_top: float, slot_h: float, visible_slots: Array, pile_gap: float, pile_w: float) -> void:
	var total_w := visible_slots.size() * pile_w + (visible_slots.size() - 1) * pile_gap
	piles.position = Vector2(center_x - total_w * 0.5, block_top)
	piles.size = Vector2(total_w, slot_h)
	for i in visible_slots.size():
		var slot := visible_slots[i] as Control
		slot.position = Vector2(i * (pile_w + pile_gap), (slot_h - slot.size.y) * 0.5)


func _ridex(seats: Array, seat: String) -> int:
	for i in mini(seats.size(), MAX_OPPONENTS):
		if seats[i] == seat:
			return i
	return -1


func _panel_for_seat(seats: Array, seat: String) -> Control:
	var idx := _ridex(seats, seat)
	return _opponent_panels[idx] as Control if idx >= 0 else null


func _frame_for_seat(seats: Array, seat: String) -> Control:
	var idx := _ridex(seats, seat)
	return _opponent_frames[idx] as Control if idx >= 0 else null


func _badge_for_seat(seats: Array, seat: String) -> Control:
	var idx := _ridex(seats, seat)
	return _opponent_badges[idx] as Control if idx >= 0 else null


func _set_cards_size(views: Array, card_w: float) -> void:
	var target := Vector2(card_w, roundf(card_w * CARD_ASPECT))
	for view in views:
		(view as CardView).custom_minimum_size = target


# --- Gegnerfokus: Zielgroesse im Tischbereich ---------------------------------

func _layout_focus(portrait: bool) -> void:
	if board == null or board.size.x <= 0.0:
		return
	var m := _page_margin_value
	var board_rect := Rect2(Vector2(m, m) + board.position, board.size)
	var area := board_rect.grow(-8.0)
	var pad := 14.0
	# Kopfzeile so hoch wie Name + Schliessen-Knopf, damit sich nichts ueberlappt.
	var header_h := maxf(48.0, focus_header.get_combined_minimum_size().y + 4.0)
	var gap_h := 10.0
	var h_avail := area.size.y - 2.0 * pad - header_h - gap_h
	var w_avail := area.size.x - 2.0 * pad
	var ch := floorf((h_avail - 2.0 * CARD_GAP) / 3.0)
	var cw := floorf(ch / CARD_ASPECT)
	var cw_by_width := floorf((w_avail * 0.78 - 3.0 * CARD_GAP) / 4.0)
	cw = clampf(minf(cw, minf(cw_by_width, 120.0)), 44.0, 120.0)
	var ch_final := roundf(cw * CARD_ASPECT)
	_set_cards_size(_focus_cards, cw)
	focus_grid.size = focus_grid.get_combined_minimum_size()
	_focus_grid_size = focus_grid.size
	var view_w := maxf(_focus_grid_size.x, 220.0) + 2.0 * pad
	var view_h := pad + header_h + gap_h + _focus_grid_size.y + pad
	_focus_size = Vector2(ceilf(view_w), ceilf(view_h))
	focus_view.size = _focus_size
	focus_view.pivot_offset = _focus_size * 0.5
	focus_header.position = Vector2(pad, pad)
	focus_header.size = Vector2(_focus_size.x - 2.0 * pad, header_h)
	focus_grid.position = Vector2(pad + (_focus_size.x - 2.0 * pad - _focus_grid_size.x) * 0.5, pad + header_h + gap_h)
	_focus_target_center = area.get_center()


func _apply_focus_target() -> void:
	focus_view.pivot_offset = _focus_size * 0.5
	focus_view.size = _focus_size
	focus_view.position = _focus_target_center - _focus_size * 0.5
	focus_view.rotation = 0.0
	focus_view.scale = Vector2.ONE


func _focus_origin(opponent_index: int) -> Dictionary:
	var grid := _opponent_panels[opponent_index] as Control
	var center := grid.get_global_transform() * (grid.size * 0.5)
	var scale_factor := _focus_grid_size.x / maxf(grid.size.x, 1.0)
	return {"center": center, "rotation": grid.rotation, "scale": scale_factor}


# --- Darstellung -------------------------------------------------------------

func _refresh() -> void:
	if state == null:
		return
	round_label.text = "Runde %d" % state.round_number
	var player_count := state.players.size()
	var kind := str(state.pending.get("type", ""))
	var human_turn := state.is_active_turn() and state.current_player == PLAYER_SEAT
	var human_highlight := human_turn or (state.phase == GameState.Phase.SETUP and _human_must_reveal())
	player_field.add_theme_stylebox_override("panel", _field_active_style if human_highlight else _field_idle_style)

	# Gegner (Sitz 1..n-1 -> Opponent0..2)
	for o in MAX_OPPONENTS:
		var panel := _opponent_panels[o] as Control
		var frame := _opponent_frames[o] as Control
		var badge := _opponent_badges[o] as Control
		var has_seat := o + 1 < player_count
		if o != _focus_opponent or _focus_state == FOCUS_STATE_NONE:
			var vis := has_seat and not (o == _focus_opponent and _focus_state != FOCUS_STATE_NONE)
			panel.visible = vis
			frame.visible = vis
		badge.visible = has_seat
		if not has_seat:
			continue
		var player: PlayerState = state.players[o + 1]
		var views: Array = _opponent_cards[o]
		for slot in views.size():
			var col := slot % int(state.config.columns)
			var row := int(slot / int(state.config.columns))
			var view := views[slot] as CardView
			if player.has_card(col, row):
				var card: Card = player.card_at(col, row)
				view.visible = true
				view.show_value(card.value, card.face_up)
				view.set_playable(false)
			else:
				view.visible = false

	# Eigene Auslage
	var me: PlayerState = state.players[PLAYER_SEAT]
	for col in state.config.columns:
		for row in state.config.rows:
			var view := _player_cards[col][row] as CardView
			if me.has_card(col, row):
				var card: Card = me.card_at(col, row)
				view.visible = true
				view.show_value(card.value, card.face_up)
				view.set_playable(_is_player_card_playable(col, row, human_turn, kind))
			else:
				view.visible = false

	# Stapel: Ziehstapel zeigt immer die Rueckseite, Ablage die obere offene Karte.
	var can_draw := human_turn and state.pending.is_empty() and (state.stock.size() > 0 or state.discard.size() > 1)
	stock_card.show_value(0, false)
	stock_card.set_playable(can_draw)
	stock_card.tooltip_text = "Ziehen (%d Karten)" % state.stock.size()
	var has_discard := state.discard.size() > 0
	discard_card.visible = has_discard
	if has_discard:
		discard_card.show_value((state.discard.back() as Card).value, true)
	discard_card.set_playable(human_turn and state.pending.is_empty() and has_discard)

	# Gezogene Karte (ziehen auf eigene Karte = tauschen, ziehen auf Ablage = abwerfen)
	var drawn_pending := kind == "drawn"
	var throw_visible := drawn_pending and human_turn
	var layout_changed := drawn_box.visible != drawn_pending or throw_button.visible != throw_visible
	drawn_box.visible = drawn_pending
	if drawn_pending:
		drawn_card.show_value((state.pending["card"] as Card).value, true)
	drawn_card.set_playable(human_turn and drawn_pending)
	throw_button.visible = throw_visible
	throw_button.disabled = not me.has_hidden_cards()

	turn_label.text = _turn_text()
	_refresh_badges()
	_refresh_score_bar()
	if _focus_opponent >= 0 and _focus_state != FOCUS_STATE_NONE:
		_refresh_focus_cards()
	if layout_changed and board != null and board.size.x > 0.0:
		_apply_layout()


func _short_name(text: String, max_chars: int) -> String:
	if text.length() > max_chars:
		return text.substr(0, max_chars - 1) + "…"
	return text


func _refresh_badges() -> void:
	if state == null:
		return
	var me: PlayerState = state.players[PLAYER_SEAT]
	(player_badge.get_node("Name") as Label).text = _short_name(me.display_name, 9).to_upper()
	(player_badge.get_node("Avatar") as AvatarIcon).accent = SEAT_COLORS[0]
	for o in MAX_OPPONENTS:
		var badge := _opponent_badges[o] as Control
		var idx := o + 1
		if idx >= state.players.size():
			continue
		(badge.get_node("Name") as Label).text = _short_name(state.players[idx].display_name, 9).to_upper()
		(badge.get_node("Avatar") as AvatarIcon).accent = SEAT_COLORS[idx % SEAT_COLORS.size()]


## Verteilt die Spielerabschnitte der HUD-Leiste: links der Mensch (und Bot 1),
## rechts die uebrigen Bots vor dem Menue-Knopf; in der Mitte Runde/Zug.
func _arrange_score_rows(player_count: int) -> void:
	if _score_layout_count == player_count:
		return
	_score_layout_count = player_count
	var left_count := 1 if player_count <= 2 else 2
	for i in 4:
		var row := _score_rows[i] as Control
		if row.get_parent() != null:
			row.get_parent().remove_child(row)
	for i in 4:
		var row := _score_rows[i] as Control
		if i >= player_count:
			score_left.add_child(row)
			row.visible = false
			continue
		if i < left_count:
			score_left.add_child(row)
		else:
			score_right.add_child(row)
			score_right.move_child(row, i - left_count)
		row.visible = true


func _refresh_score_bar() -> void:
	if state == null or status_row == null:
		return
	var player_count := state.players.size()
	_arrange_score_rows(player_count)
	var active := state.current_player if state.is_active_turn() else -1
	var viewport_size := _viewport if _viewport.x > 0.0 else (size if size.x > 0.0 else get_viewport_rect().size)
	var compact := Responsive.is_portrait(viewport_size) or viewport_size.x < 1000.0
	var center_w := 104.0 if compact else 170.0
	center_info.custom_minimum_size.x = center_w
	var row_sep := 6.0 if compact else 10.0
	var points_font := 15 if compact else 24
	var name_font := 10 if compact else 12
	score_left.add_theme_constant_override("separation", 6 if compact else 18)
	score_right.add_theme_constant_override("separation", 6 if compact else 18)
	status_row.add_theme_constant_override("separation", int(row_sep))
	round_label.add_theme_font_size_override("font_size", 10 if compact else 13)
	turn_label.add_theme_font_size_override("font_size", 15 if compact else 22)
	center_info.add_theme_constant_override("separation", 2 if compact else 0)
	menu_button.add_theme_font_size_override("font_size", 13 if compact else 17)
	menu_button.custom_minimum_size = Vector2(58, 36) if compact else Vector2(96, 50)
	# Feste, gleiche Mindestbreite fuer links/rechts: Runde/Zug bleiben exakt mittig.
	var avail_x := viewport_size.x - 2.0 * _page_margin_value
	var share := floorf(maxf((avail_x - 24.0 - center_w - 2.0 * row_sep) * 0.5, 0.0))
	score_left.custom_minimum_size.x = share
	score_right.custom_minimum_size.x = share
	for i in 4:
		var row := _score_rows[i] as Control
		if i >= player_count:
			row.visible = false
			continue
		var player: PlayerState = state.players[i]
		var seat_color: Color = SEAT_COLORS[i % SEAT_COLORS.size()]
		var icon := row.get_node("Avatar") as AvatarIcon
		icon.is_bot = player.is_bot
		icon.accent = seat_color
		icon.custom_minimum_size = Vector2(24, 24) if compact else Vector2(34, 34)
		var name_label := row.get_node("Info/Name") as Label
		name_label.theme_type_variation = "BoldLabel"
		var points_label := row.get_node("Info/Points") as Label
		points_label.theme_type_variation = "BoldLabel"
		name_label.text = _short_name(player.display_name, 8 if compact else 14).to_upper()
		points_label.text = "%d P" % player.total_score
		name_label.add_theme_font_size_override("font_size", name_font)
		points_label.add_theme_font_size_override("font_size", points_font)
		var is_active := i == active
		name_label.add_theme_color_override("font_color", SCORE_ACTIVE if is_active else MUTED)
		points_label.add_theme_color_override("font_color", SCORE_ACTIVE if is_active else seat_color.darkened(0.08))


func _is_player_card_playable(col: int, row: int, human_turn: bool, kind: String) -> bool:
	var me: PlayerState = state.players[PLAYER_SEAT]
	if not me.has_card(col, row):
		return false
	if state.phase == GameState.Phase.SETUP:
		return _human_must_reveal() and not me.card_at(col, row).face_up
	if not human_turn:
		return false
	if kind == "drawn" or kind == "discard_taken":
		return true
	if kind == "reveal":
		return not me.card_at(col, row).face_up
	return false


func _turn_text() -> String:
	if state.phase == GameState.Phase.SETUP:
		return "Karten aufdecken" if _human_must_reveal() else "Bots decken auf ..."
	if state.is_active_turn():
		var player: PlayerState = state.players[state.current_player]
		var suffix := " (letzter Zug)" if state.phase == GameState.Phase.LAST_TURN else ""
		if state.current_player == PLAYER_SEAT:
			return "Dein Zug" + suffix
		return "%s ist dran%s" % [player.display_name, suffix]
	return "Runde beendet" if state.phase == GameState.Phase.ROUND_END else "Spiel beendet"


# --- Gegnerfokus: oeffnen, schliessen, aktualisieren -------------------------

func _refresh_focus_cards() -> void:
	if _focus_opponent < 0 or state == null:
		return
	var player_index := _focus_opponent + 1
	if player_index >= state.players.size():
		return
	var player: PlayerState = state.players[player_index]
	focus_name.text = player.display_name
	for slot in _focus_cards.size():
		var col := slot % int(state.config.columns)
		var row := int(slot / int(state.config.columns))
		var view := _focus_cards[slot] as CardView
		if player.has_card(col, row):
			var card: Card = player.card_at(col, row)
			view.visible = true
			view.show_value(card.value, card.face_up)
			view.set_playable(false)
		else:
			view.visible = false


func _set_field_hidden(opponent_index: int, hidden: bool) -> void:
	if opponent_index < 0 or opponent_index >= _opponent_panels.size() or state == null:
		return
	var vis := (opponent_index + 1 < state.players.size()) and not hidden
	(_opponent_panels[opponent_index] as Control).visible = vis
	(_opponent_frames[opponent_index] as Control).visible = vis


func _open_focus(opponent_index: int) -> void:
	if _focus_state != FOCUS_STATE_NONE or state == null:
		return
	if round_result != null and round_result.visible:
		return
	if opponent_index < 0 or opponent_index >= _opponent_panels.size():
		return
	if opponent_index + 1 >= state.players.size():
		return
	_focus_opponent = opponent_index
	_refresh_focus_cards()
	var origin := _focus_origin(opponent_index)
	_set_field_hidden(opponent_index, true)
	focus_view.size = _focus_size
	focus_view.pivot_offset = _focus_size * 0.5
	focus_view.rotation = float(origin["rotation"])
	focus_view.scale = Vector2.ONE * float(origin["scale"])
	focus_view.position = (origin["center"] as Vector2) - _focus_size * 0.5
	focus_dim.modulate = Color(1, 1, 1, 0)
	focus_layer.visible = true
	_focus_state = FOCUS_STATE_OPENING
	if _focus_tween != null:
		_focus_tween.kill()
	_focus_tween = create_tween().set_parallel(true)
	_focus_tween.tween_property(focus_view, "position", _focus_target_center - _focus_size * 0.5, FOCUS_OPEN_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(focus_view, "rotation", 0.0, FOCUS_OPEN_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(focus_view, "scale", Vector2.ONE, FOCUS_OPEN_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_focus_tween.tween_property(focus_dim, "modulate:a", FOCUS_DIM_ALPHA, 0.22)
	_focus_tween.finished.connect(_on_focus_open_finished)


func _on_focus_open_finished() -> void:
	if _focus_state == FOCUS_STATE_OPENING:
		_focus_state = FOCUS_STATE_OPEN
		_focus_tween = null


func _request_close_focus() -> void:
	if _focus_state != FOCUS_STATE_OPEN:
		return
	_focus_state = FOCUS_STATE_CLOSING
	var o := _focus_opponent
	var origin := _focus_origin(o)
	_set_field_hidden(o, false)
	if _focus_tween != null:
		_focus_tween.kill()
	_focus_tween = create_tween().set_parallel(true)
	_focus_tween.tween_property(focus_view, "position", (origin["center"] as Vector2) - _focus_size * 0.5, FOCUS_CLOSE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_property(focus_view, "rotation", float(origin["rotation"]), FOCUS_CLOSE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_property(focus_view, "scale", Vector2.ONE * float(origin["scale"]), FOCUS_CLOSE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_property(focus_dim, "modulate:a", 0.0, FOCUS_CLOSE_TIME)
	_focus_tween.finished.connect(_finish_close_focus)


func _finish_close_focus() -> void:
	if _focus_state != FOCUS_STATE_CLOSING:
		return
	_focus_state = FOCUS_STATE_NONE
	if _focus_opponent >= 0:
		_set_field_hidden(_focus_opponent, false)
	_focus_opponent = -1
	focus_layer.visible = false
	focus_dim.modulate = Color(1, 1, 1, 0)
	_focus_tween = null


func _close_focus_instant() -> void:
	if _focus_tween != null:
		_focus_tween.kill()
		_focus_tween = null
	if _focus_opponent >= 0:
		_set_field_hidden(_focus_opponent, false)
	_focus_opponent = -1
	_focus_state = FOCUS_STATE_NONE
	_focus_press = false
	if focus_layer != null:
		focus_layer.visible = false
	if focus_dim != null:
		focus_dim.modulate = Color(1, 1, 1, 0)


# --- Eingabe: Klick, Drag and Drop, Fokus --------------------------------------

func _input(event: InputEvent) -> void:
	if state == null:
		return
	if _focus_state != FOCUS_STATE_NONE:
		_handle_focus_input(event)
		return
	if round_result != null and round_result.visible:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_tap_start = mouse.position
				_tap_candidate = true
			else:
				var tap := _tap_candidate
				_tap_candidate = false
				if _press_view != null:
					_handle_release(mouse.position)
				elif tap and mouse.position.distance_to(_tap_start) <= DRAG_THRESHOLD:
					_open_focus_at(mouse.position)
	elif event is InputEventMouseMotion:
		if _press_view != null:
			_handle_move((event as InputEventMouseMotion).position)
		elif _tap_candidate and (event as InputEventMouseMotion).position.distance_to(_tap_start) > DRAG_THRESHOLD:
			_tap_candidate = false
	elif event is InputEventScreenDrag:
		if _press_view != null:
			_handle_move((event as InputEventScreenDrag).position)
		elif _tap_candidate and (event as InputEventScreenDrag).position.distance_to(_tap_start) > DRAG_THRESHOLD:
			_tap_candidate = false
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_tap_start = touch.position
			_tap_candidate = true
		else:
			var tap2 := _tap_candidate
			_tap_candidate = false
			if _press_view != null:
				_handle_release(touch.position)
			elif tap2 and touch.position.distance_to(_tap_start) <= DRAG_THRESHOLD:
				_open_focus_at(touch.position)


func _handle_focus_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			_request_close_focus()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			_focus_press = true
		elif _focus_press:
			_focus_press = false
			_focus_release(mouse.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_focus_press = true
		elif _focus_press:
			_focus_press = false
			_focus_release(touch.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion or event is InputEventScreenDrag:
		get_viewport().set_input_as_handled()


func _focus_release(pointer: Vector2) -> void:
	if _focus_state != FOCUS_STATE_OPEN:
		return
	if focus_close.get_global_rect().has_point(pointer):
		_request_close_focus()
		return
	if not focus_view.get_global_rect().has_point(pointer):
		_request_close_focus()


func _open_focus_at(pointer: Vector2) -> void:
	if _focus_state != FOCUS_STATE_NONE:
		return
	for i in _opponent_panels.size():
		var panel := _opponent_panels[i] as Control
		if not panel.visible or i + 1 >= state.players.size():
			continue
		var frame := _opponent_frames[i] as Control
		var local := frame.get_global_transform().affine_inverse() * pointer
		if Rect2(Vector2.ZERO, frame.size).has_point(local):
			_open_focus(i)
			return


func _on_card_pressed(view: CardView) -> void:
	if round_result != null and round_result.visible:
		return
	if _focus_state != FOCUS_STATE_NONE:
		return
	if not view.is_playable or _press_view != null:
		return
	_press_view = view
	_press_pos = get_viewport().get_mouse_position()
	_dragging = false


func _handle_move(pointer: Vector2) -> void:
	if _press_view == null:
		return
	if not _dragging:
		if pointer.distance_to(_press_pos) < DRAG_THRESHOLD:
			return
		if not _can_drag(_press_view):
			# Verschieben auf einer nicht ziehbaren Karte: kein Klick beim Loslassen.
			_press_view = null
			return
		_begin_drag(_press_view)
	if _dragging:
		_update_drag(pointer)


func _handle_release(pointer: Vector2) -> void:
	if _press_view == null:
		return
	var view := _press_view
	if _dragging:
		_end_drag(pointer)
		return
	_press_view = null
	_perform_click(view)


func _perform_click(view: CardView) -> void:
	if view == stock_card:
		_on_stock_pressed()
	elif view == discard_card:
		_on_discard_clicked(view)
	else:
		_on_player_card_clicked(view)


func _can_drag(view: CardView) -> bool:
	if state == null or not (state.is_active_turn() and state.current_player == PLAYER_SEAT):
		return false
	if view == drawn_card:
		return str(state.pending.get("type", "")) == "drawn"
	if view == discard_card:
		return state.pending.is_empty() and state.discard.size() > 0
	return false


func _begin_drag(view: CardView) -> void:
	if view == null or not _can_drag(view):
		return
	_press_view = view
	_dragging = true
	_drag_ghost = (load(CARD_SCENE_PATH) as PackedScene).instantiate() as CardView
	_drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_ghost.z_index = 10
	add_child(_drag_ghost)
	var ghost_size := _pile_card_size * 1.12
	_drag_ghost.custom_minimum_size = ghost_size
	_drag_ghost.size = ghost_size
	_drag_ghost.show_value(view.current_value, true)
	_drag_ghost.set_playable(false)


func _update_drag(pointer: Vector2) -> void:
	if _drag_ghost != null:
		_drag_ghost.position = pointer - _drag_ghost.size * 0.5
	var hover: CardView = null
	if _press_view == drawn_card or _press_view == discard_card:
		var pos := _slot_at(pointer)
		if not pos.is_empty():
			hover = _player_cards[pos[0]][pos[1]] as CardView
	if hover != _hover_view:
		if _hover_view != null:
			_hover_view.set_selected(false)
		_hover_view = hover
		if _hover_view != null:
			_hover_view.set_selected(true)


func _end_drag(pointer: Vector2, cancelled: bool = false) -> void:
	var source := _press_view
	_press_view = null
	_dragging = false
	if _hover_view != null:
		_hover_view.set_selected(false)
		_hover_view = null
	if _drag_ghost != null:
		_drag_ghost.queue_free()
		_drag_ghost = null
	if cancelled or source == null or state == null:
		return
	if not (state.is_active_turn() and state.current_player == PLAYER_SEAT):
		return
	if source == drawn_card:
		var pos := _slot_at(pointer)
		if not pos.is_empty():
			# Gezogene Karte auf eigene Karte ziehen = tauschen.
			if engine.swap_with(pos[0], pos[1]):
				_after_action()
		elif discard_card.visible and discard_card.get_global_rect().has_point(pointer):
			# Gezogene Karte auf die Ablage ziehen = abwerfen, danach aufdecken.
			if engine.discard_drawn():
				_after_action()
	elif source == discard_card:
		var target := _slot_at(pointer)
		if not target.is_empty() and state.pending.is_empty():
			# Ablagekarte auf eigene Karte ziehen = nehmen und tauschen.
			if engine.take_discard() and engine.swap_with(target[0], target[1]):
				_after_action()


func _cancel_drag() -> void:
	if _press_view != null or _dragging:
		_end_drag(Vector2.ZERO, true)


func _slot_at(pointer: Vector2) -> Array:
	for col in _player_cards.size():
		var column: Array = _player_cards[col]
		for row in column.size():
			var view := column[row] as CardView
			if view.visible and view.get_global_rect().has_point(pointer):
				return [col, row]
	return []


# --- Ablauf ------------------------------------------------------------------

func _human_must_reveal() -> bool:
	return state.phase == GameState.Phase.SETUP and state.reveal_counts[PLAYER_SEAT] < state.config.reveal_at_start


func _find_player_pos(view: CardView) -> Array:
	for col in _player_cards.size():
		var column: Array = _player_cards[col]
		for row in column.size():
			if column[row] == view:
				return [col, row]
	return []


func _after_action() -> void:
	_refresh()
	_advance_flow()


func _advance_flow() -> void:
	if state.phase == GameState.Phase.ROUND_END or state.phase == GameState.Phase.GAME_OVER:
		bot_timer.stop()
		_cancel_drag()
		_close_focus_instant()
		round_result.show_result(state)
		return
	if state.phase == GameState.Phase.SETUP:
		if not _human_must_reveal():
			bot_timer.start(bot_delay)
		return
	if state.is_active_turn() and state.current_player != PLAYER_SEAT:
		bot_timer.start(bot_delay)


func _on_player_card_clicked(view: CardView) -> void:
	var pos := _find_player_pos(view)
	if pos.is_empty():
		return
	if state.phase == GameState.Phase.SETUP:
		if _human_must_reveal() and engine.reveal_start_card(PLAYER_SEAT, pos[0], pos[1]):
			_after_action()
		return
	if not (state.is_active_turn() and state.current_player == PLAYER_SEAT):
		return
	var kind := str(state.pending.get("type", ""))
	var done := false
	if kind == "drawn" or kind == "discard_taken":
		done = engine.swap_with(pos[0], pos[1])
	elif kind == "reveal":
		done = engine.reveal_after_discard(pos[0], pos[1])
	if done:
		_after_action()


func _on_stock_pressed() -> void:
	if state.is_active_turn() and state.current_player == PLAYER_SEAT and state.pending.is_empty():
		if engine.draw_from_stock():
			_after_action()


func _on_discard_clicked(_view: CardView) -> void:
	if state.is_active_turn() and state.current_player == PLAYER_SEAT and state.pending.is_empty():
		if engine.take_discard():
			_after_action()


func _on_throw_pressed() -> void:
	if state.is_active_turn() and state.current_player == PLAYER_SEAT and str(state.pending.get("type", "")) == "drawn":
		if engine.discard_drawn():
			_after_action()


func _on_bot_timer_timeout() -> void:
	if not is_inside_tree() or state == null:
		return
	if state.phase == GameState.Phase.SETUP:
		for i in range(PLAYER_SEAT + 1, state.players.size()):
			if state.reveal_counts[i] < state.config.reveal_at_start:
				var pos: Array = bot.choose_start_card(engine, i, _bot_rng)
				engine.reveal_start_card(i, pos[0], pos[1])
				break
	elif state.is_active_turn() and state.current_player != PLAYER_SEAT:
		bot.take_turn(engine, _bot_rng)
	_after_action()


func _on_next_round_pressed() -> void:
	bot_timer.stop()
	_cancel_drag()
	_close_focus_instant()
	if state.phase == GameState.Phase.GAME_OVER:
		GameSession.restart()
	else:
		GameSession.next_round()
	engine = GameSession.engine
	state = engine.state
	round_result.visible = false
	_apply_layout()
	_refresh()
	_advance_flow()


func _on_menu_pressed() -> void:
	bot_timer.stop()
	_cancel_drag()
	_close_focus_instant()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
