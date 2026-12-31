extends "res://scripts/tests/test_case.gd"
## Rundenende: Ausloeser, letzter Zug fuer alle anderen, Wertung, naechste Runde.
const Helpers := preload("res://scripts/tests/helpers.gd")


## Spieler 0 hat genau eine verdeckte Karte (0,2) mit Wert 5. Summe 32.
func _p0_one_hidden() -> Array:
	return Helpers.columns([[1, 2, null], [2, 3, 4], [3, 4, 1], [4, 1, 2]])


func test_trigger_gives_opponent_one_last_turn_then_round_ends() -> void:
	var engine := Helpers.make_engine(2, 1)
	Helpers.rig_turn(engine, [_p0_one_hidden(), Helpers.face_up_no_triple(), ], [8, 9], [4], 0)
	var state := engine.state
	var p0: PlayerState = state.players[0]
	var p1: PlayerState = state.players[1]

	# Spieler 0 zieht 9, wirft sie ab und deckt die letzte verdeckte Karte auf.
	assert_true(engine.draw_from_stock(), "9 ziehen")
	assert_eq((state.pending["card"] as Card).value, 9, "obere Karte 9")
	assert_true(engine.discard_drawn(), "9 abwerfen")
	assert_true(engine.reveal_after_discard(0, 2), "letzte Karte aufdecken")
	assert_eq(p0.hidden_count(), 0, "Spieler 0 hat keine verdeckte Karte mehr")
	assert_eq(state.trigger_player, 0, "Spieler 0 ist Ausloeser")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_eq(state.current_player, 1, "Spieler 1 ist dran")
	assert_eq(state.round_result.size(), 0, "noch nicht gewertet")
	assert_true(Helpers.event_types(state).has("ROUND_TRIGGERED"), "Ereignis ROUND_TRIGGERED")

	# Spieler 1 bekommt genau einen Zug.
	assert_true(engine.take_discard(), "9 von der Ablage nehmen")
	assert_eq((state.pending["card"] as Card).value, 9, "obere Karte 9")
	assert_true(engine.swap_with(0, 0), "Tausch in Spalte 0")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	assert_eq(state.current_player, 1, "letzter Spieler bleibt stehen")
	assert_eq(state.trigger_player, 0, "Ausloeser bleibt gespeichert")
	assert_true(Helpers.event_types(state).has("ROUND_ENDED"), "Ereignis ROUND_ENDED")
	for player in state.players:
		assert_eq(player.hidden_count(), 0, "alle Karten offen")

	# Rundensummen: p0 = (1+2+5) + 9 + 8 + 7 = 32; p1 = (9+2+3) + 9 + 8 + 7 = 38.
	var result := state.round_result
	assert_eq(result["round_number"], 1, "Rundennummer")
	assert_eq(result["trigger"], 0, "Ausloeser im Ergebnis")
	assert_eq(result["raw_sums"], [32, 38], "Rohsummen")
	assert_eq(result["doubled"], [false, false], "keine Verdopplung (32 < 38)")
	assert_eq(result["round_points"], [32, 38], "Rundenpunkte")
	assert_eq(result["totals_before"], [0, 0], "Staende vor der Runde")
	assert_eq(result["totals_after"], [32, 38], "Staende nach der Runde")
	assert_eq(p0.total_score, 32, "Gesamtstand Spieler 0")
	assert_eq(p1.total_score, 38, "Gesamtstand Spieler 1")
	assert_eq(state.round_history.size(), 1, "Rundenhistorie")
	assert_eq(state.winners.size(), 0, "kein Spielende")


func test_three_players_each_get_one_last_turn() -> void:
	var engine := Helpers.make_engine(3, 2)
	Helpers.rig_turn(engine, [_p0_one_hidden(), Helpers.face_up_no_triple(), Helpers.face_up_no_triple()], [8, 9], [4], 0)
	var state := engine.state
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 loest aus")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_eq(state.current_player, 1, "Spieler 1 zuerst")

	assert_true(engine.take_discard(), "Spieler 1 nimmt 9")
	assert_true(engine.swap_with(0, 0), "Spieler 1 tauscht")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "noch nicht beendet")
	assert_eq(state.current_player, 2, "danach Spieler 2")

	assert_true(engine.take_discard(), "Spieler 2 nimmt die alte 1")
	assert_eq((state.pending["card"] as Card).value, 1, "obere Karte 1")
	assert_true(engine.swap_with(0, 0), "Spieler 2 tauscht")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "nach dem letzten Spieler beendet")
	assert_eq(state.round_result["raw_sums"].size(), 3, "drei Rundensummen")
	assert_eq(state.round_history.size(), 1, "eine Runde gezaehlt")


