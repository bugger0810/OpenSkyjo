class_name GameState
extends RefCounted
## Gesamter Zustand einer Partie. Wird nur von RulesEngine veraendert.

enum Phase { SETUP, TURN, LAST_TURN, ROUND_END, GAME_OVER }

var config: RuleConfig
var rng: RandomNumberGenerator
var players: Array[PlayerState] = []
## Nachziehstapel: letztes Element ist die obere Karte.
var stock: Array[Card] = []
## Ablagestapel: letztes Element ist die obere Karte.
var discard: Array[Card] = []
var phase: Phase = Phase.SETUP
var current_player: int = 0
var round_starter: int = -1
## Spieler, der die laufende Runde ausgeloest hat (-1 = noch keiner).
var trigger_player: int = -1
var round_number: int = 0
## Anzahl bereits aufgedeckter Startkarten je Spieler (Phase SETUP).
var reveal_counts: Array[int] = []
## Offene Zwischenentscheidung des aktuellen Spielers:
## {} | {"type": "drawn", "card": Card} | {"type": "discard_taken", "card": Card} | {"type": "reveal"}
var pending: Dictionary = {}
## Protokoll fuer UI/Animationen (kuenftig auch Replays).
var events: Array[Dictionary] = []
## Ergebnis der zuletzt gewerteten Runde (leer, solange die Runde laeuft).
var round_result: Dictionary = {}
var round_history: Array[Dictionary] = []
## Gewinner-Indizes nach GAME_OVER.
var winners: Array[int] = []


func is_active_turn() -> bool:
	return phase == Phase.TURN or phase == Phase.LAST_TURN


func clear_events() -> void:
	events.clear()
