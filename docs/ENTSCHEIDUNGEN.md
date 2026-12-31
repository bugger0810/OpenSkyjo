# Entscheidungen (ADR-Kurzprotokoll)

Jeder Eintrag: Datum, Entscheidung, Grund. Aenderungen nur mit neuem Eintrag.

## 2026-12-31 – Engine: Godot 4.8 mit GDScript

- Ein Projekt fuer Web, PC und Smartphone.
- GDScript ist schnell genug fuer ein Kartenspiel und ohne Build-Kette testbar.
- Godot liegt lokal unter `C:/Users/olido/Documents/Godot 4.8`.

## 2026-12-31 – Renderer: GL Compatibility

- Laeuft im Web-Export und auf aelteren Smartphones zuverlaessig.
- 2D-Kartenspiel braucht keine Forward+-Funktionen.

## 2026-12-31 – Auflösung 1280x720, `canvas_items`, `expand`

- Ein Layout fuer quer (PC/Web) und hochkant (Handy, Orientation=Portrait).
- `expand` nutzt zusaetzlichen Platz, statt schwarze Balken zu zeigen.

## 2026-12-31 – Spiellogik getrennt von UI, Zufall injiziert

- Tests laufen headless und deterministisch.
- Bots und spaeterer Mehrspielermodus nutzen dieselbe API.

## 2026-12-31 – Testrunner ohne Addon

- Kein externes Plugin noetig; laeuft mit `--headless --script`.
- Reicht fuer Regel- und Simulationstests.

## 2026-12-31 – Regelfassung laut `docs/REGELN.md`

- Orientiert an der Originalanleitung (4x3 Auslage, 150 Karten,
  Drilling-Pflicht, Ausloeser-Verdopplung, Ende bei 100).
- Offene Faelle sind dort als "Festlegung" markiert und konfigurierbar.

## 2026-12-31 – Frueher Entwurf mit Vite/React verworfen

- Erster Versuch war Web-only (React/TypeScript). Auf Wunsch auf Godot
  umgestellt, Dateien entfernt.

## 2026-12-31 – Anzeige und Skalierung auf quadratische Basis 720x720 umgestellt

Frueherer Stand: Basis 1280x720 (16:9). Neuer Stand in `project.godot`:

| Einstellung | Wert |
|---|---|
| Viewport Width / Height | 720 / 720 (quadratisch) |
| Window Width / Height Override | 1280 / 720 |
| Window Mode | Windowed (`mode=0`) |
| Resizable | `true` |
| Stretch Mode | `canvas_items` |
| Stretch Aspect | `expand` |
| Stretch Scale Mode | `fractional` |
| Handheld Orientation | Portrait (`1`) |
| Renderer | GL Compatibility (Desktop, Mobile, Web) |
| Web Canvas Resize Policy | Adaptive (`html/canvas_resize_policy=2` im Web-Export-Preset) |

Grund:

- Die quadratische Basis skaliert einheitlich fuer Hoch- und Querformat.
  Sie begrenzt nicht die Renderaufloesung: Mit `expand` waechst die Canvas
  in der laengeren Achse (z. B. 9:16 -> 720x1280, 21:9 -> 1680x720), mit
  `fractional` wird auch zwischen den Basisschritten fein skaliert.
- Auf dem Desktop startet das Fenster weiter im Querformat 1280x720. Auf
  Smartphones gilt Hochkant, im Browser passt sich die Canvas an die
  tatsaechliche Fenstergroesse an (Adaptive).
- Die Einstellungsnamen wurden gegen die Engine selbst geprueft
  (`ProjectSettings.get_property_list()` in Godot 4.8.stable); die
  Web-Suche war nicht verfuegbar.

UI-Architektur:

- `scripts/ui/responsive.gd` (`Responsive`): reine Rechenfunktionen fuer
  Canvas-Groesse, Hochkant/Quer-Erkennung, Schriftgroessen, Abstaende und
  Safe-Area-Raender. Keine Plattformabfragen, vollstaendig testbar.
