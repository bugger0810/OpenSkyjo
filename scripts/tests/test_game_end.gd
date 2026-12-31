extends "res://scripts/tests/test_case.gd"
## Spielende: Schwelle 100, Gewinner, Gleichstand, Ausloeser-Verdopplung im Ablauf.
const Helpers := preload("res://scripts/tests/helpers.gd")


## Laesst eine Runde mit bekannten Rundensummen enden:
## Spieler 0 loest aus (Summe 29), Spieler 1 bekommt den letzten Zug (Summe 33).
## Keine Verdopplung, weil 33 > 29.
func _play_round_29_33(totals_before: Array, config: RuleConfig = null) -> RulesEngine:
	var engine := Helpers.make_engine(2, 5, config)
	var p0_grid := Helpers.columns([[1, 1, null], [4, 1, 2], [3, 4, 1], [4, 1, 2]])
	var p1_grid := Helpers.columns([[2, 3, 4], [1, 4, 1], [2, 4, 2], [3, 4, 3]])
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [4, 9], [9], 0)
	engine.state.players[0].total_score = int(totals_before[0])
	engine.state.players[1].total_score = int(totals_before[1])
	assert_true(engine.draw_from_stock(), "Spieler 0 zieht 9")
	assert_true(engine.discard_drawn(), "Spieler 0 wirft 9 ab")
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 deckt die letzte Karte auf")
	assert_eq(engine.state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_true(engine.draw_from_stock(), "Spieler 1 zieht 4")
	assert_eq((engine.state.pending["card"] as Card).value, 4, "gezogene Karte 4")
	assert_true(engine.swap_with(1, 1), "Spieler 1 tauscht 4 gegen 4")
	return engine


func test_below_threshold_round_ends_without_game_over() -> void:
	var engine := _play_round_29_33([30, 20])
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.ROUND_END, "nur Rundenende")
	assert_eq(state.winners.size(), 0, "kein Gewinner")
	assert_eq(state.round_result["raw_sums"], [29, 33], "Rohsummen")
	assert_eq(state.round_result["doubled"], [false, false], "keine Verdopplung")
	assert_eq(state.round_result["round_points"], [29, 33], "Rundenpunkte")
	assert_eq(state.round_result["totals_before"], [30, 20], "Staende vorher")
	assert_eq(state.round_result["totals_after"], [59, 53], "Staende nachher")
	assert_eq(state.players[0].total_score, 59, "Spieler 0 gesamt")
	assert_eq(state.players[1].total_score, 53, "Spieler 1 gesamt")
	assert_false(Helpers.event_types(state).has("GAME_OVER"), "kein GAME_OVER")
	assert_true(engine.start_next_round(), "naechste Runde erlaubt")
	assert_eq(state.round_number, 2, "Runde 2 laeuft")


func test_exactly_100_ends_game_and_highest_total_does_not_win() -> void:
	var engine := _play_round_29_33([71, 60])
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spielende bei genau 100")
	assert_eq(state.players[0].total_score, 100, "Spieler 0 erreicht genau 100")
	assert_eq(state.players[1].total_score, 93, "Spieler 1 bleibt darunter")
	assert_eq(state.winners, [1], "niedrigste Gesamtsumme gewinnt")
	assert_true(Helpers.event_types(state).has("GAME_OVER"), "Ereignis GAME_OVER")
	assert_false(engine.start_next_round(), "keine weitere Runde nach GAME_OVER")
	assert_eq(state.round_history.size(), 1, "eine gewertete Runde")


func test_total_above_100_ends_game() -> void:
	var engine := _play_round_29_33([80, 10])
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spielende ueber 100")
	assert_eq(state.players[0].total_score, 109, "Spieler 0 ueber 100")
	assert_eq(state.winners, [1], "Spieler 1 gewinnt")


func test_final_tie_shared() -> void:
	var engine := _play_round_29_33([75, 71])
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spielende")
	assert_eq(state.players[0].total_score, 104, "Spieler 0")
	assert_eq(state.players[1].total_score, 104, "Spieler 1")
	assert_eq(state.winners, [0, 1], "geteilter Sieg")


func test_final_tie_fewest_round_points() -> void:
	var config := RuleConfig.new()
	config.final_tiebreaker = "fewest_round_points"
	var engine := _play_round_29_33([75, 71], config)
	var state := engine.state
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spielende")
	assert_eq(state.players[0].total_score, state.players[1].total_score, "Gleichstand")
	assert_eq(state.round_result["round_points"], [29, 33], "Rundenpunkte")
	assert_eq(state.winners, [0], "weniger Rundenpunkte gewinnt")


func test_final_tie_one_more_round() -> void:
	var config := RuleConfig.new()
	config.final_tiebreaker = "one_more_round"
	var engine := _play_round_29_33([75, 71], config)
	var state := engine.state
	assert_eq(state.players[0].total_score, 104, "Spieler 0")
	assert_eq(state.players[1].total_score, 104, "Spieler 1")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Gleichstand: weiter spielen")
	assert_eq(state.winners.size(), 0, "noch kein Gewinner")
	assert_false(Helpers.event_types(state).has("GAME_OVER"), "kein GAME_OVER")
	assert_true(engine.start_next_round(), "weitere Runde startet")
	assert_eq(state.round_number, 2, "Runde 2")


