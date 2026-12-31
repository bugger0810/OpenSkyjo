extends "res://scripts/tests/test_case.gd"
## Zugregeln: Ziehen, Nehmen, Tauschen, Abwerfen, Aufdecken, Stapel-Refill.
const Helpers := preload("res://scripts/tests/helpers.gd")


func _grid_with_hidden() -> Array:
	# col0 = 1, 2, verdeckt(5); sonst offen ohne Drillinge.
	return Helpers.columns([[1, 2, null], [2, 3, 4], [3, 4, 1], [4, 1, 2]])


func _rig(engine: RulesEngine, p0_grid: Array, p1_grid: Array, stock_values: Array, discard_values: Array) -> void:
	Helpers.rig_turn(engine, [p0_grid, p1_grid], stock_values, discard_values, 0)


func test_draw_from_stock_creates_pending_card() -> void:
	var engine := Helpers.make_engine(2, 1)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	assert_true(engine.draw_from_stock(), "Ziehen erlaubt")
	assert_eq(state.pending.get("type", ""), "drawn", "pending Typ")
	var drawn: Card = state.pending["card"]
	assert_eq(drawn.value, 8, "obere Karte gezogen")
	assert_false(drawn.face_up, "gezogene Karte verdeckt")
	assert_eq(state.stock.size(), 1, "Stapel kleiner")
	assert_eq(state.discard.size(), 2, "Ablage unveraendert")
	assert_true(Helpers.event_types(state).has("CARD_DRAWN"), "Ereignis CARD_DRAWN")
	# Waehrend pending sind andere Aktionen gesperrt.
	assert_false(engine.draw_from_stock(), "nicht zweimal ziehen")
	assert_false(engine.take_discard(), "nicht zusaetzlich Ablage nehmen")
	assert_eq(state.stock.size(), 1, "Stapel bleibt gleich")
	assert_eq(state.current_player, 0, "noch kein Spielerwechsel")


func test_swap_with_visible_card() -> void:
	var engine := Helpers.make_engine(2, 2)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	var player: PlayerState = state.players[0]
	engine.draw_from_stock()
	assert_true(engine.swap_with(0, 1), "Tausch mit offener Karte")
	assert_eq(player.card_at(0, 1).value, 8, "neue Karte liegt in der Auslage")
	assert_true(player.card_at(0, 1).face_up, "neue Karte liegt offen")
	assert_eq(state.discard.back().value, 2, "alte Karte auf der Ablage")
	assert_true(state.discard.back().face_up, "alte Karte liegt offen")
	assert_eq(state.discard.size(), 3, "Ablage um eine Karte groesser")
	assert_eq(state.pending.size(), 0, "pending geleert")
	assert_eq(state.current_player, 1, "naechster Spieler")
	assert_eq(state.phase, GameState.Phase.TURN, "weiter TURN")
	assert_true(Helpers.event_types(state).has("CARD_SWAPPED"), "Ereignis CARD_SWAPPED")


func test_swap_with_hidden_card_reveals_removed_card() -> void:
	var engine := Helpers.make_engine(2, 3)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	var player: PlayerState = state.players[0]
	var old_card: Card = player.card_at(0, 2)
	engine.draw_from_stock()
	assert_true(old_card.value == 5 and not old_card.face_up, "alte Karte war verdeckt")
	assert_true(engine.swap_with(0, 2), "Tausch mit verdeckter Karte")
	assert_eq(player.card_at(0, 2).value, 8, "neue Karte an der Stelle")
	assert_true(player.card_at(0, 2).face_up, "neue Karte offen")
	assert_eq(state.discard.back(), old_card, "alte Karte auf der Ablage")
	assert_true(old_card.face_up, "alte Karte ist jetzt offen")
	assert_eq(player.raw_sum(), 1 + 2 + 8 + 9 + 8 + 7, "Summe ohne Drilling")


