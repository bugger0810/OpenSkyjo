class_name RuleConfig
extends Resource
## Regelkonfiguration. Standardwerte entsprechen dem klassischen Skyjo
## (siehe docs/REGELN.md). Varianten sind reine Konfiguration.

@export var columns: int = 4
@export var rows: int = 3
@export var reveal_at_start: int = 2
@export var starting_points: int = 0
@export var game_end_threshold: int = 100
@export var double_trigger_player: bool = true
## "random" | "lowest_seat"
@export var tie_breaker: String = "random"
## "shared" | "fewest_round_points" | "one_more_round"
@export var final_tiebreaker: String = "shared"


func hand_size() -> int:
	return columns * rows


func validate() -> Array[String]:
	var errors: Array[String] = []
	if columns < 1:
		errors.append("columns muss mindestens 1 sein")
	if rows < 2:
		errors.append("rows muss mindestens 2 sein")
	if reveal_at_start < 0 or reveal_at_start > hand_size():
		errors.append("reveal_at_start muss zwischen 0 und hand_size liegen")
	if game_end_threshold <= 0:
		errors.append("game_end_threshold muss positiv sein")
	if tie_breaker not in ["random", "lowest_seat"]:
		errors.append("tie_breaker unbekannt: " + tie_breaker)
	if final_tiebreaker not in ["shared", "fewest_round_points", "one_more_round"]:
		errors.append("final_tiebreaker unbekannt: " + final_tiebreaker)
	return errors
