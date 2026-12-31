class_name GameSession
extends RefCounted
## Haelt die laufende Partie zwischen den Szenen (Menue -> Setup -> Spiel -> Ergebnis).
## Reine statische Klasse, kein Autoload: funktioniert auch in Headless-Checks.

static var engine: RulesEngine = null
static var player_infos: Array = []
static var bot_level: String = "easy"


static func start_new_game(infos: Array, level: String = "easy") -> void:
	player_infos = infos.duplicate(true)
	bot_level = level
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	engine = RulesEngine.new(RuleConfig.new(), rng)
	engine.start_game(player_infos)


static func next_round() -> bool:
	if engine == null:
		return false
	return engine.start_next_round()


## Startet eine Revanche mit denselben Spielern und Einstellungen.
static func restart() -> void:
	start_new_game(player_infos, bot_level)


static func reset() -> void:
	engine = null
	player_infos = []
