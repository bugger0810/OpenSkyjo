# Skyjo

Digitales Skyjo fuer **Web**, **PC** und **Smartphone**. Erstes Ziel ist der
Singleplayer gegen Bots. Das Spiel wird nicht monetarisiert.

## Status

- **M0 – Projektinitialisierung:** fertig.
- **M1 – Spiellogik:** fertig (`scripts/core/`).
- **M2 – Spielbar gegen einfachen Bot:** Kern fertig (Szenen `main`, `setup`, `card`, `game`, `round_result`; Bot-Stufe "Einfach"; 85 Tests gruen).
- **Web-Build:** zuletzt in v0.1.0 im Browser geprueft (`build/web/`).
- **Kartengrafiken:** eigenes Set in `assets/cards/` (Fronten -2 bis 12 + Ruecken), eingebaut ueber `scripts/ui/card_view.gd`.
- Offen in M2: Regel-Ansicht in der App, Einstellungen (Sound, Tempo).

## Tech-Stack

| Bereich | Wahl |
|---|---|
| Engine | Godot 4.8, GDScript |
| Renderer | GL Compatibility (laeuft auf Web, PC, Mobile) |
| Basisaufloesung | 720x720 quadratisch, `canvas_items` + `expand` + `fractional` |
| Desktop-Fenster | 1280x720, Windowed, resizable |
| Handy | Hochkant (Portrait) |
| Web | Canvas Resize Adaptive (Web-Preset) |
| Tests | Headless-Runner `scripts/tests/run_tests.gd` + UI-Layout-Checks `scripts/tests/run_ui_layout_checks.gd` |

## Starten

Godot 4.8: Projekt oeffnen ueber `project.godot` und mit F5 starten.

Per Kommandozeile (Windows, Git Bash):

```bash
GODOT="C:/Users/olido/Documents/Godot 4.8/Godot_v4.8-stable_win64_console.exe"

# Projekt importieren und starten
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --path . 

# Regel- und Layout-Tests
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --script res://scripts/tests/run_tests.gd

# UI-Layout-Checks (Menue, Setup, Spieltisch, Ergebnis; 16:9, 21:9, 4:3, 9:16, 9:20, Quadrat, dynamisches Umschalten)
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --script res://scripts/tests/run_ui_layout_checks.gd

# Ablauf-Check Spieltisch (Startkarten, Zuege, Bots, Ergebnis, Revanche)
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --script res://scripts/tests/run_ui_flow_checks.gd

# Web-Build exportieren (Zielordner vorher anlegen)
mkdir -p build/web
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --export-release "Web" build/web/index.html
```

## Ordner

```
project.godot          Godot-Projektdatei
assets/cards/          Kartenbilder (eigenes Werk: card_back.png, card_-2..12.png, manifest.json)
scenes/                Szenen: main, setup, card, game, round_result
scripts/core/          Reine Spiellogik (keine UI, kein Rendering) + GameSession
scripts/ai/            Bot-Entscheidungen (simple_bot.gd)
scripts/ui/            Steuerung der Szenen und Darstellung
scripts/tools/         Hilfsskripte (Szenen-Generator, Screenshot-Capture)
scripts/tests/         Regel-Tests, Bot-Tests, Testlaeufer, UI-Layout- und Ablauf-Checks
assets/cards/          Karten-Grafiken (eigene SVGs)
assets/fonts/          Schriften (nur freie Lizenzen)
assets/sounds/         Toene (nur freie Lizenzen)
assets/theme/          Godot-Theme (Farben, Schriftgroessen, Knopf-Stile)
export_presets.cfg     Web-Export-Preset (Canvas Resize Adaptive)
docs/                  Regelwerk, Architektur, Roadmap, Lizenzen
```

## Doku

- [docs/SKYJO_Recherche.md](docs/SKYJO_Recherche.md) – ausfuehrliche Regelrecherche
- [docs/REGELN.md](docs/REGELN.md) – umsetzbares Regelwerk inkl. geloester Sonderfaelle
- [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md) – Aufbau, Datenfluss, Plattformen
- [docs/ROADMAP.md](docs/ROADMAP.md) – Meilensteine
- [docs/ASSETS.md](docs/ASSETS.md) – Assets, Lizenzen, Markenrechte
- [docs/ENTSCHEIDUNGEN.md](docs/ENTSCHEIDUNGEN.md) – Entscheidungsprotokoll
- [docs/Kartenspiel_Asset_Recherche.md](docs/Kartenspiel_Asset_Recherche.md) – Recherche zu kostenlosen Assets
- [AGENTS.md](AGENTS.md) – Arbeitsregeln fuer Freebuff-Agenten
