extends "res://scripts/tests/test_case.gd"
## Drillinge: Pflicht zum Abraeumen, Reihenfolge auf der Ablage, kein Neubefuellen.
const Helpers := preload("res://scripts/tests/helpers.gd")


func test_triple_by_swap_clears_column_with_old_card_first() -> void:
	var engine := Helpers.make_engine(2, 1)
	var p0_grid := Helpers.columns([[7, 7, 2], [2, 3, 4], [3, 4, 1], [4, 1, null]])
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [9, 7], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.take_discard(), "7 von der Ablage nehmen")
	assert_eq(state.discard.size(), 1, "Ablage nach dem Nehmen")
	assert_true(engine.swap_with(0, 2), "Tausch vervollstaendigt den Drilling")
	assert_true(player.grid[0].is_empty(), "Spalte ist abgeraeumt und leer")
	assert_eq(state.discard.size(), 5, "alte Karte + drei Drillingkarten auf der Ablage")
	var values: Array = []
	for card: Card in state.discard:
		values.append(card.value)
	assert_eq(values, [9, 2, 7, 7, 7], "Reihenfolge: alte Karte zuerst, dann der Drilling")
	assert_eq(state.discard.back().value, 7, "oben liegt der Drillingswert")
	assert_eq(state.current_player, 1, "Zug beendet")
	var types := Helpers.event_types(state)
	assert_eq(types.slice(types.size() - 2), ["CARD_SWAPPED", "COLUMN_CLEARED"], "Ereignisreihenfolge")


func test_triple_by_reveal_after_discard_clears_column() -> void:
	var engine := Helpers.make_engine(2, 2)
	# col0 = 3, 3, verdeckt(3)
	var p0_grid := Helpers.columns([[3, 3, null], [2, 3, 4], [3, 4, 1], [4, 1, 2]], 3)
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [9, 4], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.draw_from_stock(), "8 ziehen")
	assert_true(engine.discard_drawn(), "8 abwerfen")
	assert_true(engine.reveal_after_discard(0, 2), "dritte 3 aufdecken")
	assert_true(player.grid[0].is_empty(), "Spalte abgeraeumt")
	var values: Array = []
	for card: Card in state.discard:
		values.append(card.value)
	assert_eq(values, [9, 4, 8, 3, 3, 3], "Reihenfolge auf der Ablage")
	assert_eq(state.current_player, 1, "Zug beendet")


func test_negative_triple_is_cleared_mandatory() -> void:
	var engine := Helpers.make_engine(2, 3)
	var p0_grid := Helpers.columns([[-1, -1, 2], [2, 3, 4], [3, 4, 1], [4, 1, 2]])
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [-1], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	var sum_before := player.raw_sum()
	assert_true(engine.take_discard(), "-1 nehmen")
	assert_true(engine.swap_with(0, 2), "Tausch mit -1")
	assert_true(player.grid[0].is_empty(), "negativer Drilling wird ebenfalls abgeraeumt")
	assert_eq(state.discard.back().value, -1, "Drillingswert liegt oben")
	# Die drei -1 waeren -3 Punkte gewesen; jetzt zaehlen sie nicht mehr.
	# Alt: Spalte 0 = -1-1+2 = 0, sonst 9+8+7 = 24. Neu: Spalte 0 leer, sonst 24.
	assert_eq(sum_before, 24, "Summe vorher")
	assert_eq(player.raw_sum(), 24, "Summe ohne die entfernten Karten")


func test_zero_triple_is_cleared_mandatory() -> void:
	var engine := Helpers.make_engine(2, 4)
	var p0_grid := Helpers.columns([[0, 0, 4], [2, 3, 4], [3, 4, 1], [4, 1, 2]])
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [0], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.take_discard(), "0 nehmen")
	assert_true(engine.swap_with(0, 2), "Tausch mit 0")
	assert_true(player.grid[0].is_empty(), "Null-Drillling wird abgeraeumt")
	assert_eq(state.discard.back().value, 0, "Drillingswert 0 liegt oben")


func test_two_equal_cards_do_not_clear() -> void:
	var engine := Helpers.make_engine(2, 5)
	var p0_grid := Helpers.columns([[7, 7, 2], [2, 3, 4], [3, 4, 1], [4, 1, 2]])
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [8], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.take_discard())
	assert_true(engine.swap_with(0, 2))
	assert_eq(player.grid[0].size(), 3, "Spalte bleibt bestehen")
	assert_eq(player.card_at(0, 2).value, 8, "Karte getauscht")
	assert_false(Helpers.event_types(state).has("COLUMN_CLEARED"), "kein Abraeumen")


func test_row_and_diagonal_do_not_clear() -> void:
	var engine := Helpers.make_engine(2, 6)
	# Zeile 0: 5,5,5,1 | Diagonale: (0,0)=5, (1,1)=5, (2,2)=5 | keine Spalte ist ein Drilling.
	var p0_grid := Helpers.columns([[5, 2, 3], [5, 5, 4], [5, 3, 5], [1, 4, 6]])
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [9], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.take_discard(), "9 nehmen")
	assert_true(engine.swap_with(3, 1), "Tausch in Spalte 3")
	assert_eq(player.grid[3].size(), 3, "Spalte 3 bleibt")
	for column in player.grid:
		assert_eq(column.size(), 3, "keine Spalte abgeraeumt")
	assert_false(Helpers.event_types(state).has("COLUMN_CLEARED"), "Zeile/Diagonale zaehlen nicht")


