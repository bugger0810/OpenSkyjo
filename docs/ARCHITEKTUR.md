# Architektur

## Ziele

- Ein Codestand fuer **Web (HTML5)**, **PC (Windows, spaeter Linux/macOS)** und
  **Smartphone (Android, spaeter iOS)**.
- Regeln deterministisch und testbar, getrennt von der Darstellung.
- Bots austauschbar, ohne die Spiellogik zu aendern.
- Spaeter Mehrspieler moeglich, ohne die Core-Logik neu zu schreiben.

## Schichten

```
scenes/ + scripts/ui/      Darstellung, Eingabe, Animationen, Szenenwechsel
		|
		v   liest Zustand, ruft Aktionen auf
scripts/ai/                Bot-Entscheidungen (nutzen nur die Core-API)
		|
		v
scripts/core/              Reine Spiellogik: Deck, Runde, Partie, Wertung
		|
scripts/rules/             RuleConfig (Varianten, Schwellen, Groessen)
```

Regeln fuer die Schichtung:

- `scripts/core/` erbt von `RefCounted`/`Resource`, nicht von `Node`. Kein
  `get_tree()`, keine Signale an UI, kein `randi()` ohne eigenen RNG.
- Der Zustand ist ein serialisierbarer Snapshot (`Dictionary`/`Resource`).
  Die UI liest ihn und zeichnet neu. So sind Replays und Netzwerk spaeter leicht.
- Aktionen sind explizit: `start_round()`, `draw_from_stock(player)`,
  `take_discard(player)`, `swap_with_hand_card(player, index)`,
  `discard_drawn(player)`, `reveal_hand_card(player, index)`, ...
  Die Core-Schicht prueft jede Aktion und gibt `false`/Fehlercode bei ungueltigem Zug.
- Zufall: `RandomNumberGenerator` wird von aussen injiziert (Seed). Gleich
  verteilte Tests und reproduzierbare Partien.

## Geplante Kerntypen

| Datei | Aufgabe |
|---|---|
| `scripts/rules/rule_config.gd` | `RuleConfig`: Schwellen, Auslagegroesse, Varianten |
| `scripts/core/card.gd` | Karte (`id`, `value`, `face_up`) |
| `scripts/core/deck_builder.gd` | 150-Karten-Deck erzeugen und mischen |
| `scripts/core/player_state.gd` | Sitzplatz, Name, Auslage als `Array` von Karten, `is_bot`, Gesamtstand |
| `scripts/core/game_state.gd` | Phase (`SETUP`, `TURN`, `LAST_TURN`, `ROUND_END`, `GAME_OVER`), wer dran ist, Stapel, Ausloeser |
| `scripts/core/rules_engine.gd` | Zugvalidierung, Tausch, Abwerfen, Drilling-Pruefung, Rundenende |
| `scripts/core/scoring.gd` | Rundensummen, Ausloeser-Verdopplung, Gesamtstand, Sieger |
| `scripts/ai/bot.gd` | Basis-Interface `choose_action(state) -> Action` |
| `scripts/ai/bot_*` | Einfacher, mittlerer, starker Bot |

## UI-Szenen

| Szene | Inhalt | Stand |
|---|---|---|
| `scenes/main.tscn` | Startmenue: Spiel starten, Beenden | vorhanden |
| `scenes/setup.tscn` | Name, Spielerzahl 2-4, Bot-Stufe (Einfach) | vorhanden |
| `scenes/card.tscn` | Karten-Baustein (Wert, verdeckt/offen, waehlbar, ausgewaehlt) | vorhanden |
| `scenes/game.tscn` | Spieltisch: eigene Auslage unten, 1-3 Gegner im Kreis (oben/links/rechts gedreht) mit Namensschildern, Stapel in der Mitte (Ziehstapel als Kartenrueckseite), Gegnerfokus (`FocusLayer`), HUD-Leiste unten (`StatusBar`), Bot-Timer, eingebettetes Rundenergebnis | vorhanden |
| `scenes/round_result.tscn` | Overlay fuer Rundenergebnis und Spielende (Summe, Verdopplung, Gesamt, Sieger, Naechste Runde / Revanche) | vorhanden |
| `scenes/rules_screen.tscn` | Regeltext aus `docs/REGELN.md` (kurz, in-app) | geplant |

Szenen-Aufbau (M2):