func test_take_discard_requires_swap() -> void:
	var engine := Helpers.make_engine(2, 4)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.take_discard(), "Ablage nehmen")
	assert_eq(state.pending.get("type", ""), "discard_taken", "pending Typ")
	assert_eq((state.pending["card"] as Card).value, 4, "obere Ablagekarte")
	assert_eq(state.discard.size(), 1, "Ablage verkleinert")
	assert_false(engine.discard_drawn(), "Ablagekarte darf nicht abgeworfen werden")
	assert_eq(state.pending.get("type", ""), "discard_taken", "pending unveraendert")
	assert_false(engine.take_discard(), "nicht zweimal nehmen")
	assert_false(engine.draw_from_stock(), "nicht zusaetzlich ziehen")
	assert_true(engine.swap_with(0, 0), "Tausch ist Pflicht und erlaubt")
	assert_eq(player.card_at(0, 0).value, 4, "neue Karte")
	assert_eq(state.discard.back().value, 1, "alte Karte auf der Ablage")
	assert_eq(state.discard.size(), 2, "Ablagegroesse")
	assert_eq(state.current_player, 1, "Spielerwechsel")


func test_take_discard_fails_on_empty_discard() -> void:
	var engine := Helpers.make_engine(2, 5)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [])
	assert_false(engine.take_discard(), "leere Ablage nicht nehmbar")
	assert_eq(engine.state.pending.size(), 0, "kein pending")
	assert_true(engine.draw_from_stock(), "Nachziehstapel geht weiter")


func test_discard_drawn_requires_reveal_afterwards() -> void:
	var engine := Helpers.make_engine(2, 6)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 3], [9, 4])
	var state := engine.state
	var player: PlayerState = state.players[0]
	engine.draw_from_stock()
	assert_true(engine.discard_drawn(), "gezogene Karte abwerfen")
	assert_eq(state.discard.back().value, 3, "abgeworfene Karte oben")
	assert_true(state.discard.back().face_up, "abgeworfene Karte offen")
	assert_eq(state.pending.get("type", ""), "reveal", "pending Typ reveal")
	assert_false(engine.swap_with(0, 0), "kein Tausch mehr in pending reveal")
	assert_false(engine.discard_drawn(), "nicht zweimal abwerfen")
	assert_eq(state.current_player, 0, "Zug noch nicht beendet")
	# Offene Karte darf nicht aufgedeckt werden.
	assert_false(engine.reveal_after_discard(0, 0), "offene Karte nicht waehlbar")
	assert_eq(state.pending.get("type", ""), "reveal", "pending bleibt")
	assert_false(engine.reveal_after_discard(0, 9), "Position ausserhalb")
	assert_false(engine.reveal_after_discard(9, 0), "Spalte ausserhalb")
	var hidden: Card = player.card_at(0, 2)
	assert_true(engine.reveal_after_discard(0, 2), "verdeckte Karte aufdecken")
	assert_true(hidden.face_up, "Karte ist offen")
	assert_eq(state.pending.size(), 0, "pending geleert")
	assert_eq(state.current_player, 1, "Spielerwechsel nach Aufdecken")
	assert_true(Helpers.event_types(state).has("CARD_REVEALED"), "Ereignis CARD_REVEALED")


func test_discard_and_reveal_convenience() -> void:
	var engine := Helpers.make_engine(2, 7)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [3], [9, 4])
	var state := engine.state
	# Ungueltige Karte: nichts passiert, pending bleibt drawn.
	engine.draw_from_stock()
	assert_false(engine.discard_and_reveal(0, 0), "offene Karte nicht aufdecken")
	assert_eq(state.pending.get("type", ""), "drawn", "pending bleibt drawn")
	assert_eq(state.discard.back().value, 4, "nichts abgeworfen")
	assert_true(engine.discard_and_reveal(0, 2), "abwerfen und aufdecken")
	assert_eq(state.discard.back().value, 3, "gezogene Karte abgeworfen")
	assert_true(state.players[0].card_at(0, 2).face_up, "Karte aufgedeckt")
	assert_eq(state.current_player, 1, "Spielerwechsel")


func test_actions_without_pending_are_rejected() -> void:
	var engine := Helpers.make_engine(2, 8)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	assert_false(engine.swap_with(0, 0), "kein Tausch ohne pending")
	assert_false(engine.discard_drawn(), "kein Abwerfen ohne pending")
	assert_false(engine.reveal_after_discard(0, 2), "kein Aufdecken ohne pending")
	assert_false(engine.discard_and_reveal(0, 2), "kein Abwerfen ohne pending")
	assert_eq(engine.state.pending.size(), 0, "Zustand unveraendert")
	assert_eq(engine.state.current_player, 0, "kein Spielerwechsel")