- `scripts/ui/safe_area.gd` (`SafeArea`): MarginContainer um den Inhalt.
  Liest `DisplayServer.get_display_safe_area()` und rechnet die Raender in
  Canvas-Pixel um. Auf Desktop/Web meist 0, auf Geraeten mit Notch oder
  Runden Ecken schuetzt es die Bedienelemente.
- Das Hauptmenue (`scenes/main.tscn`) nutzt nur Control-Nodes, Anker,
  Container und ein eigenes Theme (`assets/theme/game_theme.tres`). Die
  Anordnung (untereinander in Hochkant, nebeneinander in Quer) richtet
  sich nach dem tatsaechlichen Seitenverhaeltnis der Flaeche, nicht nach
  der Plattform.
- Keine festen 16:9-Positionen; Hintergrund und Seiten fuellen die Canvas
  immer komplett (keine schwarzen Balken, keine Verzerrung).
- Touch-Flaeche des Startknopfs mindestens 64x64 Canvas-Pixel.

Folgen:

- Die reine Spiellogik in `scripts/core/` und `scripts/rules/` wurde nicht
  veraendert.
- Gepruefte Seitenverhaeltnisse: 16:9, 21:9, 4:3, 9:16, 9:20, Quadrat und
  dynamisches Umschalten (Headless-Layout-Checks und Screenshots).
- Der Web-Export ist im Preset vorbereitet; ein Exportdatei-Test war nicht
  moeglich, weil die Web-Exportvorlagen lokal fehlen (nur Windows-Vorlage
  installiert).

## 2026-12-31 – Karten werden selbst gestaltet (Front und Ruecken)

- Kartenfronten (Werte -2 bis 12) und Kartenruecken werden **eigene Werke**,
  keine fremden Kartendecks oder Kartenruecken.
- Grund: Skyjo braucht sehr spezifische Karten. 15 Werte in eigener
  Verteilung, grosse und klar lesbare Zahlen (Minus, 0/O, 6/9 unterscheidbar)
  und eigene Zustaende (verdeckt, offen, waehlbar, ausgewaehlt, gesperrt,
  leer). Kein fertiges Deck bringt das mit; Anpassen waere mehr Arbeit als
  ein eigenes Design.
- Umsetzung: als eigene SVG-Dateien in `assets/cards/` bzw. als
  UI-Komponente mit Theme-Farben. Keine eingebrannten Zahlen in PNGs, damit
  die Karten auf jedem Display und in jeder Groesse scharf bleiben.
- Fremde Assets bleiben nur fuer allgemeine Bausteine: Schrift (OFL),
  Icons (ISC/MIT), Sounds (CC0), optional ein Tischhintergrund (CC0).
- Damit entfaellt der Kartenruecken-Kandidat aus der Asset-Recherche.

## 2026-12-31 – Web-Build exportiert und im Browser geprueft

- Die Web-Exportvorlagen wurden ueber die Godot-Exportvorlagenverwaltung
  installiert. Der Web-Export funktioniert jetzt.
  (Der fruehere Eintrag nennt den Stand ohne Web-Vorlagen; der gilt nicht mehr.)
- Export: `godot --headless --path . --export-release "Web" build/web/index.html`.
  Vorher `build/web` anlegen, weil der Exporter den Zielordner nicht selbst erstellt.
- Ergebnis: `build/web` mit `index.html`, `index.js`, `index.wasm` (~32 MB),
  `index.pck` (~32 KB). Im Export steht `canvasResizePolicy: 2` (Adaptive).
- Server: einfacher lokaler Node-Server auf `127.0.0.1:8099` (nur fuer den Test,
  liegt nicht im Projekt).