func test_final_one_more_round_ends_on_clear_winner() -> void:
	var config := RuleConfig.new()
	config.final_tiebreaker = "one_more_round"
	var engine := _play_round_29_33([75, 70], config)
	var state := engine.state
	assert_eq(state.players[0].total_score, 104, "Spieler 0")
	assert_eq(state.players[1].total_score, 103, "Spieler 1")
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "klarer Sieger beendet das Spiel")
	assert_eq(state.winners, [1], "Spieler 1 gewinnt")


func test_doubling_pushes_trigger_player_over_threshold_and_they_lose() -> void:
	# Spieler 0 loest aus: Rohsumme 16, verdoppelt auf 32 (Spieler 1 hat 8 <= 16).
	# Spieler 1: Rohsumme 8. Vorher: 70 / 80 -> danach 102 / 88 -> Spieler 1 gewinnt.
	var engine := Helpers.make_engine(2, 6)
	var p0_grid := Helpers.columns([[1, 1, null], [1, 1, 2], [1, 1, 2], [1, 1, 2]], 2)
	var p1_grid := Helpers.columns([[1, 1, 0], [1, 1, 0], [1, 1, 0], [1, 1, 0]])
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [0, 9], [9], 0)
	var state := engine.state
	state.players[0].total_score = 70
	state.players[1].total_score = 80
	assert_true(engine.draw_from_stock(), "Spieler 0 zieht 9")
	assert_true(engine.discard_drawn(), "Spieler 0 wirft 9 ab")
	assert_true(engine.reveal_after_discard(0, 2), "Spieler 0 deckt die letzte Karte (2) auf")
	assert_eq(state.phase, GameState.Phase.LAST_TURN, "Schlussphase")
	assert_true(engine.draw_from_stock(), "Spieler 1 zieht 0")
	assert_eq((state.pending["card"] as Card).value, 0, "gezogene Karte 0")
	assert_true(engine.swap_with(0, 2), "Spieler 1 tauscht 0 gegen 0")
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "Spielende durch Verdopplung")
	var result := state.round_result
	assert_eq(result["raw_sums"], [16, 8], "Rohsummen")
	assert_eq(result["doubled"], [true, false], "Ausloeser verdoppelt")
	assert_eq(result["round_points"], [32, 8], "Rundenpunkte")
	assert_eq(result["totals_after"], [102, 88], "Gesamtstaende")
	assert_eq(state.winners, [1], "Spieler 1 gewinnt, obwohl Spieler 0 die 100 erreicht")
	assert_false(engine.start_next_round(), "Spiel ist vorbei")


func test_custom_threshold() -> void:
	var config := RuleConfig.new()
	config.game_end_threshold = 50
	var engine := _play_round_29_33([30, 20], config)
	var state := engine.state
	assert_eq(state.players[0].total_score, 59, "Spieler 0 ueber 50")
	assert_eq(state.players[1].total_score, 53, "Spieler 1 ueber 50")
	assert_eq(state.phase, GameState.Phase.GAME_OVER, "eigene Schwelle greift")
	assert_eq(state.winners, [1], "niedrigere Summe gewinnt")


func test_round_history_accumulates_totals() -> void:
	var engine := _play_round_29_33([10, 5])
	var state := engine.state
	assert_eq(state.round_history.size(), 1, "ein Eintrag nach Runde 1")
	assert_true(engine.start_next_round(), "Runde 2")
	# Runde 2 mit festen Ergebnissen beenden: Spieler 0 (Ausloeser) 29, Spieler 1 33.
	var p0_grid := Helpers.columns([[1, 1, null], [4, 1, 2], [3, 4, 1], [4, 1, 2]])
	var p1_grid := Helpers.columns([[2, 3, 4], [1, 4, 1], [2, 4, 2], [3, 4, 3]])
	# Vor dem Aufdecken Zustand der neuen Runde ersetzen (nur fuer diesen Test).
	Helpers.rig_turn(engine, [p0_grid, p1_grid], [4, 9], [9], 0)
	state.round_number = 2
	engine.draw_from_stock()
	engine.discard_drawn()
	assert_true(engine.reveal_after_discard(0, 2), "Ausloeser Runde 2")
	assert_true(engine.draw_from_stock(), "Spieler 1 zieht 4")
	assert_true(engine.swap_with(1, 1), "Spieler 1 tauscht")
	assert_eq(state.phase, GameState.Phase.ROUND_END, "Runde 2 endet")
	assert_eq(state.round_history.size(), 2, "zwei Eintraege")
	assert_eq(state.round_result["round_number"], 2, "Rundennummer im Ergebnis")
	assert_eq(state.round_result["totals_before"], [39, 38], "Staende vor Runde 2")
	assert_eq(state.round_result["totals_after"], [68, 71], "Staende nach Runde 2")
	assert_eq(state.players[0].total_score, 68, "Spieler 0 gesamt")
	assert_eq(state.players[1].total_score, 71, "Spieler 1 gesamt")
	assert_eq(state.round_history[0]["round_points"], [29, 33], "Historieneintrag Runde 1")