func test_swap_rejects_invalid_positions() -> void:
	var engine := Helpers.make_engine(2, 9)
	var cleared_column_grid := Helpers.columns([[], [2, 3, 4], [3, 4, 1], [4, 1, 2]])
	_rig(engine, cleared_column_grid, Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	engine.draw_from_stock()
	assert_false(engine.swap_with(0, 0), "abgeraeumte Spalte ist kein Ziel")
	assert_false(engine.swap_with(9, 0), "Spalte ausserhalb")
	assert_false(engine.swap_with(1, 9), "Zeile ausserhalb")
	assert_eq(state.pending.get("type", ""), "drawn", "pending bleibt")
	assert_true(engine.swap_with(1, 0), "gueltiges Ziel funktioniert")
	assert_eq(state.current_player, 1, "Spielerwechsel")


func test_discard_not_allowed_without_hidden_card() -> void:
	var engine := Helpers.make_engine(2, 10)
	_rig(engine, Helpers.face_up_no_triple(), Helpers.face_up_no_triple(), [7, 3], [9, 4])
	var state := engine.state
	engine.draw_from_stock()
	assert_false(engine.discard_drawn(), "ohne verdeckte Karte kein Abwerfen")
	assert_eq(state.pending.get("type", ""), "drawn", "pending bleibt drawn")
	assert_true(engine.swap_with(0, 0), "Tausch bleibt erlaubt")


func test_empty_stock_is_refilled_from_discard_except_top() -> void:
	var engine := Helpers.make_engine(2, 11)
	_rig(engine, Helpers.face_up_no_triple(), Helpers.face_up_no_triple(), [], [4, 7, 9])
	var state := engine.state
	assert_true(engine.draw_from_stock(), "Ziehen nach Auffuellen")
	var drawn: Card = state.pending["card"]
	assert_true(drawn.value == 4 or drawn.value == 7, "nur Karten unter der obersten Ablagekarte")
	assert_eq(state.discard.size(), 1, "oberste Ablagekarte bleibt liegen")
	assert_eq(state.discard.back().value, 9, "oberste Ablagekarte unveraendert")
	assert_eq(state.stock.size(), 1, "eine Karte bleibt im Stapel")
	assert_true(Helpers.event_types(state).has("STOCK_REFILLED"), "Ereignis STOCK_REFILLED")


func test_draw_fails_without_stock_and_without_refill_cards() -> void:
	var engine := Helpers.make_engine(2, 12)
	_rig(engine, Helpers.face_up_no_triple(), Helpers.face_up_no_triple(), [], [9])
	var state := engine.state
	assert_false(engine.draw_from_stock(), "kein Ziehen moeglich")
	assert_eq(state.pending.size(), 0, "kein pending")
	assert_eq(state.discard.size(), 1, "Ablage unveraendert")
	assert_true(engine.take_discard(), "Ablage nehmen geht noch")


func test_actions_fail_outside_active_turn() -> void:
	var engine := Helpers.make_engine(2, 13)
	_rig(engine, _grid_with_hidden(), Helpers.face_up_no_triple(), [7, 8], [9, 4])
	var state := engine.state
	for phase in [GameState.Phase.SETUP, GameState.Phase.ROUND_END, GameState.Phase.GAME_OVER]:
		state.phase = phase
		assert_false(engine.draw_from_stock(), "draw_from_stock in Phase %d" % phase)
		assert_false(engine.take_discard(), "take_discard in Phase %d" % phase)
		assert_false(engine.swap_with(0, 0), "swap_with in Phase %d" % phase)
		assert_false(engine.discard_drawn(), "discard_drawn in Phase %d" % phase)
		assert_false(engine.reveal_after_discard(0, 2), "reveal_after_discard in Phase %d" % phase)
	assert_eq(state.pending.size(), 0, "kein pending")
	assert_eq(state.stock.size(), 2, "Stapel unveraendert")