- Browser-Test (lokaler Browser, WebGL 2, Godot 4.8 Web-Build):
  - 16:9 (1280x720), 21:9 (1680x720), 4:3 (960x720): Canvas passt sich an,
    Menue quer nebeneinander, zentriert, Hintergrund fuellt die Canvas.
  - 9:16 (720x1280), 9:20 (720x1600): Menue hochkant untereinander, zentriert.
  - Dynamisches Aendern 1280x720 -> 1680x720 -> 960x720 -> 720x1280 ->
    720x1600 -> 1280x720 -> 1680x720 ohne Neuladen: Canvas-Groesse folgt dem
    Fenster, Anordnung springt zwischen quer und hochkant um.
  - Keine Fehler im Browser-Log.
- Hinweis: Der Browser war ein Desktop-Browser mit verkleinertem Viewport.
  Echte Geraete mit Notch (Safe Area) wurden nicht getestet.

## 2026-12-31 – M2-Kern: echte Szenen fuer Karte, Setup, Spieltisch und Ergebnis

- Neue echte Szenen: `scenes/card.tscn`, `scenes/setup.tscn`,
  `scenes/game.tscn`, `scenes/round_result.tscn`. Sie wurden einmalig mit
  `scripts/tools/build_scenes.gd` erzeugt (Knoten, Layout, Theme, Instanzen)
  und sind ab jetzt die Quelle; Pflege im Editor.
- `scenes/game.tscn` enthaelt alle Knoten (TopBar, Gegnerfelder, Stapel,
  eigene 12 Karten-Slots, BotTimer, eingebettetes RoundResult). Das Script
  `scripts/ui/game.gd` fuellt sie nur aus dem Engine-Zustand.
- Spieltisch-Layout nur ueber das Seitenverhaeltnis: quer nebeneinander
  (SidePanel links, eigene Auslage rechts), hochkant untereinander.
  Karten sind immer hochkant (Seitenverhaeltnis ca. 1:1,38) und passen sich
  der Breite an; eigene Karten 44-96 px breit, Gegnerkarten 34-46 px.
- Bot-Stufe "Einfach" (`scripts/ai/simple_bot.gd`, `SimpleBot`): einfache
  Heuristik, keine UI-Abhaengigkeit, deterministisch mit uebergebenem RNG.
- `scripts/core/game_session.gd` (`GameSession`): statische Klasse fuer die
  laufende Partie zwischen den Szenen, kein Autoload (laeuft auch in
  Headless-Checks).
- Rundenergebnis und Spielende sind ein Overlay (`round_result.tscn`), das
  in `game.tscn` eingebettet und standardmaessig unsichtbar ist.
- Keine Aenderung an der Spiellogik in `scripts/core/` (nur `game_session.gd`
  ergaenzt) und an `scripts/rules/`.
- Geprueft: 85 Headless-Tests (inkl. Bot-Partien), Layout-Checks fuer alle
  vier Szenen in 16:9, 21:9, 4:3, 9:16, 9:20, Quadrat und dynamischem
  Umschalten, Ablauf-Check Spieltisch (Startkarten, Zuege, Bots, Ergebnis,
  naechste Runde, Spielende, Revanche) sowie Screenshots zur Sichtpruefung.
  Auf echten Mobilgeraeten weiterhin nicht getestet.

## 2026-12-31 – Spieltisch: Sitzordnung im Kreis, Stapel in der Mitte

- `scenes/game.tscn` hat kein SidePanel/PlayArea mehr, sondern einen freien
  `Board`-Bereich. `scripts/ui/game.gd` setzt Lage und Groesse der Bloecke
  nach Seitenverhaeltnis (weiterhin nur ueber `Responsive`).
- Der Ziehstapel ist keine Text-Schaltflaeche mehr, sondern sitzt als Karte
  (`StockCard`, `CardView` mit Rueckseite) links neben der Ablage. Beide
  Stapel bilden eine Gruppe und stehen waagerecht in der Tischmitte, auf
  gleicher Hoehe. `tooltip_text` nennt die Restzahl; eine Zahl auf der Karte
  gibt es nicht mehr.
