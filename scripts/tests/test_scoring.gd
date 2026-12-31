extends "res://scripts/tests/test_case.gd"
## Wertung: Rundensummen, Ausloeser-Verdopplung, Spielende, Gewinner.
const Helpers := preload("res://scripts/tests/helpers.gd")


func test_raw_sum_counts_hidden_negative_and_ignores_cleared_columns() -> void:
	var engine := Helpers.make_engine(2, 1)
	# Spalte 0 abgeraeumt (zaehlt nicht), Spalte 1: 1,-2,verdeckt(5), Spalte 2: 0,3,4, Spalte 3: 3,4,1
	var grid := Helpers.columns([[], [1, -2, null], [0, 3, 4], [3, 4, 1]])
	Helpers.rig_turn(engine, [grid, Helpers.face_up_no_triple()], [8], [9], 0)
	var player: PlayerState = engine.state.players[0]
	# 1 - 2 + 5 + 0 + 3 + 4 + 3 + 4 + 1 = 19
	assert_eq(player.raw_sum(), 19, "Summe inkl. verdeckter und negativer Karten")
	assert_eq(Scoring.raw_sum(player), 19, "Scoring.raw_sum")


func test_trigger_not_doubled_when_alone_lowest() -> void:
	var config := RuleConfig.new()
	var result := Scoring.score_round([4, 9, 14], 0, config)
	assert_eq(result["points"], [4, 9, 14], "Punkte")
	assert_eq(result["doubled"], [false, false, false], "keine Verdopplung")


func test_trigger_doubled_on_tie_with_opponent() -> void:
	var config := RuleConfig.new()
	var result := Scoring.score_round([8, 8, 19], 0, config)
	assert_eq(result["points"], [16, 8, 19], "Punkte")
	assert_eq(result["doubled"], [true, false, false], "Verdopplung bei Gleichstand")


func test_trigger_doubled_when_opponent_lower() -> void:
	var config := RuleConfig.new()
	var result := Scoring.score_round([12, 6, 21], 0, config)
	assert_eq(result["points"], [24, 6, 21], "Punkte")
	assert_eq(result["doubled"], [true, false, false], "Verdopplung")


func test_zero_and_negative_trigger_sum_not_doubled() -> void:
	var config := RuleConfig.new()
	var zero := Scoring.score_round([0, -3, 10], 0, config)
	assert_eq(zero["points"], [0, -3, 10], "Null nicht verdoppelt")
	assert_eq(zero["doubled"], [false, false, false], "Null: keine Verdopplung")
	var negative := Scoring.score_round([-2, -4, 16], 0, config)
	assert_eq(negative["points"], [-2, -4, 16], "Negativ nicht verdoppelt")
	assert_eq(negative["doubled"], [false, false, false], "Negativ: keine Verdopplung")
	var zero_tie := Scoring.score_round([0, 0], 0, config)
	assert_eq(zero_tie["points"], [0, 0], "Null mit Gleichstand nicht verdoppelt")


func test_non_trigger_players_are_never_doubled() -> void:
	var config := RuleConfig.new()
	# Ausloeser ist Spieler 1 (Summe 5); niemand hat <= 5 -> keine Verdopplung.
	var result := Scoring.score_round([10, 5, 12], 1, config)
	assert_eq(result["points"], [10, 5, 12], "Punkte")
	assert_eq(result["doubled"], [false, false, false], "keine Verdopplung")
	# Ausloeser ist Spieler 0 (Summe 10); Spieler 1 hat 5 -> Verdopplung nur fuer 0.
	var result_b := Scoring.score_round([10, 5, 12], 0, config)
	assert_eq(result_b["points"], [20, 5, 12], "nur der Ausloeser wird verdoppelt")
	assert_eq(result_b["doubled"], [true, false, false], "Verdopplung nur Ausloeser")


func test_doubling_with_four_players() -> void:
	var config := RuleConfig.new()
	var result := Scoring.score_round([6, 8, 6, 9], 0, config)
	assert_eq(result["points"], [12, 8, 6, 9], "Punkte")
	assert_eq(result["doubled"], [true, false, false, false], "ein Gegner mit 6 genuegt")


func test_doubling_can_be_disabled() -> void:
	var config := RuleConfig.new()
	config.double_trigger_player = false
	var result := Scoring.score_round([8, 8, 19], 0, config)
	assert_eq(result["points"], [8, 8, 19], "Punkte ohne Verdopplung")
	assert_eq(result["doubled"], [false, false, false], "keine Verdopplung")


func test_game_is_over_at_threshold() -> void:
	assert_false(Scoring.game_is_over([99, 50], 100), "99 reicht nicht")
	assert_true(Scoring.game_is_over([100, 0], 100), "genau 100 beendet")
	assert_true(Scoring.game_is_over([101, -5], 100), "ueber 100 beendet")
	assert_false(Scoring.game_is_over([-10, 0], 100), "negative Summen beenden nicht")
	assert_true(Scoring.game_is_over([50, 20], 50), "eigene Schwelle")


func test_find_winners() -> void:
	assert_eq(Scoring.find_winners([40, 30, 50], [10, 8, 12], "shared"), [1], "klarer Sieger")
	assert_eq(Scoring.find_winners([40, 30, 30], [10, 8, 12], "shared"), [1, 2], "geteilter Sieg")
	assert_eq(Scoring.find_winners([40, 30, 30], [10, 12, 8], "fewest_round_points"), [2], "weniger Rundenpunkte gewinnt")
	assert_eq(Scoring.find_winners([40, 30, 30], [10, 8, 8], "fewest_round_points"), [1, 2], "bleibt Gleichstand")
	assert_eq(Scoring.find_winners([40, 30, 30], [10, 8, 12], "one_more_round"), [1, 2], "one_more_round wie shared")
