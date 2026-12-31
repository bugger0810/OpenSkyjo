# Regelwerk (umsetzbare Fassung)

Grundlage: [SKYJO_Recherche.md](SKYJO_Recherche.md) (geprueft gegen die
Originalanleitung DE/EN). Dieses Dokument ist die Quelle fuer die
Implementierung. Es enthaelt zusaetzlich **eigene Festlegungen** fuer Faelle,
die die Anleitung offen laesst. Diese sind mit **(Festlegung)** markiert.

## 1. Karten

150 Karten, 15 Werte:

| Wert | -2 | -1 | 0 | 1..12 |
|---|---:|---:|---:|---:|
| Anzahl | 5 | 10 | 15 | je 10 |

Summe aller Werte: 760. Mittelwert einer Zufallskarte: ca. 5,07.
Das ist eine Referenz fuer die Spielbalance, keine Ziehwahrscheinlichkeit
waehrend einer Partie.

## 2. Aufbau einer Runde

1. Deck mischen.
2. Jeder Spieler bekommt **12 Karten** in **4 Spalten x 3 Zeilen**, verdeckt.
3. Jeder Spieler deckt **2 beliebige** Karten auf.
4. Restdeck = **Nachziehstapel** (verdeckt). Obere Karte offen daneben = **Ablagestapel**.
5. Startspieler:
   - Runde 1: Spieler mit der **hoechsten Summe der zwei Startkarten**.
   - Weitere Runden: Spieler, der die vorherige Runde **ausgeloest** hat.
   - **(Festlegung)** Gleichstand in Runde 1: niedrigster Sitzplatz ab Geber,
     oder Zufall (`tie_breaker = "random"` als Option). Standard: Zufall mit Seed.
6. Reihenfolge: im Uhrzeigersinn (Sitzplatz 0 -> 1 -> ... -> n-1 -> 0).

## 3. Ein Spielzug

Der Spieler waehlt eine Quelle:

| Quelle | Erlaubte Aktionen |
|---|---|
| Offene obere Karte des **Ablagestapels** | Nur **tauschen** mit einer eigenen Karte (offen oder verdeckt). |
| Verdeckte obere Karte des **Nachziehstapels** | Karte ansehen, dann **tauschen** ODER **abwerfen und eine eigene verdeckte Karte aufdecken**. |

Details:

- **Tausch:** Gewaehlte Karte kommt offen an die Stelle der eigenen Karte. Die
  eigene Karte kommt offen auf den Ablagestapel. Eine verdeckte eigene Karte
  darf vor der Tausch-Entscheidung **nicht** angesehen werden.
- **Abwerfen (nur nach Ziehen vom Nachziehstapel):** Gezogene Karte offen auf
  den Ablagestapel. Danach **muss** eine eigene verdeckte Karte aufgedeckt
  werden. Gibt es keine verdeckte Karte, ist Abwerfen nicht erlaubt
  **(Festlegung)**.
- **Kein** blosses Aufdecken ohne Zieh-/Abwurfvorgang.
- Die vom Ablagestapel genommene Karte darf **nicht** abgeworfen werden.

## 4. Spalte raeumen (Drilling)

- Bedingung: Nach dem Zug liegen in einer Spalte **alle 3 Karten offen und
  gleich** (auch 0 oder negativ).
- **Pflicht.** Die 3 Karten kommen auf den Ablagestapel. Die Spalte ist danach
  **leer** und wird nicht neu befuellt (Auslage schrumpft).
- Nur senkrechte Spalten. Zeilen und Diagonalen zaehlen nicht.
- Entsteht der Drilling durch einen Tausch, kommt zuerst die alte Karte auf den
  Ablagestapel, danach die drei gleichen Karten. Oben liegt danach der
  Drillingswert.
- Drillinge, die erst beim **Schlussaufdecken** sichtbar werden, werden
  ebenfalls abgeraeumt (vor der Wertung).
- **(Festlegung)** Entstehen beim Schlussaufdecken mehrere Drillings, werden
  alle abgeraeumt. Reihenfolge der Spalten: von links nach rechts; sie landen
  auf dem Ablagestapel, die Wertung ist davon unabhaengig.
