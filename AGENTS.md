# Arbeitsregeln fuer Agenten (Freebuff)

Diese Datei gilt fuer alle Arbeiten im Projekt.

## Sprache

- UI-Texte, Doku und Kommentare: **Deutsch**.
- Bezeichner im Code: **Englisch** (`draw_from_stock`, `PlayerState`).
- Keine Umlaute in Dateinamen und Shell-Befehlen. Umlaute in GDScript/UI-Texten
  sind erlaubt (UTF-8).

## Technik

- Godot **4.8**, GDScript, typisierte Variablen und Rueckgabewerte.
- Renderer bleibt **GL Compatibility** (Web- und Mobile-Ziel).
- Keine externen Addons ohne Not. Tests laufen mit `scripts/tests/run_tests.gd`.
- Spiellogik in `scripts/core/` ist **rein**: keine UI-Knoten, keine Signale an
  Szenen, kein Zufall ohne uebergebenen `RandomNumberGenerator`. Damit sind
  Regeln deterministisch testbar.
- Zufall nur ueber einen injizierten `RandomNumberGenerator` (Seed-testbar).
- UI in `scenes/` und `scripts/ui/`; sie ruft nur die Core-API auf.
- Kein `get_node` mit tiefen Pfaden; Knoten per `@onready` und `%Name`.

## Szenen

- Szenen sind **echte Godot-Szenen** (`scenes/*.tscn`), die man im Editor
  oeffnen, ansehen und aendern kann. Knoten, Layout, Anker, Theme und
  Text-Platzhalter stehen im Szenenbaum, nicht nur im Script.
- Keine Szene komplett im Code per `new()` aufbauen, wo eine `.tscn`
  sinnvoll ist. Scripts steuern Verhalten, Zustaende und dynamische Inhalte
  (z. B. Kartenanzahl, Texte, Sichtbarkeit).
- Wiederkehrende Bausteine (Karte, Spielerauslage, Stapel, Dialog) werden
  eigene `.tscn`-Szenen, ggf. mit `@export`-Werten und Signalen, keine reinen
  Script-Fabriken.
- Reine Logikklassen (`scripts/core/`, `scripts/rules/`) bleiben ohne
  Szenenbezug und werden nicht als Szene gebaut.

## Regeln

- Quelle der Wahrheit ist [docs/REGELN.md](docs/REGELN.md).
- Abweichungen oder offene Faelle zuerst dort klaeren, dann implementieren.
- Jede Regel aenderung braucht einen Test in `scripts/tests/`.
- Regelvarianten (z. B. Rundengrenze) sind Konfiguration, kein versteckter Code.

## Assets und Rechte

- Nur eigene Werke oder freie Lizenzen (CC0, CC BY, OFL). Siehe
  [docs/ASSETS.md](docs/ASSETS.md).
- Jedes fremde Asset kommt mit Eintrag in `docs/ASSETS.md` (Quelle, Autor, Lizenz).
- Keine Original-Grafiken, -Logos oder -Regeltexte von Magilano kopieren.
- Das Spiel wird nicht monetarisiert.

## Pruefen

Vor "fertig" mindestens:

```bash
MSYS2_ARG_CONV_EXCL='*' "C:/Users/olido/Documents/Godot 4.8/Godot_v4.8-stable_win64_console.exe" \
  --headless --path . --script res://scripts/tests/run_tests.gd
```

Bei UI-Aenderungen zusaetzlich:

```bash
MSYS2_ARG_CONV_EXCL='*' "C:/Users/olido/Documents/Godot 4.8/Godot_v4.8-stable_win64_console.exe" \
  --headless --path . --script res://scripts/tests/run_ui_layout_checks.gd
```

und das Spiel im Editor/Preview ansehen. Layout-Regeln: Control-Nodes, Anker,
Container, `SafeArea`, Anordnung nur ueber das tatsaechliche Seitenverhaeltnis
(`Responsive`), keine Plattformabfragen, keine festen 16:9-Positionen.

## Arbeitsweise

- Klein und in Scheiben bauen, jeder Meilenstein in `docs/ROADMAP.md` abhaken.
- Keine stillen Regel aenderungen. Keine ungefragten Extras (kein Multiplayer,
  kein Shop, keine Analytics, kein Backend).
- Entscheidungen mit Tragweite in `docs/ENTSCHEIDUNGEN.md` festhalten.
