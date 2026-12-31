class_name Scoring
extends RefCounted
## Wertung nach docs/REGELN.md, Abschnitt 6 und 7.


## Summe der noch vorhandenen Karten eines Spielers (offen und verdeckt,
## abgeraeumte Spalten zaehlen nicht).
static func raw_sum(player: PlayerState) -> int:
	return player.raw_sum()


## Rundensummen inklusive Ausloeser-Verdopplung.
## raw_sums: Array[int] je Sitzplatz. trigger: Index des Ausloesers.
## Rueckgabe: {"points": Array[int], "doubled": Array[bool]}
static func score_round(raw_sums: Array, trigger: int, config: RuleConfig) -> Dictionary:
	var points: Array[int] = []
	var doubled: Array[bool] = []
	for i in raw_sums.size():
		var value := int(raw_sums[i])
		var is_doubled := false
		if config.double_trigger_player and i == trigger and value > 0:
			for j in raw_sums.size():
				if j != trigger and int(raw_sums[j]) <= value:
					is_doubled = true
					break
		points.append(value * 2 if is_doubled else value)
		doubled.append(is_doubled)
	return {"points": points, "doubled": doubled}


## Gewinner-Indizes: niedrigste Gesamtsumme. Gleichstand je nach Regel:
## "shared" (alle mit niedrigster Summe), "fewest_round_points"
## (zusaetzlich niedrigste letzte Rundensumme), "one_more_round" wie "shared"
## (die Engine spielt dann eine weitere Runde).
static func find_winners(totals: Array, round_points: Array, final_tiebreaker: String) -> Array[int]:
	var lowest := 2147483647
	for total in totals:
		lowest = mini(lowest, int(total))
	var candidates: Array[int] = []
	for i in totals.size():
		if int(totals[i]) == lowest:
			candidates.append(i)
	if final_tiebreaker == "fewest_round_points" and candidates.size() > 1:
		var best_points := 2147483647
		for i in candidates:
			best_points = mini(best_points, int(round_points[i]))
		var filtered: Array[int] = []
		for i in candidates:
			if int(round_points[i]) == best_points:
				filtered.append(i)
		return filtered
	return candidates


static func game_is_over(totals: Array, threshold: int) -> bool:
	for total in totals:
		if int(total) >= threshold:
			return true
	return false