- **(Festlegung)** Raeumt ein Spieler die letzte Spalte, die er noch hatte,
  ist seine Auslage leer. Das zaehlt als "keine verdeckte Karte mehr" und kann
  die Schlussphase ausloesen.

## 5. Rundenende

- Ein Spieler **loest die Runde aus**, wenn er nach seinem Zug **keine
  verdeckte Karte** mehr hat (alle offen oder abgeraeumt).
- **Jeder andere Spieler bekommt genau einen letzten Zug.** Der Ausloeser
  bekommt keinen weiteren Zug.
- **(Festlegung)** Ein weiterer Spieler ohne verdeckte Karte im letzten Zug
  loest keinen zweiten Durchlauf aus. Massgeblich ist der erste Ausloeser.
- Danach werden alle verdeckten Karten offen gelegt, Drillinge abgeraeumt
  (Abschnitt 4) und die Runde wird gewertet.

## 6. Wertung der Runde

1. Jeder Spieler summiert die Werte seiner **noch vorhandenen** Karten
   (offen oder verdeckt, entfernte Karten zaehlen nicht).
2. **Ausloeser-Regel:** Ist die Rundensumme des Ausloesers **positiv** und hat
   irgendein Gegner eine **gleich grosse oder kleinere** Rundensumme, wird
   seine Rundensumme **verdoppelt**. Bei Summe 0 oder negativ: keine
   Verdopplung. Vergleich nur innerhalb der laufenden Runde.
3. Die Rundensummen werden zum Gesamtstand addiert (negative Werte moeglich).

## 7. Ende der Partie

- Nach der Wertung: Hat **mindestens ein Spieler 100 Punkte oder mehr**
  insgesamt, endet die Partie.
- Es gewinnt der Spieler mit der **niedrigsten Gesamtsumme**. Wer 100 erreicht
  hat, muss nicht gewinnen.
- **(Festlegung)** Gleichstand am Spielende: gemeinsamer Sieg. Option
  `final_tiebreaker = "shared" | "fewest_round_points" | "one_more_round"`.
  Standard: `shared`.

## 8. Weitere Festlegungen (digitale Umsetzung)

| Fall | Festlegung |
|---|---|
| Nachziehstapel leer, Karte wird gebraucht | Ablagestapel ohne obere Karte mischen und als neuen Nachziehstapel nutzen. Reicht das nicht, mit leeren Strafkarten weiterfahren. |
| Aufdecken der letzten verdeckten Karte per Abwerfen | Erlaubt; der Spieler loest die Runde aus. |
| Aufgeben / Zeitlimit | Nicht im Grundspiel. Nur Einzelspieler: "Neue Runde" jederzeit ueber Menue. |
| Sichtbarkeit | Im Einzelspieler ist alles auf dem Client. Fuer spaeteren Mehrspielermodus: verdeckte Karten nie an fremde Clients senden. |

## 9. Konfigurierbare Regeln (`RuleConfig`)

| Schluessel | Standard | Bedeutung |
|---|---|---|
| `starting_points` | 0 | Startwert des Gesamtstands |
| `game_end_threshold` | 100 | Schwelle fuer Spielende |
| `double_trigger_player` | true | Ausloeser-Verdopplung aktiv |
| `columns` / `rows` | 4 / 3 | Auslagegroesse (kleine Variante z. B. 3x3) |
| `reveal_at_start` | 2 | Startkarten |
| `tie_breaker` | `"random"` | Startspieler Runde 1 |
| `final_tiebreaker` | `"shared"` | Gleichstand am Ende |

Varianten sind reine Konfiguration und werden im Menue klar benannt, nie
stillschweigend abweichend.

## 10. Begriffe (Glossar)

- **Auslage:** die 12 Karten eines Spielers (4x3).
- **Spalte:** 3 Karten untereinander.
- **Nachziehstapel:** verdeckter Stapel.
- **Ablagestapel:** offener Stapel.
- **Ausloeser:** Spieler, der die Runde durch Aufdecken der letzten Karte beendet.
- **Drilling:** drei gleiche offene Karten in einer Spalte.
