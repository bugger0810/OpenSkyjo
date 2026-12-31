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
