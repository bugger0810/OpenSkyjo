# SKYJO – Recherche, Spielprinzip und Regelfragen

**Stand:** 31. Dezember 2026  
**Sprache:** Deutsch  
**Gegenstand:** Klassisches SKYJO von Magilano, mit Abgrenzung zu ACTION, JUNIOR und VOYAGE.  
**Zweck:** Eigenständig lesbarer Recherchebericht als Kontext für einen Entwicklungsagenten ohne Webzugriff.

> Quellenstatus: Die öffentlich bereitgestellte Originalanleitung des Verlags wurde auf Deutsch und Englisch geprüft. Diese Datei fasst Fakten in eigenen Worten zusammen und enthält selbst erstellte Beispiele. Wo eine Frage nicht ausdrücklich in der Anleitung beantwortet wird, ist das kenntlich gemacht. Sie enthält keine Originalgrafiken, keinen Originalregeltext und keine Anweisung, das kommerzielle Spiel als identische Kopie nachzubauen. Für ein eigenes Spiel bietet sie eine Genre- und Mechanikreferenz; verwende eine eigenständige Gestaltung, einen eigenen Namen und eigene Spielregeln.

## Inhaltsverzeichnis

1. [Steckbrief](#1-steckbrief)
2. [Material und Kartenwerte](#2-material-und-kartenwerte)
3. [Ablauf einer Partie](#3-ablauf-einer-partie)
4. [Entscheidungen im Spielzug](#4-entscheidungen-im-spielzug)
5. [Spalten und Wertung](#5-spalten-und-wertung)
6. [Rechenbeispiele](#6-rechenbeispiele)
7. [Sonderfälle und Grenzen der Anleitung](#7-sonderfälle-und-grenzen-der-anleitung)
8. [Strategie und Spielgefühl](#8-strategie-und-spielgefühl)
9. [Andere Editionen](#9-andere-editionen)
10. [Hinweise für ein eigenständiges digitales Spiel](#10-hinweise-für-ein-eigenständiges-digitales-spiel)
11. [Quellen](#11-quellen)

## 1. Steckbrief

| Eigenschaft | SKYJO (Original) |
|---|---|
| Autor | Alexander Bernhardt |
| Verlag | Magilano |
| Erstveröffentlichung | 2015 |
| Art | Familienspiel, Zahlenkartenspiel, Rundenstrategie |
| Spielerzahl | 2–8 |
| Empfohlenes Alter | Ab 8 Jahren |
| Spielzeit laut Verlag | Rund 30 Minuten |
| Kernprinzip | Eigene ungünstige Zahlen reduzieren und mit möglichst wenigen Punkten abschließen |
| Verwandtes Spielprinzip | Das traditionelle Kartenspiel Golf, bei dem eine persönliche Kartenauslage auf niedrige Werte optimiert wird |

SKYJO verbindet offen bekannte Kartenwerte, unbekannte Auslagekarten, Entscheidungen über Risiko und Zeitpunkt des Rundenabschlusses sowie das Sammeln gleicher Werte. Die Spieler konkurrieren um die niedrigste Gesamtsumme, nicht um die meisten Punkte. Es gibt keinen Spielplan, keine Würfel, keine Figuren und im Grundspiel keine Aktionskarten.

Quellen: [1], [2], [3], [4].

## 2. Material und Kartenwerte

Der veröffentlichte Kartensatz umfasst 150 Zahlenkarten mit 15 unterschiedlichen ganzzahligen Werten. Hinzu kommen ein Wertungsblock und die Anleitung.

| Wert | Kartenanzahl |
|---:|---:|
| −2 | 5 |
| −1 | 10 |
| 0 | 15 |
| 1 bis 12 | Je 10 |
| **Summe** | **150** |

Rechnerische Eigenschaften des ursprünglichen Decks:

- `5 + 10 + 15 + 12 × 10 = 150`.
- 30 Karten (20 %) haben einen Wert kleiner oder gleich null.
- 120 Karten (80 %) sind positiv.
- Die Summe aller Kartenwerte beträgt 760, der mittlere Wert einer zufälligen Karte aus dem vollständigen Deck ist deshalb ungefähr 5,07.
- Das ist keine konstant gültige Ziehwahrscheinlichkeit während einer Partie, da bereits ausgeteilte und abgelegte Karten die Verteilung verändern.

Der Deckaufbau ist eine empirische Referenz für das Spielgefühl. Für ein neues Spiel sollte die Kartenverteilung passend zu den eigenen Regeln festgelegt und getestet werden.

Quellen: [1], [5], [6]. Berechnungen: eigene Auswertung.

## 3. Ablauf einer Partie

### Ausgangslage

Jeder Spieler erhält zwölf unbekannte Karten in einer persönlichen rechteckigen Auslage: vier Spalten, drei Zeilen. Zwei Positionen werden zu Beginn frei ausgewählt und aufgedeckt. Die Plätze der übrigen Karten bleiben zunächst verdeckt. Die nicht ausgeteilten Karten bilden die gemeinsame Ziehreserve; eine offene Karte startet den Ablagestapel.

In Runde eins beginnt die Person mit der höchsten Summe der beiden Startkarten. In weiteren Runden hat derjenige Vorrang, der die vorherige Runde ausgelöst bzw. beendet hat. Gespielt wird im Uhrzeigersinn.

### Rundenstruktur

Es gibt mehrere Runden mit jeweils frisch gemischten Karten. Punkte aus vergangenen Runden bleiben in der Gesamtwertung erhalten. Innerhalb einer Runde werden Karten nach und nach sichtbar, ausgetauscht oder durch die Sonderregel entfernt.

Sobald bei einem Spieler keine verdeckte Auslagekarte mehr übrig ist, erhalten alle anderen noch je einen letzten Zug. Danach wird abgerechnet. Die Person, die den Abschluss ausgelöst hat, erhält keinen zusätzlichen Zug.

Quellen: [1], [7], [8].

## 4. Entscheidungen im Spielzug

Der taktische Unterschied zwischen den zwei Stapeln ist, dass ein bekannter Wert eine verbindliche Entscheidung verlangt, während die unbekannte Karte eine Wahl nach ihrer Sichtung ermöglicht.

| Quelle der Karte | Was damit im Original möglich ist |
|---|---|
| Offene Karte vom Ablagestapel | Gegen eine eigene vorhandene Karte tauschen. |
| Verdeckte Karte vom Nachziehstapel | Nach dem Ansehen entweder tauschen oder die gezogene Karte weglegen und eine eigene verdeckte Karte aufdecken. |

Ein Tauschkandidat kann offen oder verdeckt sein. Eine verdeckte Karte darf nicht vorher angeschaut werden, um die Entscheidung nachträglich zu ändern. Die neue Karte liegt offen an der bisherigen Stelle; die herausgenommene Karte wird offen abgelegt. Das reine Aufdecken lässt die bisherige Karte an ihrer Position.

Ein Spieler darf also nicht erst eine verdeckte eigene Karte ansehen und anschließend entscheiden, ob er sie doch austauscht. Auch das bloße Aufdecken ohne einen entsprechenden Zieh- und Abwurfvorgang ist kein gewöhnlicher Zug. Beim Ziehen vom offenen Stapel kann man sich nicht stattdessen für den Abwurf mit anschließendem Aufdecken entscheiden.

Wichtiger taktischer Effekt: Ein Austausch mit einer bereits sichtbaren Karte verändert möglicherweise die Punktzahl, ohne den Fortschritt zum Aufdecken aller Karten zu beschleunigen.

Quellen: [1], [7], [9].

## 5. Spalten und Wertung

### Bedeutung gleicher Karten

Im Original hat eine vollständige senkrechte Spalte mit drei aufgedeckten identischen Zahlen eine Sonderfunktion: Die Karten werden zusammen auf den Ablagestapel gelegt. Dies gilt auch für negative Werte oder Nullen. Die Entfernung ist verpflichtend; eine leere Spalte wird nicht wieder befüllt. Waagerechte oder diagonale Übereinstimmungen sind keine gültigen Drillinge im klassischen Spiel.

Entsteht der Drilling bei einem Tausch, landet die ausgetauschte alte Karte zuerst auf dem Ablagestapel, danach die Gruppe. Dadurch ist der Wert der drei gleichen Karten anschließend der oben sichtbare Stapelwert. Die Prüfung gilt ausdrücklich auch beim abschließenden Offenlegen vor der Wertung.

### Wertung der Runde

Alle noch vorhandenen Karten, auch die am Ende erst aufgedeckten, werden nach ihrem Zahlenwert berücksichtigt. Entfernte Karten gehören nicht zur Summe.

Die Person, die den Abschluss veranlasst hat, geht ein besonderes Risiko ein: Ist ihre eigene Rundensumme positiv und erreicht ein Gegner denselben oder einen niedrigeren Wert, wird ihre Rundensumme verdoppelt. Eine Null oder eine negative Summe wird nicht verdoppelt. Die übrigen Spieler erhalten ihre unveränderten Rundensummen.

Der Vergleich bezieht sich auf die aktuelle Runde, nicht auf den vorherigen Gesamtpunktestand. Erst die abgeschlossene Wertung wird zum Gesamtstand hinzugefügt.

### Ende der Partie

Erreicht nach der Rundenwertung mindestens ein Spieler die Schwelle von 100 Punkten, wird keine weitere Runde gespielt. Es gewinnt derjenige mit dem niedrigsten Gesamtwert. Die Person, die die Schwelle erreicht hat, muss also keineswegs der Gewinner sein.

Quellen: [1], [7], [8], [10].

## 6. Rechenbeispiele

Die folgenden Zahlen sind eigene Beispiele zur Erläuterung, keine aus dem Regelheft kopierten Illustrationen.

### Wirkung eines Drillings

Drei 8er in einer vollständigen senkrechten Spalte hätten zusammen den Wert 24; durch die Entfernung tragen sie nichts mehr zur Wertung bei.

Drei −1-Karten hätten dagegen zusammen −3 Punkte beigetragen. Die obligatorische Entfernung erhöht in diesem Fall die Rundensumme rechnerisch um drei Punkte. Dass negative Karten oft vorteilhaft sind, heißt folglich nicht, dass jede gleiche Spalte vorteilhaft ist.

### Verdopplung beim Rundenabschluss

In jeder Tabellenzeile hat A die letzte verdeckte Karte aufgedeckt und den Rundenabschluss ausgelöst.

| Rundensumme A | Rundensumme B | Rundensumme C | Wertung A | Erklärung |
|---:|---:|---:|---:|---|
| 4 | 9 | 14 | 4 | A ist alleiniger Bestplatzierter. |
| 8 | 8 | 19 | 16 | Ein Gleichstand genügt für den Nachteil. |
| 12 | 6 | 21 | 24 | B hat weniger Punkte. |
| 0 | −3 | 10 | 0 | Keine Verdopplung bei null. |
| −2 | −4 | 16 | −2 | Keine Verdopplung bei negativem Ergebnis. |

### Kumulative Wertung

| Spieler | Stand vorher | Gewertete Runde | Neuer Stand |
|---|---:|---:|---:|
| A | 88 | 15 | 103 |
| B | 60 | 14 | 74 |
| C | 82 | −3 | 79 |

Die Partie ist vorbei, weil A 103 erreicht. B gewinnt mit 74. C verbessert sich durch eine negative Runde.

Die Beispiele sind abgeleitete Berechnungen, keine zusätzlichen Regeln.

## 7. Sonderfälle und Grenzen der Anleitung

### Ausdrücklich beantwortete Fragen

| Frage | Ergebnis laut Originalanleitung |
|---|---|
| Darf eine offene Karte ausgetauscht werden? | Ja. |
| Darf man einen verdeckten Tauschkandidaten vorher ansehen? | Nein. |
| Darf man die vom Ablagestapel genommene Karte einfach wieder abwerfen statt tauschen? | Nein. |
| Dürfen negative Drillinge liegen bleiben? | Nein; die Regel ist verpflichtend. |
| Zählen Drillinge, die erst bei der Schlusswertung sichtbar werden? | Ja, sie müssen ebenfalls abgelegt werden. |
| Wird eine positive Rundensumme bei Gleichstand des Rundenauslösers verdoppelt? | Ja. |
| Gilt die Verdopplung für null oder negative Summen? | Nein. |
| Werden nur offene Karten gewertet? | Nein, alle verbleibenden Karten werden für die Wertung offengelegt. |
| Wer beginnt die nächste Runde? | Die Person, die die vorherige Runde ausgelöst hat. |
| Endet die gesamte Partie bei genau 100 Punkten? | Ja, ebenso bei einer höheren Summe. |

### Naheliegende Auslegung und offene Detailfragen

Die deutsche und englische Originalanleitung sind in den Kernregeln übereinstimmend. Sie beschreiben jedoch nicht jeden mathematisch möglichen Zustand ausführlich. Insbesondere fand ich dort keine ausdrückliche separate Regel zu diesen Fällen:

| Thema | Recherchestatus |
|---|---|
| Mehrere Spieler haben dieselbe höchste Startkartensumme | Kein veröffentlichter Tie-Breaker in der geprüften Grundanleitung. |
| Leerer Nachziehstapel | Keine ausdrücklich beschriebene Wiederauffüllregel in der geprüften Grundanleitung. |
| Gleichstand bei der niedrigsten Gesamtpunktzahl am Spielende | Kein zusätzlicher Tie-Breaker angegeben. Nicht mit dem ausdrücklich geregelten Rundengleichstand verwechseln. |
| Spieler entfernt die letzte noch vorhandene Spalte | Keine separate Fallbeschreibung; aus dem Rundenprinzip ist ableitbar, dass keine verdeckte Karte mehr übrig ist. |
| Mehrere Drillinge entstehen gleichzeitig beim abschließenden Aufdecken | Alle passenden Spalten sind vor der Wertung zu berücksichtigen; eine besondere Ablagereihenfolge für verschiedene Spalten wird nicht festgelegt. |
| Mehrere Spieler haben im letzten Zug keine verdeckten Karten mehr | Ein zusätzlicher Abschlussdurchlauf wird nicht beschrieben; der erste Auslöser bestimmt nach dem üblichen Verständnis die Schlussphase. |
| Zeitüberschreitung, Disconnect, Aufgeben, Zuschauer | Keine Regeln des physischen Spiels; ausschließlich digitale Produktentscheidungen. |

**Wichtig:** Diese Unklarheiten sind keine Behauptung, dass solche Fragen niemals vom Verlag beantwortet wurden. Ich habe dafür aber in den geprüften offiziellen Unterlagen keine verbindliche Regel gefunden. Für ein eigenes Design sollten solche Zustände ausdrücklich definiert werden, anstatt eine unbestätigte Regel als Verlagsregel auszugeben.

Quelle: [1]; die Beurteilung offener Fragen ist das Ergebnis des Abgleichs der dortigen Sprachfassungen.

## 8. Strategie und Spielgefühl

Dieser Abschnitt ist Analyse, nicht zusätzlicher offizieller Regeltext.

- **Risikomanagement:** Ein offener niedriger Wert schafft Sicherheit. Ein verdeckter Zug ermöglicht bessere Werte, kann aber auch eine ungünstige Karte liefern.
- **Informationsfortschritt:** Unbekannte Karten sind ein Unsicherheitsfaktor. Wer Karten rechtzeitig aufdeckt, kann den eigenen voraussichtlichen Wert besser einschätzen.
- **Hohe Karten:** Ein positiver Wert von beispielsweise 10 ist als einzelne Karte meist unerwünscht. Wenn aber zwei 10er schon in derselben Spalte liegen, kann eine dritte den Wert dieser Gruppe auf null bringen.
- **Tempo gegen Sicherheit:** Viele offene Karten erleichtern den Rundenabschluss. Wer zu früh abschließt, riskiert allerdings eine erhöhte Punktlast, wenn ein anderer Spieler besser abschneidet.
- **Tischbeobachtung:** Die sichtbaren Karten der anderen sind Hinweise darauf, wie nah sie am Abschluss sind und welche Werte sie als Nächstes gebrauchen könnten.
- **Ablage als Interaktion:** Die weggeworfene Karte ist für den nächsten Spieler eine potenziell nützliche Option. Dadurch besteht indirekter Wettbewerb, ohne dass man im Grundspiel gegnerische Karten direkt verändert.
- **Glück:** Auch bei sinnvoller Strategie bleibt der Ausgang aufgrund der verdeckten Informationen und der Reihenfolge des Decks ungewiss.
- **Attraktivität:** Die Entscheidungen sind kurz und leicht zu verstehen, trotzdem entsteht durch das allmähliche Entdecken, Mengenbildung und die Schlussphase Spannung.

Als Inspiration für ein neues Spiel lassen sich insbesondere die Kombination aus begrenzter Information, gut sichtbaren Entscheidungen und überschaubarem strategischem Risiko sowie ein klarer Abschlussmechanismus untersuchen.

## 9. Andere Editionen

Die folgenden Editionen sind eigenständige Produkte bzw. Varianten und dürfen nicht mit den Grundregeln vermischt werden.

| Edition | Wesentlicher Unterschied |
|---|---|
| **SKYJO** | Klassisches Zahlenkartenspiel mit niedriger Gesamtpunktzahl als Ziel. |
| **SKYJO ACTION** | Ergänzende Stern- und Aktionskarten erlauben weitere Entscheidungen und stärkere Interaktion. Der Verlag beschreibt auch Kombinationen in waagerechten Reihen. Die Regeln zu Sonderkarten, Punktwerten und Zügen unterscheiden sich deshalb vom Grundspiel. |
| **SKYJO JUNIOR** | Für Kinder ab 4 Jahren, ca. 10 Minuten. Obstkarten und gleiche Gruppen stehen im Mittelpunkt. Hier soll man im Unterschied zum Original möglichst viele Punkte erzielen. |
| **SKYJO VOYAGE** | Reisefreundliche Ausgabe mit kleineren Karten und kompakter Verpackung; der Anbieter beschreibt dasselbe grundlegende Niedrigpunkt-Ziel wie beim Original. |

Für ACTION und JUNIOR existieren separate Originalanleitungen im Downloadbereich des Verlags [2]. Die vorliegende Recherche konzentriert sich auf das klassische Spiel, nicht auf vollständige Regeln sämtlicher Erweiterungen. VOYAGE wurde anhand der Herstellerbeschreibung erfasst, nicht durch einen vollständigen Editionsvergleich.

Quellen: [2], [11], [12], [13], [14], [15].

## 10. Hinweise für ein eigenständiges digitales Spiel

Dieser Abschnitt ist eine Entwicklungsorientierung für ein **eigenes** Kartenspiel aus demselben Genre, kein Implementierungsplan für eine 1:1-Kopie von SKYJO.

### Gestaltungsentscheidungen, die der Entwickler selbst treffen sollte

- Eigener Spieltitel, eigenes Thema, eigene Kartendarstellung, eigene Typografie und Benutzeroberfläche.
- Eigenes Verhältnis offener/verdeckt bekannter Informationen, eigene Rastergeometrie und Kartenverteilung.
- Eigene Möglichkeiten, Gruppen zu bilden oder Risiken abzusichern.
- Eigenständige Punkteregeln, Abschlussbedingungen, Start- und Gleichstandsregeln; mögliche zusätzliche Aktionen.
- Eigenes Verhältnis von Spieltempo, strategischer Tiefe, Glück und Wettbewerb. Das sollte erst durch Playtests festgelegt werden.

Ein möglicher origineller Ansatz wäre ein thematisches Kartenspiel über ein Forschungsteam, das eine Sammlung unbekannter Proben bewertet: Drei verschiedene Symbole können gemeinsam einen Satz bilden, und ein gemeinsamer Forschungsfortschritt bestimmt das Ende. Das wäre eine eigenständige Mechanik mit einem ähnlichen grundsätzlichen Reiz des Entdeckens und Optimierens, ohne die konkrete Spielstruktur des Referenzprodukts nachzubilden.

### Allgemeine technische Qualitätsanforderungen

Diese Empfehlungen sind unabhängig von der Wahl der Spielregeln:

- Eindeutige Zugzustände; klar darstellen, wer dran ist und welche Aktionen im jeweiligen Zustand verfügbar sind.
- Bei Mehrspielerpartien nur berechtigte Informationen an den Client übertragen; eine verdeckte Karte darf nicht schon im sichtbaren Client-Payload stehen.
- Eine serverseitig verbindliche Spielzustandsverwaltung verhindert gleichzeitige oder doppelte ungültige Züge.
- Karten eindeutig identifizieren, Bestände konsistent halten und zufällige Ziehvorgänge nachvollziehbar testen.
- Wertung mit nachvollziehbarer Aufschlüsselung; negative Werte und Gleichstände testen.
- Regelvarianten als klar gekennzeichnete Modi statt undokumentierter Abweichungen.
- Mobile Bedienbarkeit, Tastatursteuerung, gut lesbare Kontraste und Symbole, die nicht allein durch Farbe unterschieden werden müssen.
- Für Netzwerkpartien vorher definieren, wie Verbindungsabbrüche, Rejoins, Wartezeiten und Bots gehandhabt werden.
- Alle verwendeten Texte, Grafiken und Audioelemente selbst gestalten oder aus autorisierten Quellen beziehen.

## 11. Quellen

Alle URLs wurden am 31.12.2026 recherchiert. Die Nummern in diesem Bericht verweisen auf die folgenden Quellen. Die offiziellen Verlagsquellen haben für die Spielregeln Vorrang vor Community-Seiten und Rezensionen.

1. **Magilano – offizielle SKYJO-Spielanleitung (PDF).** Deutsch auf Seite 6–7, Englisch auf Seite 4–5, Materialübersicht auf der letzten Seite. Primärquelle für Ablauf, Rundenende, Verdopplung und Spaltenregel.  
   https://cdn.shopify.com/s/files/1/0019/1696/0881/files/SKYJO.pdf?v=1739260165
2. **Magilano – offizieller Downloadbereich.** Originalanleitungen zu SKYJO, SKYJO ACTION und SKYJO JUNIOR.  
   https://magilano.com/pages/download
3. **Magilano – SKYJO-Produktseite.** Spielerzahl, Alter, Dauer, Material und Spielziel.  
   https://magilano.com/products/skyjo
4. **BoardGameGeek – Skyjo (2015).** Autor, Erscheinungsjahr, Einordnung als Golf-verwandtes Kartenspiel.  
   https://boardgamegeek.com/boardgame/204135/skyjo
5. **Philibert – Magilano-Spielanleitung, Fassung 2021 (PDF).** Materialliste mit Kartenanzahlen, englische Regelfassung.  
   https://www.philibertnet.com/en/product/attachment/5943
6. **Punktetafel – Skyjo-Spielregeln.** Sekundärquelle zur Kartenverteilung und Wertungsübersicht.  
   https://punktetafel.at/skyjo/regeln
7. **Kantonsschule am Burggraben – Scan der deutschen SKYJO-Originalanleitung.** Zusätzlicher Abgleich der deutschsprachigen Regeln.  
   https://www.ksbg.ch/fileadmin/kundendaten/Portraet/Bibliothek/Skyjo_Spielanleitung.pdf
8. **Triple S Games – How to play Skyjo.** Unabhängige Regelerklärung, auch zur Schlussphase.  
   https://www.youtube.com/watch?v=I5tQDPW30yw
9. **64 Ounce Games – Skyjo Rules.** Weitere unabhängige Erläuterung der Zugoptionen.  
   https://www.64ouncegames.com/pages/skyjo-rules
10. **Skyjo.co.uk – How scoring works in Skyjo.** Nicht offizielle Erläuterung der Punkteabrechnung.  
    https://skyjo.co.uk/rules/scoring
11. **Magilano – SKYJO ACTION (Produktseite).**  
    https://magilano.com/products/skyjo-action
12. **Magilano – SKYJO ACTION (offizielle Anleitung, PDF).**  
    https://cdn.shopify.com/s/files/1/0019/1696/0881/files/SKYJO_ACTION.pdf?v=1739260284
13. **Magilano – SKYJO JUNIOR (Produktseite).**  
    https://magilano.com/en/products/skyjo-junior
14. **Magilano – SKYJO JUNIOR (offizielle Anleitung, PDF).**  
    https://cdn.shopify.com/s/files/1/0019/1696/0881/files/Spielregel_SKYJO_Junior_ML.pdf?v=1761913461
15. **Magilano – SKYJO VOYAGE (Produktbeschreibung).**  
    https://magilano.com/products/magilano-skyjo-voyage

---

**Fazit:** Die entscheidenden Eigenschaften des Originals sind die Kombination aus verdeckten und offenen Karteninformationen, leicht verständlichen Zahlenwerten, verpflichtender Gruppenentfernung, einem risikoabhängigen Rundenschluss und einer rundenübergreifenden Niedrigpunkt-Wertung. Bei einer eigenständigen digitalen Spielentwicklung sind insbesondere die daraus entstehenden Spannungs- und Entscheidungsmechanismen interessant, nicht die Nachbildung des Originalprodukts.
