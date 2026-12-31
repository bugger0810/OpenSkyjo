# Skyjo

Digitales Skyjo fuer **Web**, **PC** und **Smartphone**. Erstes Ziel ist der
Singleplayer gegen Bots. Das Spiel wird nicht monetarisiert.

## Status

- **M0 – Projektinitialisierung:** fertig.
- **M1 – Spiellogik:** fertig (`scripts/core/`, 78 Tests gruen inkl. Layout).
- **Web-Build:** laeuft (`build/web/`), Anzeige im Browser in 16:9, 21:9, 4:3, 9:16, 9:20 geprueft.
- Naechster Schritt: **M2 – Spielbar gegen einfachen Bot** (UI).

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

# UI-Layout-Checks (16:9, 21:9, 4:3, 9:16, 9:20, Quadrat, dynamisches Umschalten)
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --script res://scripts/tests/run_ui_layout_checks.gd

# Web-Build exportieren (Zielordner vorher anlegen)
mkdir -p build/web
MSYS2_ARG_CONV_EXCL='*' "$GODOT" --headless --path . --export-release "Web" build/web/index.html
```

## Ordner

```
project.godot          Godot-Projektdatei
scenes/                Szenen (UI, Spielbrett)
scripts/core/          Reine Spiellogik (keine UI, kein Rendering)
scripts/ai/            Bot-Entscheidungen
scripts/ui/            Steuerung der Szenen und Darstellung
scripts/tests/         Regel-Tests + Testlaeufer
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