- Gezogene Karte erscheint als dritter Slot rechts daneben, der Knopf heisst
  kurz "Abwerfen" und steht rechts neben den Stapeln (quer) bzw. darunter
  (hochkant oder wenn quer kein Platz ist).
- Sitzordnung: Mensch unten, aufrecht. 2 Spieler gegenueber (Gegner oben,
  180 Grad gedreht). 3 Spieler: Gegner links (+90 Grad) und rechts
  (-90 Grad). 4 Spieler im Kreis: links, oben, rechts. Die Gegnerfelder
  drehen sich um ihre Mitte und liegen auf Hoehe der Stapelzone.
- Geprueft: 85 Tests, Layout-Checks inkl. neuer Pruefungen fuer Sitzordnung
  (2/3/4 Spieler, quer und hochkant), Stapelmitte, Rueckseite am Ziehstapel
  und Ueberlappungsfreiheit mit gezogener Karte, Ablauf-Check, Screenshots
  in 16:9 und 9:16.

## 2026-12-31 – Drag and Drop, Punkte-Leiste, weniger Text

- **Drag and Drop** (`scripts/ui/game.gd`, `CardView.card_pressed`):
  - Ziehbare Quellen: die gezogene Karte (`DrawnCard`) und die obere
    Ablagekarte (`DiscardCard`).
  - Gezogene Karte auf eine eigene Karte ziehen = tauschen.
    Gezogene Karte auf die Ablage ziehen = abwerfen (danach aufdecken).
    Ablagekarte auf eine eigene Karte ziehen = nehmen und tauschen.
  - Waehrend des Ziehens folgt eine Geisterkarte dem Finger/Mauszeiger,
    die Zielkarte wird gold hervorgehoben. Ein kurzer Tipp (ohne Bewegung)
    wirkt wie bisher als Klick. Der Knopf "Abwerfen" bleibt als Alternative.
  - Punkte, Textanzeigen und Geisterkarte werden bei Rundenende/Revanche
    sauber beendet (`_cancel_drag`).
- **Punkte-Leiste unten** (`StatusBar`, `StatusPlayers`, `Score0..3`):
  RTS-artige Leiste mit einem Abschnitt je Spieler (farbiger Punkt, Name,
  Punktestand). Der aktive Spieler ist gold hervorgehoben. Die Texte am
  Tisch (Spielernamen, "Ziehen", "Ablage", "Gezogen") und die lange
  Hinweiszeile sind entfernt; oben bleiben nur Runde, Zuganzeige und Menue.
- Geprueft: 85 Tests, Layout-Checks (inkl. Leiste unten, 4 Abschnitte,
  Namen/Punkte gegen den Spielstand), Ablauf-Check inkl. Drag-Checks
  (Geist, Hervorhebung, Tausch ueber Ablagekarte), Screenshots in 16:9 und
  9:16 mit gezogener Karte und Drag-Vorschau.

## 2026-12-31 – Spielfeld-Konzept umgesetzt: Face-to-Face, HUD-Leiste, Gegnerfokus

- Grundlage: `docs/Spielfeld_Handoff.zip` (Layout-Skizzen 1vs1 und 4 Spieler,
  `Spielfeld_Layout_und_Gegnerfokus.md`). Zieh- und Ablage bleiben Karten,
  keine Texte.
- **Felder:** jedes Feld ist ein 4x3-Raster im Kartenverhaeltnis 1:1,38.
  Eigene Auslage unten (0 Grad), Gegner je Sitzplatz gedreht (oben 180,
  links +90, rechts -90). Bei 1vs1 sind beide Felder gleich gross und mittig.
  Seitliche Felder ruecken so weit nach unten, dass das Schild oben im
  Tischbereich bleibt. Der eigene Rahmen traegt das Schild "DU" links,
  Gegnerfelder tragen ihr Schild aufrecht ueber dem Feld.