func test_cleared_column_is_never_refilled() -> void:
	var engine := Helpers.make_engine(2, 7)
	var p0_grid := Helpers.columns([[7, 7, 2], [2, 3, 4], [3, 4, 1], [4, 1, null]])
	var p1_grid := Helpers.columns([[1, 2, 3], [2, 3, null], [3, 4, 1], [4, 1, 2]])
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [8, 9, 10, 11], [7], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	engine.take_discard()
	engine.swap_with(0, 2)
	assert_true(player.grid[0].is_empty(), "Spalte 0 leer")
	# Weitere Zuege: Spieler 1 und Spieler 0 spielen weiter.
	assert_true(engine.take_discard())
	assert_true(engine.swap_with(1, 0), "Spieler 1 tauscht")
	assert_true(engine.draw_from_stock())
	assert_false(engine.swap_with(0, 3), "leere Spalte bleibt ungueltiges Ziel")
	assert_true(engine.swap_with(1, 2), "Spieler 0 tauscht in Spalte 1")
	assert_eq(player.grid[0].size(), 0, "Spalte 0 weiterhin leer")
	assert_false(player.has_card(0, 0), "keine Karte in abgeraeumter Spalte")
	assert_eq(player.all_cards().size(), 9, "Auslage dauerhaft um drei Karten kleiner")


func test_clearing_last_column_leaves_player_without_cards_and_triggers() -> void:
	var engine := Helpers.make_engine(2, 8)
	# Spieler 0 hat nur noch eine Spalte: 3, 3, verdeckt(3).
	var p0_grid := Helpers.columns([[3, 3, null], [], [], []], 3)
	Helpers.rig_turn(engine, [p0_grid, Helpers.face_up_no_triple()], [8], [9], 0)
	var state := engine.state
	var player: PlayerState = state.players[0]
	assert_true(engine.draw_from_stock(), "8 ziehen")
	assert_true(engine.discard_drawn(), "8 abwerfen")
	assert_true(engine.reveal_after_discard(0, 2), "3 aufdecken")
	assert_true(player.grid[0].is_empty(), "letzte Spalte abgeraeumt")
	assert_eq(player.all_cards().size(), 0, "keine Karten mehr")
	assert_eq(player.raw_sum(), 0, "Rundensumme 0")
	assert_eq(state.trigger_player, 0, "Spieler 0 loest die Runde aus")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase beginnt")
	assert_eq(state.current_player, 1, "Spieler 1 bekommt den letzten Zug")
	assert_true(Helpers.event_types(state).has("ROUND_TRIGGERED"), "Ereignis ROUND_TRIGGERED")


func test_multiple_triples_at_final_reveal_are_all_cleared() -> void:
	var engine := Helpers.make_engine(2, 9)
	var p0_grid := Helpers.columns([[3, 3, null], [], [], []], 3)
	# Spieler 1: Spalte 0 = 3,3,verdeckt(3), Spalte 1 = 4,4,verdeckt(4)
	var p1_grid := Helpers.columns([[3, 3, null], [4, 4, null], [1, 2, 3], [2, 3, 4]], 3)
	p1_grid[1][2][0] = 4
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [8, 7], [9], 0)
	var state := engine.state
	var p0: PlayerState = state.players[0]
	var p1: PlayerState = state.players[1]
	# Spieler 0 loest aus (zieht 7, wirft ab, deckt die letzte 3 auf).
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 deckt auf")
	assert_eq(state.trigger_player, 0, "Ausloeser")
	assert_eq(state.current_player, 1, "letzter Zug Spieler 1")
	# Spieler 1 nimmt die oberste Ablagekarte (3) und tauscht sie in Spalte 3.
	assert_true(engine.take_discard(), "3 von der Ablage")
	assert_eq((state.pending["card"] as Card).value, 3, "obere Karte ist 3")
	assert_true(engine.swap_with(3, 0), "Tausch in Spalte 3")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	assert_true(p0.grid[0].is_empty(), "Drilling Spieler 0 abgeraeumt")
	assert_true(p1.grid[0].is_empty(), "Drilling Spalte 0 abgeraeumt")
	assert_true(p1.grid[1].is_empty(), "Drilling Spalte 1 abgeraeumt")
	assert_eq(p1.grid[2].size(), 3, "Spalte 2 bleibt")
	assert_eq(p1.grid[3].size(), 3, "Spalte 3 bleibt")
	# Rest von Spieler 1: Spalte 2 = 1+2+3 = 6, Spalte 3 = 3+3+4 = 10.
	assert_eq(state.round_result["raw_sums"][1], 16, "Rundensumme Spieler 1")
	assert_eq(state.round_result["raw_sums"][0], 0, "Rundensumme Spieler 0")
	var tail: Array = []
	for i in range(state.discard.size() - 6, state.discard.size()):
		tail.append(state.discard[i].value)
	assert_eq(tail, [3, 3, 3, 4, 4, 4], "Spalten von links nach rechts auf der Ablage")