- `card.tscn` + `scripts/ui/card_view.gd`: eigene Karte mit Face/Back/Marker.
- `game.tscn` + `scripts/ui/game.gd`: alle Knoten stehen in der Szene (`Board` mit `PlayerField`, `PlayerBadge`, `OpponentFrame0..2`, `OpponentBadge0..2` (aufrechte Schilder), `Opponent0..2`, `PlayerArea`/`PlayerGrid` mit 12 Slots, `Piles` mit `StockCard`/`DiscardCard`/`DrawnBox`/`DrawnCard`, `ThrowButton`; `FocusLayer` mit `FocusDim`, `FocusView` (`FocusBg`, `FocusHeader` mit `FocusName` und `FocusClose`, `FocusGrid` mit 12 `CardView`s); `StatusBar`/`StatusBarRow` mit `ScoreLeft`, `CenterInfo` (`RoundLabel`, `TurnLabel`), `ScoreRight` und `MenuButton`, `Score0..3` mit `Avatar` (`AvatarIcon`) und `Info` (Name, Punkte); RoundResult-Instanz, BotTimer). Das Script setzt Lage/Drehung/Groessen nach Seitenverhaeltnis, fuellt alles aus `RulesEngine.state`, steuert Klick, Drag and Drop (Geisterkarte, Zielhervorhebung) und den Gegnerfokus (Oeffnen/Schliessen per Tween, nur ansehen).
- `scripts/ai/simple_bot.gd` (`SimpleBot`): Stufe "Einfach". Nimmt eine Ablagekarte bis 4 (oder <= 0) und tauscht die schlechteste offene Karte; sonst ziehen, bei besserem Wert tauschen, sonst abwerfen und zufaellig eine verdeckte Karte aufdecken.
- `scripts/core/game_session.gd` (`GameSession`): statische Klasse, die Engine und Spielerliste zwischen Menue, Setup und Spiel haelt (kein Autoload).
- `scripts/tools/build_scenes.gd`: einmaliger Generator, mit dem setup/game/round_result erzeugt wurden. Danach sind die `.tscn`-Dateien die Quelle und werden im Editor gepflegt.

## Anzeige und Skalierung

Projekteinstellungen (`project.godot`):

| Einstellung | Wert |
|---|---|
| Viewport | 720x720 (quadratische Basis) |
| Fenster-Override (Desktop-Start) | 1280x720, Windowed, resizable |
| Stretch | `canvas_items`, `expand`, `fractional` |
| Handheld Orientation | Portrait |
| Renderer | GL Compatibility (Desktop, Mobile, Web) |
| Web Canvas Resize Policy | Adaptive (Web-Export-Preset, `export_presets.cfg`) |
| HiDPI | `display/window/dpi/allow_hidpi=true` |

Die Basis ist quadratisch und begrenzt nicht die Renderaufloesung. Mit
`expand` waechst die Canvas in der laengeren Achse auf das echte
Seitenverhaeltnis (16:9 -> 1280x720, 21:9 -> 1680x720, 4:3 -> 960x720,
9:16 -> 720x1280, 9:20 -> 720x1600). `fractional` skaliert frei zwischen
den Basisschritten. Es entstehen keine Balken und keine Verzerrung.

UI-Bausteine:

- `scripts/ui/responsive.gd` (`Responsive`): reine Funktionen fuer
  Canvas-Groesse, Hochkant/Quer (`size.y > size.x`), Titelgroesse,
  Seitenabstand, Blockabstand und Safe-Area-Raender. Keine UI-Knoten,
  keine Plattformabfragen.
- `scripts/ui/safe_area.gd` (`SafeArea`): MarginContainer, der
  `DisplayServer.get_display_safe_area()` in Canvas-Pixel umrechnet und
  als Rand setzt (Notch, Rundecken, Status-/Gestenleiste). Auf Desktop
  und Web normalerweise 0.
- `assets/theme/game_theme.tres`: Farben, Schriftgroessen und Knopf-Stile
  (Touch-Flaeche mindestens 64 px), Schriften `Fredoka` (UI) und `Titan One`
  (Titel) aus `assets/fonts/`, Typ-Variante `BoldLabel` fuer fette Labels.
- `assets/theme/table_bg.jpg`: eigener Tischhintergrund (Filz, Licht,
  Vignette), in jeder Szene als `Felt` im `Background`-ColorRect.
- `scripts/ui/card_fan.gd`: Deko-Kartenfaecher im Hauptmenue, rein gezeichnet
  aus den vorhandenen Karten-Texturen.

Regeln fuer alle Szenen:

- Szenen sind echte `.tscn`-Dateien mit Knoten, Layout und Theme im
  Szenenbaum, damit sie im Editor sichtbar und aenderbar sind. Das Script
  ergaenzt nur Verhalten und dynamische Inhalte.
- Nur Control-Nodes mit Ankern und Containern, keine festen Pixelpositionen
  fuer 16:9.
- Anordnung immer anhand des tatsaechlichen Seitenverhaeltnisses der
  Flaeche umschalten (z. B. `vertical` am BoxContainer), niemals anhand
  von `OS.get_name()`.