- **HUD-Leiste unten** (`StatusBar`): genau eine Leiste mit DU + BOT 1 links,
  Runde/Zug in der Mitte, BOT 2 + BOT 3 + Menue rechts. Linke und rechte
  Gruppe haben dieselbe Mindestbreite, damit die Mitte exakt mittig bleibt.
  Fuer schmale Flaechen (hochkant oder unter 1000 px Breite) gibt es kleine
  Schriftgroessen; Kuerzel "P" statt "Punkte". Avatare zeichnet
  `scripts/ui/avatar_icon.gd` (`AvatarIcon`, Mensch/Roboter).
- **Gegnerfokus** (`FocusLayer` ueber dem Tisch, unter dem HUD): Klick/Tipp
  auf ein Gegnerfeld oeffnet eine schreibgeschuetzte Kopie der Auslage in
  der Tischmitte, aufrecht, mit Namen und X-Knopf. Oeffnen 0,34 s (Bewegung,
  Drehung, Skalierung), Schliessen 0,28 s, Hintergrund-Dim 0,5; Escape,
  X oder Klick aussen schliesst; waehrend der Animation sind Eingaben
  gesperrt. Verdeckte Karten bleiben verdeckt. Der Kopfbereich ist so hoch
  wie Name + X-Knopf, damit sich beides nicht ueberlappt; bei der Groesse
  werden Tischbereich oberhalb des HUD und Rand beruecksichtigt.
- **Mini-Karten** (200 x 276) sind weiterhin nicht eingebaut; alle Felder
  und der Fokus nutzen die Full-Karten.
- Geprueft: 85 Tests, Layout-Checks (HUD, Schilder, 1vs1-Gleichgroesse,
  Sitzordnung, Fokus mit simuliertem X-Klick) und Ablauf-Check gruen;
  Screenshots 1vs1 quer, 4 Spieler quer und hochkant, Fokus waehrend des
  Oeffnens und offen (Sichtpruefung). Auf echten Geraeten nicht getestet.

## 2026-12-31 – Visuelle Aufwertung (Premium-Tisch-Optik)

- **Hintergrund:** eigener Tischhintergrund `assets/theme/table_bg.jpg`
  (dunkler gruener Filz, warmes Licht in der Mitte, Vignette, goldene
  Innenlinie). Liegt als Kind `Felt` in jeder Szene im `Background`-ColorRect
  und deckt die Canvas immer komplett (`STRETCH_KEEP_ASPECT_COVERED`).
- **Schriften:** `Fredoka` (UI, variabel, Gewicht 700 als `BoldLabel` und
  Button-Schrift) und `Titan One` (Titel in Menue, Setup, Ergebnis). Beide
  SIL OFL 1.1, Lizenzen unter `assets/fonts/` und in `docs/ASSETS.md`.
- **Theme:** Knoepfe mit Goldkante, Schatten und Druck-Zustand; Panels,
  Eingabefelder, Popups und Tooltips mit Schatten und Rundungen.
- **Karten:** weicher Schatten unter jeder Karte; waehlbare Karten haben
  einen Glueh-Rahmen, ausgewaehlt/zum Tauschen markierte Karten einen
  staerkeren Gold-Rahmen.
- **Spielfeld:** Felder und Namensschilder sind dunkle Glas-Panels mit
  Schatten; Schilder haben eine Chip-Flaeche hinter Avatar und Name.
  Das eigene Feld leuchtet golden, wenn der Mensch dran ist (auch beim
  Aufdecken), sonst ist es ruhig gruen. Die HUD-Leiste hat Schatten und
  Rundungen, aktive Punkte sind gold, Punkte der Gegner leicht gedaempft.
- **Hauptmenue:** Kartenfaecher (`scripts/ui/card_fan.gd`, eigene Karten
  als Deko) ueber dem Titel, Untertitel in Mint, Version dezent.
- **Setup/Ergebnis:** Formular in einer Glas-Karte, Titel in Titan One,
  Gewinnertext gold.
