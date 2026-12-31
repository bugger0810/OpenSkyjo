# Assets und Lizenzen

Das Spiel wird **nicht monetarisiert**. Trotzdem gilt: nur eigene Werke oder
Inhalte mit klarer freier Lizenz verwenden. Jedes fremde Asset wird hier
eingetragen.

## Rechte an Skyjo (wichtig)

- **SKYJO** ist ein Spiel von Alexander Bernhardt / Magilano. Name, Logo,
  Regeluung und Originalgrafiken sind geschuetzt.
- Wir bauen ein eigenstaendiges digitales Spiel nach diesem Regelwerk fuer den
  privaten/eigenen Gebrauch. Keine Original-Grafiken, -Kartenbilder, -Logos
  oder -Regeltexte kopieren.
- Karten und UI werden **selbst gestaltet** (SVG/Theme in Godot).
- Bei einer oeffentlichen Veroeffentlichung den Namen pruefen lassen bzw. einen
  eigenen Namen verwenden. Bis dahin bleibt der Arbeitstitel "Skyjo".

## Geplante eigene Assets

| Asset | Ort | Status |
|---|---|---|
| App-Icon | `icon.svg` | eigenes Werk, vorhanden |
| Kartenfronten (Zahlen -2..12) | `assets/cards/card_-2.png` bis `card_12.png` | eigenes Werk, vorhanden (600 × 828, 1 : 1,38) |
| Kartenruecken | `assets/cards/card_back.png` | eigenes Werk, vorhanden |
| UI-Theme/Farben | `assets/theme/game_theme.tres` | vorhanden |
| Tisch-Hintergrund (Filz, Licht, Vignette) | `assets/theme/table_bg.jpg` | eigenes Werk (mit Freebuff-Bildgenerierung erstellt), vorhanden |
| Sounds (Karte legen, aufdecken, abraeumen, Sieg) | `assets/sounds/` | geplant M3 |

## Asset-Recherche

Die ausfuehrliche Recherche zu kostenlosen Grafiken, UI-Packs, Schriften,
Icons und Sounds (mit Lizenzstatus und direkten Quellen) liegt in
[Kartenspiel_Asset_Recherche.md](Kartenspiel_Asset_Recherche.md).
Kurzempfehlung daraus (noch nichts davon ist eingebaut oder heruntergeladen):

| Bereich | Empfehlung | Lizenz |
|---|---|---|
| Kartenfronten (-2 bis 12) | eigene Gestaltung (SVG/Godot) | eigenes Werk |
| Kartenrueckseiten | eigene Gestaltung (SVG/Godot) | eigenes Werk |
| Menue/Panels | Kenney UI Pack | CC0 |
| Icons | Lucide (oder Tabler) | ISC / MIT |
| Schrift | Inter oder Nunito Sans | SIL OFL 1.1 |
| Karten-Sounds | Freesound (BMacZero, el_boss, snuq) | CC0 laut Quellen |
| UI-Sounds | Kenney UI Audio | CC0 |

Vor jedem Import: Lizenz am Original pruefen, Lizenzdatei mitnehmen und
unten eintragen. Die Web-Suche war nicht verfuegbar; die Recherche stammt
aus der angehaengten Datei und wurde nicht erneut gegengeprueft.

## Eigenes Karten-Set (eingebaut)

- Ort: `assets/cards/` (16 PNG, 600 × 828 px, RGBA mit transparenten
  Rundungen, Radius 66 px). Datei-Liste und Werte: `assets/cards/manifest.json`.
- Stand: Design **V3, Variante "full"** (grosse Zahl in der Mitte plus
  Eckzahlen oben links und um 180 Grad gedreht unten rechts; 6 und 9 mit
  Orientierungsstrich). Die Variante "mini" (200 × 276) steckt im Manifest,
  ist aber nicht eingebaut; alle Felder und der Gegnerfokus nutzen "full".
- Gestaltung: eigene geometrische Grafiken (Farbfamilien blau -2/-1,
  tuerkis 0, gruen 1-4, gelb 5-8, rot 9-12; Rueckseite dunkelblau mit
  Mint/Gold-Emblem). Keine Original-Grafiken, Marken oder Logos.
- Ziffern auf den Fronten sind mit **Inter Bold** gesetzt (SIL Open Font
  License 1.1, https://github.com/rsms/inter/). Es ist keine Schriftdatei im
  Projekt; die Ziffern sind Teil der PNGs.
- Im Spiel: `scripts/ui/card_view.gd` zeigt die Textur als Karte und legt den
  Wahl-/Auswahl-Rahmen als Overlay darueber.

## Erlaubte Quellen fuer fremde Assets

| Quelle | Lizenz | Nutzung |
|---|---|---|
| [Kenney.nl](https://kenney.nl/assets) | CC0 | Audio und einfache Grafiken, ohne Namensnennung |
| [OpenGameArt.org](https://opengameart.org) | je Asset, oft CC0/CC BY | Nur mit Eintrag hier |
| [game-icons.net](https://game-icons.net) | CC BY 3.0 | Icons mit Namensnennung |
| [Google Fonts](https://fonts.google.com) | OFL | Schriften, mit Lizenzdatei |
| [Freesound.org](https://freesound.org) | je Sound, oft CC0/CC BY | Nur mit Eintrag hier |

Regeln beim Import:

1. Lizenz pruefen und Lizenztext mitnehmen (`assets/<ordner>/LICENSE.txt`).
2. Eintrag in der Tabelle unten: Datei, Quelle-URL, Autor, Lizenz.
3. CC BY: Namen in der App unter "Lizenzen" nennen.
4. Keine Assets mit NC-, ND- oder unklarer Lizenz.

## Verwendete fremde Assets

| Datei | Quelle | Autor | Lizenz | Eingetragen am |
|---|---|---|---|---|
| `assets/fonts/Fredoka.ttf` (UI-Schrift) | [Google Fonts / Fredoka](https://github.com/google/fonts/tree/main/ofl/fredoka) | Milena Brandao | SIL OFL 1.1 (`assets/fonts/OFL-Fredoka.txt`) | 2026-12-31 |
| `assets/fonts/TitanOne-Regular.ttf` (Titel-Schrift) | [Google Fonts / Titan One](https://github.com/google/fonts/tree/main/ofl/titanone) | Rodrigo Fuenzalida | SIL OFL 1.1 (`assets/fonts/OFL-TitanOne.txt`) | 2026-12-31 |

Hinweis: `index.html` und der Seitenhintergrund nutzen keinen Original-Namen
oder keine Original-Grafik von Magilano. Der Tischhintergrund ist ein
eigenes Werk (Bildgenerierung), keine fremde Aufnahme.

## Freigabenotiz

Da keine Web-Suche verfuegbar war, wurden noch keine Assets geladen. Der Import
erfolgt in M3, sobald das Spiel spielbar ist.