- Gemeinsame Szene und gemeinsame Spiellogik fuer alle Plattformen.
- Jede Szene liegt innerhalb von `SafeArea` -> `MarginContainer`.
- Keine schwarzen Balken: Hintergrund fuellt die Canvas komplett.

Layout-Konzept Spieltisch (Konzept `docs/Spielfeld_Handoff.zip`):

- Face-to-Face-Tisch: eigene Auslage unten, Gegnerfelder je Sitzplatz
  gedreht (oben 180, links +90, rechts -90), Stapel in der Tischmitte.
- Eine HUD-Leiste ganz unten (Punkte links/rechts, Runde/Zug mittig, Menue).
- Gegnerfokus als reine Lesehilfe: Klick auf ein Gegnerfeld zeigt die
  Auslage gross und aufrecht in der Tischmitte; HUD bleibt sichtbar, der
  Spielzustand aendert sich nicht, verdeckte Karten bleiben verdeckt.
- 1vs1 quer auf breiten Flaechen (`Breite >= Hoehe * 1.35`): eigene Auslage
  gross links, Gegnerfeld gross rechts (um -90 Grad gedreht), Stapel mittig
  zwischen beiden. Hochkant und schmale Querflaechen: Gegner oben, eigene
  Auslage unten, beide gleich gross.
- Hochkant: kleinere Schriften und Felder; die Aufteilung folgt weiterhin
  nur `Responsive` (Seitenverhaeltnis), nicht der Plattform.
- Bedienung: Tap/Klick und Drag and Drop; Tastatur optional (Zahlen 1-12,
  Enter, Esc schliesst den Fokus).
- Zustaende nie nur ueber Farbe unterscheiden; immer auch Text/Form.

## Datenfluss eines Zuges

1. UI fragt `rules_engine.get_legal_actions(player)` und zeigt sie an.
2. Spieler tippt; UI ruft die passende Core-Aktion auf.
3. Core aktualisiert `GameState` und liefert ein Ergebnis (z. B. Liste der
   Ereignisse: `CARD_DRAWN`, `CARD_SWAPPED`, `COLUMN_CLEARED`, `ROUND_TRIGGERED`).
4. UI spielt Animationen fuer die Ereignisse, dann Bot-Zug oder Rundenergebnis.
5. Nach Rundenende: `scoring.score_round()` -> `round_result`, spaeter `game_over`.

Ein Ereignisprotokoll (`Array[Dictionary]`) macht Animationen einfach und
erlaubt spaeter Replays.

## Plattformen

| Ziel | Weg | Stand |
|---|---|---|
| Web | Godot Web-Export (GL Compatibility) | Preset `export_presets.cfg` vorhanden (Canvas Resize Adaptive); Exportvorlagen fehlen lokal |
| PC (Windows) | Godot Windows-Export | Export-Preset in M5 |
| Android | Godot Android-Export (Portrait) | in M5, nach Web/PC |
| iOS | Godot iOS-Export (braucht macOS + Xcode) | optional, spaeter |

Hinweise:

- Web: Thread-Support und SharedArrayBuffer vermeiden. Alles laeuft im
  Hauptthread, Assets klein halten.
- Kein `FileAccess` auf Nutzerdateien; Speicherung ueber `user://` oder
  `ConfigFile` (Einstellungen, Statistik).
- Audio: wenige kleine OGG/MP3-Dateien, damit der Web-Build klein bleibt.

## Tests

- `scripts/tests/run_tests.gd`: Headless-Runner ohne Addon. Testdateien
  `test_*.gd` erben von `test_case.gd`. Dazu `test_responsive.gd` fuer
  Layout- und Safe-Area-Mathematik.
- `scripts/tests/run_ui_layout_checks.gd`: laedt das Hauptmenue headless in
  16:9, 21:9, 4:3, 9:16, 9:20 und Quadrat, prueft Canvas-Groesse,
  Anordnung, Knopfgroesse, Ueberlappung und dynamisches Umschalten.
- `scripts/tools/capture_layout.gd`: erstellt Screenshots des Hauptmenues
  in den genannten Formaten zur Sichtpruefung (nur mit Fenster).
- Pflicht-Tests in M1: Deckverteilung (150 Karten, Zaehlung), Mischen mit Seed
  deterministisch, Zugregeln (alle Verbote aus `REGELN.md`), Drilling-Pflicht
  inkl. negativer/Null-Drilling, Drilling beim Schlussaufdecken, Ausloeser-
  Verdopplung (alle Beispiele aus der Recherche), Spielende bei 100,
  Gleichstand, leerer Nachziehstapel.
- Bot-Simulation: viele Partien headless mit festen Seeds, um Abstuerze und
  Regelverletzungen zu finden.