func test_second_player_running_out_in_last_turn_does_not_add_turns() -> void:
	var engine := Helpers.make_engine(2, 3)
	Helpers.rig_turn(engine, [_p0_one_hidden(), _p0_one_hidden()], [8, 9], [4], 0)
	var state := engine.state
	# Spieler 0 zieht 9, wirft ab, deckt auf und loest aus. Seine Summe: 32.
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 loest aus")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_eq(state.current_player, 1, "Spieler 1 letzter Zug")
	# Spieler 1 zieht 8, wirft ab, deckt seine letzte Karte auf. Summe ebenfalls 32.
	assert_true(engine.draw_from_stock(), "8 ziehen")
	assert_true(engine.discard_drawn(), "8 abwerfen")
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 1 deckt auf")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde sofort beendet, kein zweiter Durchlauf")
	assert_eq(state.trigger_player, 0, "erster Ausloeser bleibt")
	var result := state.round_result
	assert_eq(result["raw_sums"], [32, 32], "Rohsummen")
	# Ausloeser 32 (positiv), Gegner 32 <= 32 -> Verdopplung auf 64.
	assert_eq(result["doubled"], [true, false], "Ausloeser verdoppelt")
	assert_eq(result["round_points"], [64, 32], "Rundenpunkte")
	assert_eq(result["totals_after"], [64, 32], "Gesamtstaende")


func test_trigger_with_all_cards_face_up_by_swapping() -> void:
	var engine := Helpers.make_engine(2, 4)
	Helpers.rig_turn(engine, [Helpers.face_up_no_triple(), Helpers.face_up_no_triple()], [8], [9, 6], 0)
	var state := engine.state
	assert_true(engine.take_discard(), "6 nehmen")
	assert_true(engine.swap_with(0, 1), "offene 2 gegen 6 tauschen")
	assert_eq(state.trigger_player, 0, "alle Karten offen loest aus")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_eq(state.current_player, 1, "Spieler 1 letzter Zug")
	assert_true(engine.take_discard(), "2 nehmen")
	assert_true(engine.swap_with(0, 1), "Spieler 1 tauscht 2 ein")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	# p0: (1+6+3) + 9 + 8 + 7 = 34 (positiv), p1: (1+2+3) + 9 + 8 + 7 = 30 <= 34 -> p0 verdoppelt.
	assert_eq(state.round_result["raw_sums"], [34, 30], "Rohsummen")
	assert_eq(state.round_result["doubled"], [true, false], "Ausloeser verdoppelt")
	assert_eq(state.round_result["round_points"], [68, 30], "Rundenpunkte")
	assert_eq(state.players[0].total_score, 68, "Gesamtstand Spieler 0")
	assert_eq(state.players[1].total_score, 30, "Gesamtstand Spieler 1")


func test_negative_trigger_sum_is_not_doubled_at_round_end() -> void:
	var engine := Helpers.make_engine(2, 5)
	# Spieler 0: -4, -3, -1, -1 = -9 (letzte Karte verdeckt -1 in Spalte 0)
	var p0_grid := Helpers.columns([[-2, -1, null], [-1, -2, 0], [0, -1, 0], [-1, 0, 0]], -1)
	# Spieler 1: -5, -5, -1, -1 = -12; zieht 0 und tauscht gegen -2 -> -10.
	var p1_grid := Helpers.columns([[-2, -2, -1], [-2, -2, -1], [-1, 0, 0], [-1, 0, 0]])
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [0, 9], [0], 0)
	var state := engine.state
	# Spieler 0 zieht 9, wirft ab, deckt -1 auf. Summe -9.
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 loest aus")
	# Spieler 1 zieht 0 und tauscht sie gegen eine -2: Summe -12 + 2 = -10.
	assert_true(engine.draw_from_stock(), "Spieler 1 zieht 0")
	assert_eq((state.pending["card"] as Card).value, 0, "gezogene Karte 0")
	assert_true(engine.swap_with(0, 0), "Tausch -2 gegen 0")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	var result := state.round_result
	assert_eq(result["raw_sums"], [-9, -10], "Rohsummen")
	assert_eq(result["doubled"], [false, false], "negativer Ausloeser wird nicht verdoppelt, obwohl der Gegner niedriger ist")
	assert_eq(result["round_points"], [-9, -10], "Rundenpunkte")
	assert_eq(result["totals_after"], [-9, -10], "negative Gesamtstaende erlaubt")


