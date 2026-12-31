# Roadmap

Ziel: ein vollstaendiges Skyjo-Spiel fuer PC, Web und Smartphone. Zuerst
Singleplayer gegen Bots.

## M0 – Projektinitialisierung (fertig)

- [x] Godot-4.8-Projekt, GL Compatibility, 1280x720 `canvas_items` + `expand`
- [x] Ordnergrundgeruest, Startmenue-Platzhalter
- [x] Headless-Testrunner + Smoke-Test
- [x] Doku: Recherche, Regeln, Architektur, Roadmap, Assets, Entscheidungen, AGENTS

## M1 – Spiellogik (Core) (fertig)

- [x] `RuleConfig`, `Card`, Deckbau (150 Karten), Mischen mit Seed
- [x] `GameState` + Phasen (SETUP, TURN, LAST_TURN, ROUND_END, GAME_OVER)
- [x] Zugengine: Ziehen, Nehmen vom Ablagestapel, Tauschen, Abwerfen + Aufdecken
- [x] Drilling-Pruefung inkl. Pflicht, Ablagereihenfolge, Schlussaufdecken
- [x] Rundenende mit letztem Zug fuer alle anderen
- [x] Wertung inkl. Ausloeser-Verdopplung, Gesamtsumme, Spielende bei 100
- [x] Sonderfaelle: leerer Nachziehstapel, Gleichstaende
- [x] Vollstaendige Regel-Tests, alle gruen (67 Tests, inkl. Zufallssimulation ganzer Partien)
- [x] Ereignisprotokoll fuer UI/Animationen

## M2 – Spielbar gegen einfachen Bot (UI) (Kern fertig)

- [x] Startmenue, Spieler-Setup (Name, Spieleranzahl 2–4, Bot-Stufe)
- [x] Spieltisch: eigene Auslage 4x3, Gegner, Stapel, Zugfuehrung
- [x] Startaufdecken (2 Karten waehlen)
- [x] Alle Zugschritte mit klarer Fuehrung und Hinweis bei ungueltigem Zug
- [x] Einfacher Bot (Heuristik), Zug-Pause fuer Lesbarkeit
- [x] Rundenergebnis mit Aufschluesselung, Gesamtstand, naechste Runde
- [x] Spielende, Sieger, Revanche
- [x] Responsive Layout fuer Handy hochkant und PC quer
- [ ] Regel-Ansicht in der App
- [ ] Einstellungen (Sound, Tempo)

## M3 – Bot-Feinschliff und Spielgefuehl

- [ ] Mittlerer/starker Bot mit Karten zaehlen und Risikoabwaegung
- [ ] Bot-Schwierigkeit im Menue
- [ ] Animationen (Karten aufdecken, tauschen, Spalte abraeumen)
- [ ] Karten-Grafiken (eigene SVGs), Sounds (freie Lizenzen)
- [ ] Speichern eines laufenden Spiels (`user://`)
- [ ] Statistik (Partien, Siege, beste Runde)

## M4 – Politur und Inhalte

- [ ] Regelvarianten (z. B. 3x3, Rundengrenze, Verdopplung aus)
- [ ] Barrierefreiheit: Kontraste, grosse Ziele, Tastatur, Farbe+Text
- [ ] Tutorial/Hilfe fuer den ersten Start
- [ ] Ladezeiten und Paketgroesse fuer Web optimieren

## M5 – Export und Veroeffentlichung

- [ ] Web-Build, Test in Chrome/Firefox/Safari (auch mobil)
- [ ] Windows-Build (PC), Icon, Version
- [ ] Android-Build (Portrait), Test auf Geraet
- [ ] Optional: iOS-Build, Linux/macOS, PWA-Manifest fuer Web
- [ ] Lizenzen/Impressum-Seite in der App
- [ ] Release-Checkliste

## Spaeter (nicht jetzt)

- Mehrspieler online (braucht Server oder Peer-to-Peer; Architektur vorbereitet)
- Weitere Editionen/Varianten mit Aktionskarten als eigener Modus