- Geprueft: 85 Tests, Layout-Checks, Ablauf-Check und Sichtpruefung per
  Screenshots (Menue, Setup, 4 Spieler quer/hochkant, 1vs1, Fokus, Ergebnis).

## 2026-12-31 – 1vs1 auf breiten Querflaechen: grosse Felder links/rechts

- Grund: Im Browser ist die Canvas oft etwa 2:1 (z. B. 1455x720). Die
  bisherige 1vs1-Anordnung (zwei Felder uebereinander in der Mitte) liess
  die Karten winzig und die Seiten leer aussehen.
- Neue Regel nur ueber das Seitenverhaeltnis: bei 2 Spielern, quer und
  `Breite >= Hoehe * 1.35` liegt die eigene Auslage aufrecht links, das
  Gegnerfeld um -90 Grad gedreht rechts (Schild aufrecht darueber), die
  Stapel stehen senkrecht mittig dazwischen, der Abwerfen-Knopf darunter.
  Karten und Stapel wachsen mit der Tischbreite (Karten rund 99-120 px
  breit statt vorher 54 px). Hochkant und schmale Querflaechen bleiben
  beim bisherigen Aufbau (Gegner oben, eigene Auslage unten, gleiche Groesse).
- HUD: groessere Avatare (34 px), Punkte 24 px, Zug 22 px, Menue 96x50 px
  auf breiten Flaechen; hochkant bleibt die kompakte Variante.
- Layout-Checks angepasst: 1vs1 16:9 prueft Gegner rechts und Karten >= 90 px,
  1vs1 hochkant weiter Gegner oben mittig.
- Geprueft: 85 Tests, Layout-Checks, Ablauf-Check, Screenshots 1vs1 bei
  1455x720 (Zug, gezogen, Fokus), 1280x720, 4 Spieler 1455x720 und 1vs1
  hochkant.

## 2026-12-31 – 1vs1 wieder Face-to-Face, unteres Feld zentriert

- Der vorige Eintrag (Felder links/rechts) wird zurueckgenommen: Face-to-Face
  gefaellt besser. 1vs1 ist wieder Gegner oben (180 Grad), eigene Auslage
  unten, Stapel dazwischen.
- Fehler behoben: Bisher wurde die Gruppe aus Schild "DU" und Feld mittig
  gesetzt. Dadurch stand das eigene Feld 36 px rechts neben der Tischmitte,
  waehrend Gegnerfeld und Stapel mittig waren. Jetzt wird das Feld selbst
  auf die Tischmitte gesetzt; das Schild haengt links daneben (ohne Einfluss
  auf die Mitte).
- Layout-Check verschaerft: eigene Auslage muss exakt mittig stehen
  (Abweichung <= 1 px statt 40 px).
- Die groesseren HUD-Texte auf breiten Flaechen bleiben.
- Geprueft: 85 Tests, Layout-Checks, Ablauf-Check, Screenshots 1vs1
  1455x720 (Zug, gezogen), 4 Spieler 1455x720, 1vs1 hochkant.

## 2026-12-31 – Entfernte Reihen lassen das Raster stehen

- Wird eine Reihe fertig (alle 4 Karten weg), blieb sie bisher leer und die
  Karten darunter rutschten im GridContainer nach oben. Jetzt zeichnet
  `CardView.show_empty()` einen dezenten leeren Platz an derselben Stelle.
  Die 4 Spalten und 3 Reihen bleiben immer gleich; keine Karte rueckt auf.
- Gilt fuer eigene Auslage, Gegnerfelder und die Gegner-Fokusansicht.
- Leere Plaetze sind nicht bedienbar und werden bei Drag/Zielen ignoriert
  (`is_empty`).
- Tests angepasst: fehlende Karten muessen als leere Plaetze sichtbar sein.
- Geprueft: Screenshot mit entfernter oberer Reihe (Positionen Reihe 0/1/2
  bleiben 392/470/548 px), 85 Tests, Layout- und Ablauf-Checks gruen.