func test_zero_trigger_sum_is_not_doubled_at_round_end() -> void:
	var engine := Helpers.make_engine(2, 6)
	# Spieler 0: nur noch Spalte 0 = 3,3,verdeckt(3). Wird abgeraeumt -> Summe 0.
	var p0_grid := Helpers.columns([[3, 3, null], [], [], []], 3)
	# Spieler 1: -2, -2, -1, -1 = -6
	var p1_grid := Helpers.columns([[-1, -1, 0], [-1, -1, 0], [0, 0, -1], [0, 0, -1]])
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [-1, 9], [0], 0)
	var state := engine.state
	engine.draw_from_stock()   # zieht 9
	engine.discard_drawn()     # wirft 9 ab
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 deckt 3 auf, Drilling faellt")
	assert_eq(state.trigger_player, 0, "Spieler 0 loest aus")
	# Spieler 1 zieht -1 und tauscht gegen 0: Summe -7.
	assert_true(engine.draw_from_stock(), "Spieler 1 zieht -1")
	assert_eq((state.pending["card"] as Card).value, -1, "gezogene Karte -1")
	assert_true(engine.swap_with(2, 0), "0 gegen -1 tauschen")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	var result := state.round_result
	assert_eq(result["raw_sums"], [0, -7], "Rohsummen")
	assert_eq(result["doubled"], [false, false], "Null wird nicht verdoppelt")
	assert_eq(result["round_points"], [0, -7], "Rundenpunkte")


func test_next_round_starter_is_previous_trigger() -> void:
	var engine := Helpers.make_engine(2, 7)
	# Spieler 1 (Index 1) loest aus, Spieler 0 bekommt den letzten Zug.
	Helpers.rig_turn(engine, [Helpers.face_up_no_triple(), _p0_one_hidden()], [8, 9], [4], 1)
	var state := engine.state
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 1 loest aus")
	assert_eq(state.trigger_player, 1, "Ausloeser Spieler 1")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_true(engine.take_discard(), "Spieler 0 nimmt 9")
	assert_true(engine.swap_with(0, 0), "Spieler 0 tauscht")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde beendet")
	var totals_before: Array = [state.players[0].total_score, state.players[1].total_score]
	assert_true(engine.start_next_round(), "naechste Runde startet")
	assert_eq(state.round_number, 2, "Rundennummer 2")
	assert_eq(state.phase, GameState.Phase.SETUP, "wieder SETUP")
	assert_eq(state.trigger_player, -1, "Ausloeser zurueckgesetzt")
	assert_eq(state.round_result.size(), 0, "Rundenergebnis zurueckgesetzt")
	assert_eq(state.stock.size(), 125, "frischer Nachziehstapel")
	assert_eq(state.discard.size(), 1, "frischer Ablagestapel")
	assert_eq([state.players[0].total_score, state.players[1].total_score], totals_before, "Gesamtstaende bleiben")
	for player in state.players:
		assert_eq(player.hidden_count(), 12, "alle Karten wieder verdeckt")
		assert_eq(player.face_up_count(), 0, "keine offene Karte")
	# Startkarten absichtlich so setzen, dass Spieler 0 die hoehere Summe haette.
	state.players[0].card_at(0, 0).value = 12
	state.players[0].card_at(1, 0).value = 12
	state.players[1].card_at(0, 0).value = -2
	state.players[1].card_at(1, 0).value = -1
	for p in 2:
		assert_true(engine.reveal_start_card(p, 0, 0))
		assert_true(engine.reveal_start_card(p, 1, 0))
	assert_eq(state.phase, GameState.Phase.TURN, "Turnphase")
	assert_eq(state.round_starter, 1, "Ausloeser der Vorrunde beginnt")
	assert_eq(state.current_player, 1, "aktueller Spieler")


func test_start_next_round_not_allowed_during_turn() -> void:
	var engine := Helpers.make_engine(2, 8)
	Helpers.rig_turn(engine, [Helpers.face_up_no_triple(), Helpers.face_up_no_triple()], [8], [9], 0)
	assert_false(engine.start_next_round(), "nur nach ROUND_END erlaubt")
	var setup_engine := Helpers.make_engine(2, 9)
	assert_false(setup_engine.start_next_round(), "nicht in SETUP erlaubt")
