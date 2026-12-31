extends "res://scripts/tests/test_case.gd"
## Deck: 150 Karten, offizielle Verteilung, Mischen mit Seed.


func test_deck_has_official_distribution() -> void:
	var deck := DeckBuilder.build_deck()
	assert_eq(deck.size(), 150, "Kartenanzahl")
	var counts := {}
	var ids := {}
	var total := 0
	for card in deck:
		counts[card.value] = int(counts.get(card.value, 0)) + 1
		ids[card.id] = true
		total += card.value
		assert_false(card.face_up, "Karte startet verdeckt")
	assert_eq(counts.get(-2, 0), 5, "Anzahl -2")
	assert_eq(counts.get(-1, 0), 10, "Anzahl -1")
	assert_eq(counts.get(0, 0), 15, "Anzahl 0")
	for value in range(1, 13):
		assert_eq(counts.get(value, 0), 10, "Anzahl %d" % value)
	assert_eq(counts.size(), 15, "verschiedene Werte")
	assert_eq(total, 760, "Gesamtsumme aller Werte")
	assert_eq(ids.size(), 150, "eindeutige IDs")
	assert_eq(DeckBuilder.total_cards(), 150, "total_cards")


func test_shuffle_is_deterministic_with_seed() -> void:
	var deck := DeckBuilder.build_deck()
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 99
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 99
	var a := DeckBuilder.shuffle(deck, rng_a)
	var b := DeckBuilder.shuffle(deck, rng_b)
	assert_eq(a.size(), 150, "Groesse")
	for i in a.size():
		assert_eq(a[i].id, b[i].id, "gleiche Reihenfolge bei gleichem Seed an Position %d" % i)
	var changed := false
	for i in a.size():
		if a[i].id != i:
			changed = true
			break
	assert_true(changed, "Mischen aendert die Reihenfolge")
	# Originaldeck bleibt unveraendert, nichts verloren, nichts doppelt.
	assert_eq(deck[0].id, 0, "Originaldeck unveraendert")
	var seen := {}
	for card in a:
		seen[card.id] = true
	assert_eq(seen.size(), 150, "alle Karten nach dem Mischen vorhanden")


func test_different_seeds_give_different_order() -> void:
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 1
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 2
	var a := DeckBuilder.shuffle(DeckBuilder.build_deck(), rng_a)
	var b := DeckBuilder.shuffle(DeckBuilder.build_deck(), rng_b)
	var same := true
	for i in a.size():
		if a[i].id != b[i].id:
			same = false
			break
	assert_false(same, "verschiedene Seeds ergeben andere Reihenfolge")
