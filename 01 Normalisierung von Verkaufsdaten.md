[← Inhaltsverzeichnis](README.md)

# 1 Normalisierung von Verkaufsdaten

Dieses Kapitel ist die Grundlage für alle weiteren: Aus der Rohdatentabelle (0NF) entwickeln wir Schritt für Schritt die Tabellen in dritter Normalform, aus denen später ER-Modell ([Kapitel 2](02%20ER-Modell%20und%20EER-Modell.md)) und Datenbank ([Kapitel 4 bis 7](04%20Datenbank%20erstellen.md)) entstehen. Die Rohdaten sind die Tabelle `LF8.1_Aufgabe_Normalisierung.xlsx` (Spalten Kunde, Anschrift, Geburtsdatum Kunde, Artikel, Gesamtpreis, Verkaufsabteilung, neun Zeilen).

## A1.1 Rohdaten sichern und Datenprobleme markieren

**Aufgabe:** Die Rohdaten unverändert als 0NF sichern, Sammelfelder, zusammengesetzte Angaben, uneinheitliche Schreibweisen und auffällige Werte markieren und eine Prüfliste anlegen, die sichere Korrekturen von fachlich zu klärenden Punkten trennt.

**Lösung, unveränderte Ausgangstabelle (0NF).** Die Geburtsdaten stehen in der Excel-Datei als Seriennummer, wir geben sie hier unverändert an. Zeilenumbrüche innerhalb einer Zelle sind mit `/` dargestellt.

| Zeile | Kunde | Anschrift | Geburtsdatum Kunde | Artikel | Gesamtpreis | Verkaufsabteilung |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | Blotzek, Ulrich | 59823 Arnsberg, Großkopf 4 - Deutschland | 22194 | 1x Tastatur - Logitech - Schweiz á 20 € | 20 | Lars Kramer - Deutschland |
| 3 | Peter Schatter | 89176 Augsburg, Försterstrasse 56 - Deutschland | 29221 | 3x Maus - Logitech - Schweiz á 10 € | 30 | Sabine Hellberg - Deutschland |
| 4 | Albert Wojack | 12234 Berlin, Westendstrasse 92, Deutschland | 20255 | 1x Drucker - Hawlett Packard - USA á 300 Euro | 300 | Kramer, Lars |
| 5 | Veera Virtanen | 2150 Espoo, Oyi Keilasatama 21 - Finnland | 33968 | 2x Maus - Logitech - Schweiz je 10,00 € | 20 | Alwin Sommer, Finnland |
| 6 | Ahvo Hämäläinen | 30100 Forssa, Tapulikuja 56 - Finnland | 28238 | 2x Monitor - Sony - Japan - Stückpreis 500,00 | 1000 | Sommer, Alwin - Finnland |
| 7 | Fenna Huisman | 1315 Almere, Spoordreef 87 - Niederlande | 26162 | 2x Festplatte - Maxtor - USA á 400,00 / 1x Tastatur - Logitech - Schweiz für 20 Euro | 820 | Kaufhold, Sabine - Holland |
| 8 | Lieke Prins | 4600 Bergen op Zoom, Noordgeest 21 - Niederlande | 31905 | 1x Notebook - Medion - Deutschland Stück für je 2.500 Euro | 2500 | Peter Michel - Niederlande |
| 9 | Paula David | 9020 Klagenfurt, Murielstrasse 47 - Österreich | 25589 | 5x Monitor - SONY - Japan - á 500.00 € | 2500 | Pranzner, Alois - Östereich |
| 10 | Joseph Hardiff | 9020 Klagenfurt, Bahnhofstrasse 139 - Österreich | 22867 | 2x Maus - Logitech - Schweiz je 10 Euro / 2x Tastatur - Logitech - Schweiz je 20 Euro | 20,00 € / 40,00 € | Lesser, Martin, Österreich |

**Lösungsweg:** Wir haben jede Spalte auf Atomarität (ein Wert pro Zelle), einheitliche Schreibweise und Plausibilität geprüft. Die Zelle nennt Spalte und Zeile der Tabelle (Zeile 1 ist die Kopfzeile). Eine Schreibweise darf man vereinheitlichen, fehlende Fakten darf man nicht erfinden. Deshalb trennt die Prüfliste "sichere Korrektur" von "fachlich klären".

**Prüfliste:**

| Nr | Zelle | Problem | Art | Geplante Behandlung |
| --- | --- | --- | --- | --- |
| 1 | A2 | Nachname vor Vorname ("Blotzek, Ulrich"), in den übrigen Zeilen steht der Vorname vor dem Nachnamen | sichere Korrektur | Vor- und Nachname in getrennte Spalten, einheitliche Reihenfolge |
| 2 | B2 bis B10 | Mehrere Angaben in einer Spalte (PLZ, Ort, Straße, Land) | sichere Korrektur | In plz, city, street und country trennen |
| 3 | D2 bis D10 | Anzahl, Artikel und Preis stehen in einer Spalte | sichere Korrektur | In article, qty und unit_price trennen |
| 4 | D2 bis D10 | Hersteller und Herstellerland stehen ebenfalls im Text, immer in der Reihenfolge Artikel, Hersteller, Land | sichere Korrektur | In manufacturer und manufacturer_country trennen |
| 5 | D7, D10 | Sammelfeld: zwei Artikel in einer Zelle (D7 Festplatte und Tastatur, D10 Maus und Tastatur), getrennt durch Zeilenumbruch | sichere Korrektur | Jede Artikelposition bekommt eine eigene Zeile (kommt in A1.2) |
| 6 | D2 bis D10 | Preisangaben uneinheitlich: "á 20 €", "je 10,00 €", "300 Euro", "Stückpreis 500,00", "500.00 €", "2.500 Euro". Punkt und Komma gemischt, Währung mal Zeichen, mal Wort, in D6 gar keine | sichere Korrektur | Auf eine Zahl mit zwei Nachkommastellen vereinheitlichen, Währung einmal festlegen |
| 7 | D6 | Keine Währung angegeben ("Stückpreis 500,00") | fachlich klären | Annahme Euro wie in den übrigen Zeilen, aber als Annahme dokumentieren und nicht stillschweigend ergänzen |
| 8 | D4, D9 | Herstellername uneinheitlich: "Hawlett Packard" (vermutlicher Tippfehler) und "SONY" in D9 statt "Sony" wie in D6 | sichere Korrektur | Schreibweise vereinheitlichen (Hewlett Packard, Sony) |
| 9 | E10 | Gesamtpreis enthält zwei Werte (20,00 € und 40,00 €) als Text, nämlich die Positionsbeträge statt eines Gesamtbetrags. Alle anderen Zeilen enthalten eine Zahl | fachlich klären | Prüfen, ob der Gesamtbetrag 60 gemeint ist. Gesamt- und Positionsbetrag nicht verwechseln |
| 10 | F2 bis F10 | Verkaufsabteilung enthält Person und Land in einer Zelle, mit wechselndem Trennzeichen ("Lars Kramer - Deutschland", "Sommer, Alwin - Finnland", "Alwin Sommer, Finnland") | sichere Korrektur | In Vorname, Nachname und Land des Verkäufers trennen |
| 11 | F4, F2 | Dieselbe Person in zwei Schreibweisen: "Kramer, Lars" (F4, ohne Land) und "Lars Kramer - Deutschland" (F2). Entsprechend Sommer in F5 und F6 | fachlich klären | Es gibt vermutlich eine Person, aber ob es dieselbe ist, steht nicht in den Daten. Als Annahme dokumentieren |
| 12 | F7, F9, B7 | Ländernamen uneinheitlich: "Holland" (F7) statt "Niederlande" wie in B7, "Östereich" (F9) als Tippfehler statt "Österreich" | sichere Korrektur | Auf Niederlande und Österreich vereinheitlichen |
| 13 | B5, B7, B8 | PLZ nicht vollständig laut Landesformat: 2150 (Finnland hat fünf Stellen), 1315 und 4600 (Niederlande: vier Ziffern plus zwei Buchstaben) | fachlich klären | Nicht ergänzen, weil fehlende Fakten nicht erfunden werden dürfen. Als offene Punkte notieren |
| 14 | B4 | Anschrift mit anderem Trennzeichen: "Berlin, Westendstrasse 92, Deutschland" statt "... - Deutschland" | sichere Korrektur | Beim Zerlegen (Punkt 2) mit beachten |
| 15 | gesamt | Es gibt keine Verkaufs-ID, kein Verkaufsdatum und keine Kunden-ID, nur Namen | fachlich klären | IDs für Verkauf und Kunde ergänzen wir in A1.2 und A1.4, ein Verkaufsdatum steht nirgends in den Daten und darf nicht erfunden werden |

**Begründung für zwei Korrekturentscheidungen:**

1. **Schreibweisen vereinheitlichen (Punkt 12):** "Holland" und "Östereich" korrigieren wir auf "Niederlande" und "Österreich". Beides ist eine sichere Korrektur, weil die Zeilen in den anderen Spalten die richtige Schreibweise zeigen (Niederlande in B7, Österreich in B9). Es gehen keine Informationen verloren, und ohne die Korrektur würde dasselbe Land später als zwei verschiedene Länder gespeichert.
2. **Fehlende Währung nicht ergänzen (Punkt 7):** In D6 steht "Stückpreis 500,00" ohne Währung. Alle anderen Preise sind in Euro, trotzdem tragen wir Euro nicht stillschweigend ein. Es ist eine Annahme und kein Fakt aus den Daten, und fehlende Fakten dürfen wir nicht erfinden. Wir führen sie als offene Annahme.

**Ergebnis:** Die 0NF ist unverändert erhalten, die Prüfliste enthält 15 konkrete Beobachtungen mit Zelle, Problem und geplanter Behandlung, getrennt nach sicherer Korrektur und fachlicher Klärung.

## A1.2 Erste Normalform herstellen

**Aufgabe:** Eine 1NF-Tabelle mit atomaren Spalten erzeugen, für jede Artikelposition eine eigene Zeile anlegen (die zum Verkauf gehörenden Angaben werden wiederholt) und eine Verkaufs-ID sowie eine Positionsnummer ergänzen. Begründen, warum die Kombination beider Werte eine Position eindeutig bestimmt.

**Lösung:** Grundlage sind die Rohdaten mit den sicheren Korrekturen aus A1.1. Aus den neun Verkäufen werden elf Positionen, weil Verkauf 6 (Festplatte und Tastatur) und Verkauf 9 (Maus und Tastatur) je zwei Artikel enthalten. Die Verkaufs-ID haben wir in der Reihenfolge der Rohdaten vergeben (1 bis 9).

| sale_id | position_no | customer_surname | customer_name | birthdate | plz | city | street | country | salesperson_surname | salesperson_name | salesperson_country | article | manufacturer | manufacturer_country | qty | unit_price | total_price |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1 | Blotzek | Ulrich | 1960-10-05 | 59823 | Arnsberg | Großkopf 4 | Deutschland | Kramer | Lars | Deutschland | Tastatur | Logitech | Schweiz | 1 | 20,00 | 20,00 |
| 2 | 1 | Schatter | Peter | 1980-01-01 | 89176 | Augsburg | Försterstrasse 56 | Deutschland | Hellberg | Sabine | Deutschland | Maus | Logitech | Schweiz | 3 | 10,00 | 30,00 |
| 3 | 1 | Wojack | Albert | 1955-06-15 | 12234 | Berlin | Westendstrasse 92 | Deutschland | Kramer | Lars | (offen) | Drucker | Hewlett Packard | USA | 1 | 300,00 | 300,00 |
| 4 | 1 | Virtanen | Veera | 1992-12-30 | 2150 | Espoo | Oyi Keilasatama 21 | Finnland | Sommer | Alwin | Finnland | Maus | Logitech | Schweiz | 2 | 10,00 | 20,00 |
| 5 | 1 | Hämäläinen | Ahvo | 1977-04-23 | 30100 | Forssa | Tapulikuja 56 | Finnland | Sommer | Alwin | Finnland | Monitor | Sony | Japan | 2 | 500,00 | 1000,00 |
| 6 | 1 | Huisman | Fenna | 1971-08-17 | 1315 | Almere | Spoordreef 87 | Niederlande | Kaufhold | Sabine | Niederlande | Festplatte | Maxtor | USA | 2 | 400,00 | 820,00 |
| 6 | 2 | Huisman | Fenna | 1971-08-17 | 1315 | Almere | Spoordreef 87 | Niederlande | Kaufhold | Sabine | Niederlande | Tastatur | Logitech | Schweiz | 1 | 20,00 | 820,00 |
| 7 | 1 | Prins | Lieke | 1987-05-08 | 4600 | Bergen op Zoom | Noordgeest 21 | Niederlande | Michel | Peter | Niederlande | Notebook | Medion | Deutschland | 1 | 2500,00 | 2500,00 |
| 8 | 1 | David | Paula | 1970-01-21 | 9020 | Klagenfurt | Murielstrasse 47 | Österreich | Pranzner | Alois | Österreich | Monitor | Sony | Japan | 5 | 500,00 | 2500,00 |
| 9 | 1 | Hardiff | Joseph | 1962-08-09 | 9020 | Klagenfurt | Bahnhofstrasse 139 | Österreich | Lesser | Martin | Österreich | Maus | Logitech | Schweiz | 2 | 10,00 | 60,00 (Annahme) |
| 9 | 2 | Hardiff | Joseph | 1962-08-09 | 9020 | Klagenfurt | Bahnhofstrasse 139 | Österreich | Lesser | Martin | Österreich | Tastatur | Logitech | Schweiz | 2 | 20,00 | 60,00 (Annahme) |

**Lösungsweg, Annahmen und offene Punkte:**

- Alle Preise sind Euro. In den Rohdaten steht die Währung nicht überall (Punkt 7), deshalb steht sie nicht in der Tabelle.
- `total_price` ist der Gesamtbetrag des ganzen Verkaufs und wird deshalb bei jeder Position des Verkaufs wiederholt (Verkauf 6: 2 mal 400 plus 20 gleich 820). Bei Verkauf 9 standen in den Rohdaten die Positionsbeträge 20 und 40 statt eines Gesamtbetrags (Punkt 9). Wir nehmen 60 als Gesamtbetrag an, das müsste fachlich bestätigt werden.
- `salesperson_country` bei Verkauf 3 ist offen: In den Rohdaten steht dort nur "Kramer, Lars" ohne Land (Punkt 11). Ob es dieselbe Person wie in Verkauf 1 ist, steht nicht in den Daten, deshalb tragen wir Deutschland in dieser Tabelle nicht ein.
- Die PLZ bleiben unverändert, auch die unvollständigen (Punkt 13). Sie sind Text, keine Zahl.
- Ein Verkaufsdatum gibt es in den Daten nicht (Punkt 15), es steht deshalb nicht in der Tabelle.

| Attribut | Bedeutung |
| --- | --- |
| `sale_id` | Nummer des Verkaufs (Teil des Schlüssels) |
| `position_no` | Nummer der Position innerhalb eines Verkaufs (Teil des Schlüssels) |
| `customer_surname`, `customer_name`, `birthdate` | Kundendaten |
| `plz`, `city`, `street`, `country` | Anschrift des Kunden, aus einer Zelle in vier Werte zerlegt |
| `salesperson_surname`, `salesperson_name`, `salesperson_country` | Verkäufer, aus der Zelle "Verkaufsabteilung" zerlegt |
| `article` | Artikelbezeichnung |
| `manufacturer`, `manufacturer_country` | Hersteller und dessen Land |
| `qty` | Anzahl des Artikels in der Position |
| `unit_price` | Einzelpreis des Artikels |
| `total_price` | Gesamtbetrag des Verkaufs |

**Schlüsselbegründung:** Der Primärschlüssel ist der zusammengesetzte Schlüssel aus (`sale_id`, `position_no`). Keiner der beiden Werte reicht allein: `sale_id` kommt bei Verkauf 6 und 9 jeweils zweimal vor, und `position_no` ist in jedem Verkauf wieder 1, kommt also mehrfach vor. Erst die Kombination ist in jeder Zeile einmalig, zum Beispiel (6, 1) und (6, 2). Einen natürlichen Schlüssel aus den Daten gibt es nicht, weil Kunde, Artikel oder Anschrift mehrfach auftauchen (zum Beispiel die Logitech Maus in Verkauf 2, 4 und 9).

**Ergebnis:** 9 Verkäufe in den Rohdaten, 2 davon mit zwei Artikeln, ergeben 11 Positionen, die Tabelle hat 11 Zeilen. Jede Zelle enthält einen Wert, und jede Position ist über (`sale_id`, `position_no`) eindeutig identifizierbar.

## A1.3 Zweite Normalform entwickeln

**Aufgabe:** Die funktionalen Abhängigkeiten der 1NF notieren, Angaben markieren, die nur von einem Teil des zusammengesetzten Schlüssels abhängen (Teilabhängigkeiten), und Verkaufsvorgang und Position in zwei Tabellen trennen.

**Lösung, Abhängigkeitsübersicht:** Ausgangspunkt ist die 1NF-Tabelle mit dem Schlüssel (`sale_id`, `position_no`).

| Bestimmer | bestimmt | Art |
| --- | --- | --- |
| `sale_id` | `customer_surname`, `customer_name`, `birthdate`, `plz`, `city`, `street`, `country` | Teilabhängigkeit (Kundenangaben gelten für den ganzen Verkauf) |
| `sale_id` | `salesperson_surname`, `salesperson_name`, `salesperson_country` | Teilabhängigkeit (ein Verkauf hat einen Verkäufer) |
| `sale_id` | `total_price` | Teilabhängigkeit (Gesamtbetrag gehört zum ganzen Verkauf) |
| (`sale_id`, `position_no`) | `article`, `manufacturer`, `manufacturer_country`, `qty`, `unit_price` | volle Abhängigkeit (die Position bestimmt, welcher Artikel in welcher Menge und zu welchem Preis verkauft wurde) |

**Begründung:** Bei Verkauf 6 und 9 stehen Kunde, Verkäufer und Gesamtbetrag in beiden Zeilen identisch, obwohl sich nur die Position ändert. Sie hängen also nur von `sale_id` ab, nicht von `position_no` und damit nicht vom gesamten Schlüssel. Das verletzt die 2NF. Weitere Abhängigkeiten, die wir erst in A1.4 auflösen und hier bewusst stehen lassen:

- `article` bestimmt `manufacturer`, und `manufacturer` bestimmt `manufacturer_country` (Artikel zu Hersteller zu Land).
- `plz` bestimmt `city` (der Ort ergibt sich aus der PLZ, hier aber nur mit Vorsicht, weil die PLZ nicht überall vollständig ist).
- Ein Kunde bestimmt Geburtsdatum und Anschrift (der Kunde hat noch keine eigene ID).

**Tabellenentwurf in 2NF.** Tabelle `Verkauf`, Primärschlüssel `sale_id`:

| sale_id | customer_surname | customer_name | birthdate | plz | city | street | country | salesperson_surname | salesperson_name | salesperson_country | total_price |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Blotzek | Ulrich | 1960-10-05 | 59823 | Arnsberg | Großkopf 4 | Deutschland | Kramer | Lars | Deutschland | 20,00 |
| 2 | Schatter | Peter | 1980-01-01 | 89176 | Augsburg | Försterstrasse 56 | Deutschland | Hellberg | Sabine | Deutschland | 30,00 |
| 3 | Wojack | Albert | 1955-06-15 | 12234 | Berlin | Westendstrasse 92 | Deutschland | Kramer | Lars | (offen) | 300,00 |
| 4 | Virtanen | Veera | 1992-12-30 | 2150 | Espoo | Oyi Keilasatama 21 | Finnland | Sommer | Alwin | Finnland | 20,00 |
| 5 | Hämäläinen | Ahvo | 1977-04-23 | 30100 | Forssa | Tapulikuja 56 | Finnland | Sommer | Alwin | Finnland | 1000,00 |
| 6 | Huisman | Fenna | 1971-08-17 | 1315 | Almere | Spoordreef 87 | Niederlande | Kaufhold | Sabine | Niederlande | 820,00 |
| 7 | Prins | Lieke | 1987-05-08 | 4600 | Bergen op Zoom | Noordgeest 21 | Niederlande | Michel | Peter | Niederlande | 2500,00 |
| 8 | David | Paula | 1970-01-21 | 9020 | Klagenfurt | Murielstrasse 47 | Österreich | Pranzner | Alois | Österreich | 2500,00 |
| 9 | Hardiff | Joseph | 1962-08-09 | 9020 | Klagenfurt | Bahnhofstrasse 139 | Österreich | Lesser | Martin | Österreich | 60,00 (Annahme) |

Tabelle `Position`, Primärschlüssel (`sale_id`, `position_no`), `sale_id` ist zugleich Fremdschlüssel auf `Verkauf`:

| sale_id (PK, FK) | position_no (PK) | article | manufacturer | manufacturer_country | qty | unit_price |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1 | Tastatur | Logitech | Schweiz | 1 | 20,00 |
| 2 | 1 | Maus | Logitech | Schweiz | 3 | 10,00 |
| 3 | 1 | Drucker | Hewlett Packard | USA | 1 | 300,00 |
| 4 | 1 | Maus | Logitech | Schweiz | 2 | 10,00 |
| 5 | 1 | Monitor | Sony | Japan | 2 | 500,00 |
| 6 | 1 | Festplatte | Maxtor | USA | 2 | 400,00 |
| 6 | 2 | Tastatur | Logitech | Schweiz | 1 | 20,00 |
| 7 | 1 | Notebook | Medion | Deutschland | 1 | 2500,00 |
| 8 | 1 | Monitor | Sony | Japan | 5 | 500,00 |
| 9 | 1 | Maus | Logitech | Schweiz | 2 | 10,00 |
| 9 | 2 | Tastatur | Logitech | Schweiz | 2 | 20,00 |

**Ergebnis:** `Verkauf` hat 9 Zeilen (ein Verkauf je Zeile), `Position` hat 11 Zeilen wie die 1NF. Kein Nichtschlüsselattribut hängt mehr nur von einem Teil des zusammengesetzten Schlüssels ab. Die Kundenangaben von Verkauf 6 und 9 stehen jetzt nur noch einmal in `Verkauf` statt doppelt. Transitive Abhängigkeiten sind noch vorhanden und folgen im nächsten Schritt. Die offenen Annahmen aus A1.2 (Gesamtbetrag Verkauf 9, Verkäufer-Land Verkauf 3) gelten unverändert.

## A1.4 Dritte Normalform entwickeln

**Aufgabe:** Die 2NF-Tabellen auf transitive Abhängigkeiten prüfen, Kunden-, Verkäufer-, Artikel- und Herstellerdaten auslagern, für jede Tabelle Schlüssel, Attribute und Aufgabe dokumentieren und die Zerlegung begründen.

**Lösung, transitive Abhängigkeiten:**

| Kette | Folge |
| --- | --- |
| `sale_id` bestimmt den Kunden, der Kunde bestimmt Kundenangaben (Name, Geburtsdatum, Anschrift) | Kunde bekommt eine eigene Tabelle mit `customer_id` |
| `sale_id` bestimmt den Verkäufer, der Verkäufer bestimmt Verkäuferangaben (Name, Land) | Verkäufer bekommt eine eigene Tabelle mit `salesperson_id` |
| (`sale_id`, `position_no`) bestimmt `article_id`, der Artikel bestimmt Bezeichnung und Einzelpreis | Artikel bekommt eine eigene Tabelle mit `article_id` |
| `article_id` bestimmt den Hersteller, der Hersteller bestimmt Herstellername und Herstellerland | Hersteller bekommt eine eigene Tabelle mit `manufacturer_id` |

**Tabellenstruktur in 3NF** (PK = Primärschlüssel, FK = Fremdschlüssel). Sie ist identisch mit dem Tabellenschema in `sql/01_struktur.sql` ([Kapitel 5](05%20Tabellen%20erstellen.md)):

| Tabelle | Schlüssel | Attribute | Aufgabe |
| --- | --- | --- | --- |
| `Kunde` | `customer_id` (PK) | `surname`, `name`, `birthdate`, `plz`, `city`, `street`, `country` | Stammdaten eines Kunden, jeder Kunde genau einmal |
| `Verkaeufer` | `salesperson_id` (PK) | `surname`, `name`, `country` | Stammdaten eines Verkäufers |
| `Hersteller` | `manufacturer_id` (PK) | `name`, `country` | Stammdaten eines Herstellers mit seinem Land |
| `Artikel` | `article_id` (PK), `manufacturer_id` (FK) | `article`, `unit_price` | Stammdaten eines Artikels, verweist auf den Hersteller |
| `Verkauf` | `sale_id` (PK), `customer_id` (FK), `salesperson_id` (FK) | `total_price` | Ein Verkaufsvorgang mit Kunde, Verkäufer und Gesamtbetrag |
| `Position` | (`sale_id`, `position_no`) (PK), `sale_id` (FK), `article_id` (FK) | `qty` | Eine Zeile des Verkaufs: welcher Artikel in welcher Menge |

Beziehungen: Ein Kunde hat viele Verkäufe, ein Verkäufer betreut viele Verkäufe, ein Verkauf hat viele Positionen, ein Artikel steht in vielen Positionen, ein Hersteller liefert viele Artikel.

**Die Tabellen mit Daten** (sie entsprechen den Daten in `sql/03_testdaten.sql` ohne die eigenen Testartikel):

`Kunde`

| customer_id | surname | name | birthdate | plz | city | street | country |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Blotzek | Ulrich | 1960-10-05 | 59823 | Arnsberg | Großkopf 4 | Deutschland |
| 2 | Schatter | Peter | 1980-01-01 | 89176 | Augsburg | Försterstrasse 56 | Deutschland |
| 3 | Wojack | Albert | 1955-06-15 | 12234 | Berlin | Westendstrasse 92 | Deutschland |
| 4 | Virtanen | Veera | 1992-12-30 | 2150 | Espoo | Oyi Keilasatama 21 | Finnland |
| 5 | Hämäläinen | Ahvo | 1977-04-23 | 30100 | Forssa | Tapulikuja 56 | Finnland |
| 6 | Huisman | Fenna | 1971-08-17 | 1315 | Almere | Spoordreef 87 | Niederlande |
| 7 | Prins | Lieke | 1987-05-08 | 4600 | Bergen op Zoom | Noordgeest 21 | Niederlande |
| 8 | David | Paula | 1970-01-21 | 9020 | Klagenfurt | Murielstrasse 47 | Österreich |
| 9 | Hardiff | Joseph | 1962-08-09 | 9020 | Klagenfurt | Bahnhofstrasse 139 | Österreich |

`Verkaeufer`

| salesperson_id | surname | name | country |
| --- | --- | --- | --- |
| 1 | Kramer | Lars | Deutschland |
| 2 | Hellberg | Sabine | Deutschland |
| 3 | Sommer | Alwin | Finnland |
| 4 | Kaufhold | Sabine | Niederlande |
| 5 | Michel | Peter | Niederlande |
| 6 | Pranzner | Alois | Österreich |
| 7 | Lesser | Martin | Österreich |

`Hersteller`

| manufacturer_id | name | country |
| --- | --- | --- |
| 1 | Logitech | Schweiz |
| 2 | Hewlett Packard | USA |
| 3 | Sony | Japan |
| 4 | Maxtor | USA |
| 5 | Medion | Deutschland |

`Artikel`

| article_id | manufacturer_id | article | unit_price |
| --- | --- | --- | --- |
| 1 | 1 | Tastatur | 20,00 |
| 2 | 1 | Maus | 10,00 |
| 3 | 2 | Drucker | 300,00 |
| 4 | 3 | Monitor | 500,00 |
| 5 | 4 | Festplatte | 400,00 |
| 6 | 5 | Notebook | 2500,00 |

`Verkauf`

| sale_id | customer_id | salesperson_id | total_price |
| --- | --- | --- | --- |
| 1 | 1 | 1 | 20,00 |
| 2 | 2 | 2 | 30,00 |
| 3 | 3 | 1 | 300,00 |
| 4 | 4 | 3 | 20,00 |
| 5 | 5 | 3 | 1000,00 |
| 6 | 6 | 4 | 820,00 |
| 7 | 7 | 5 | 2500,00 |
| 8 | 8 | 6 | 2500,00 |
| 9 | 9 | 7 | 60,00 |

`Position`

| sale_id | position_no | article_id | qty |
| --- | --- | --- | --- |
| 1 | 1 | 1 | 1 |
| 2 | 1 | 2 | 3 |
| 3 | 1 | 3 | 1 |
| 4 | 1 | 2 | 2 |
| 5 | 1 | 4 | 2 |
| 6 | 1 | 5 | 2 |
| 6 | 2 | 1 | 1 |
| 7 | 1 | 6 | 1 |
| 8 | 1 | 4 | 5 |
| 9 | 1 | 2 | 2 |
| 9 | 2 | 1 | 2 |

**Begründung der Zerlegung:**

1. **Kunde auslagern:** Die Kundenangaben hingen in der 2NF noch am Verkauf. Kauft derselbe Kunde zweimal, stünden Name, Geburtsdatum und Anschrift doppelt, und eine Änderung der Anschrift müsste an mehreren Stellen erfolgen. Jetzt steht jeder Kunde einmal in `Kunde`, `Verkauf` verweist nur mit `customer_id` darauf.
2. **Hersteller von Artikel trennen:** `article_id` bestimmt den Hersteller, und der bestimmt das Herstellerland. Das ist eine transitive Abhängigkeit. Das Land gehört zum Hersteller, nicht zum Artikel. Logitech kommt bei zwei Artikeln vor (Tastatur, Maus), und die Schweiz stünde sonst bei jedem davon.
3. **Verkäufer auslagern:** Alwin Sommer steht bei Verkauf 4 und 5. Als eigene Tabelle steht er einmal da, auch sein Land.
4. **Artikel auslagern:** Die Position muss nur wissen, welcher Artikel in welcher Menge verkauft wurde. Bezeichnung und Preis hängen am Artikel.

**Entscheidungen und Abweichungen von der strengen Lehre:**

- **Keine Ländertabelle:** Ein Land hätte nur eine ID und einen Namen, ohne weitere fachliche Attribute. Das wäre eine Tabelle mit einer ID und einem Einzelwert. Deshalb bleibt `country` ein Attribut in `Kunde`, `Verkaeufer` und `Hersteller`.
- **Keine eigene Orts-Tabelle, bewusst:** In `Kunde` hängt `city` von (`plz`, `country`) ab, nicht direkt vom Kunden. Das ist eine transitive Abhängigkeit, `Kunde` ist deshalb streng genommen nicht in 3NF. Das ist Absicht: Für unseren Anwendungsfall (neun Kunden, nur bei Kunde 8 und 9 derselbe Ort) bringt eine eigene Tabelle mehr Aufwand als Nutzen. Jede Abfrage nach der Anschrift bräuchte einen zusätzlichen JOIN, und die Änderungsanomalie, die die 3NF verhindern soll, betrifft hier genau einen Ort. Dazu kommt, dass die PLZ teils unvollständig sind (Punkt 13 der Prüfliste), eine Orts-Tabelle würde diese fragwürdigen Werte zum Schlüsselbestandteil machen. Dass wir die strenge Form trotzdem umsetzen können, zeigt der Abschnitt "Strenge 3NF-Variante mit Tabelle Ort" weiter unten.
- **`unit_price` in `Artikel`:** In den Daten hat jeder Artikel immer denselben Preis (Maus 10, Tastatur 20, Monitor 500), also hängt der Preis am Artikel. Fachlich wäre ein Preis zum Verkaufszeitpunkt in `Position` besser, weil sich ein Listenpreis ändern kann. Das ist eine offene Annahme (siehe A1.5).
- **Lars Kramer bei Verkauf 3:** Wir nehmen an, dass es dieselbe Person ist wie bei Verkauf 1, deshalb gibt es nur einen Datensatz "Kramer, Lars" mit Land Deutschland. Das steht so nicht in den Rohdaten (Punkt 11 der Prüfliste).
- **`total_price`** ist rechnerisch die Summe aus Menge mal Preis und damit eine Redundanz. Bei Verkauf 9 ergibt 2 mal 10 plus 2 mal 20 gleich 60, das bestätigt unsere Annahme aus A1.2. Das Attribut bleibt vorerst, damit nichts aus den Rohdaten fehlt.

**Strenge 3NF-Variante mit Tabelle Ort:** So sähe das Modell aus, wenn wir die Abhängigkeit (`plz`, `country`) bestimmt `city` auflösen. Ort und Land wandern in eine eigene Tabelle `Ort`, `Kunde` verweist nur noch mit `ort_id` darauf. Die übrigen fünf Tabellen bleiben unverändert.

| Tabelle | Schlüssel | Attribute | Aufgabe |
| --- | --- | --- | --- |
| `Ort` | `ort_id` (PK), (`plz`, `country`) eindeutig | `city` | Jeder Ort genau einmal, PLZ nur zusammen mit dem Land eindeutig |
| `Kunde` | `customer_id` (PK), `ort_id` (FK) | `surname`, `name`, `birthdate`, `street` | Kunde ohne Ortsangaben, Ort über den Fremdschlüssel |

Warum das 3NF ist: In `Ort` hängt `city` von (`plz`, `country`) ab, und das ist selbst ein Schlüsselkandidat (abgesichert mit `UNIQUE`). Eine Abhängigkeit von einem Schlüsselkandidaten ist keine transitive Abhängigkeit. In `Kunde` bestimmt kein Nichtschlüsselattribut mehr ein anderes. Aus neun Kundenzeilen werden acht Orte, weil Kunde 8 und 9 beide in 9020 Klagenfurt wohnen. Ändert sich der Ortsname, ändern wir ihn genau einmal.

**SQL-Statement** (vollständig in [sql/05_variante_3nf.sql](sql/05_variante_3nf.sql), eigene Testdatenbank `lf8_3nf`, nicht Teil von `lf8`):

```sql
CREATE TABLE Ort (
    ort_id  INT         NOT NULL AUTO_INCREMENT,
    plz     VARCHAR(10) NOT NULL,
    city    VARCHAR(80) NOT NULL,
    country VARCHAR(50) NOT NULL,
    PRIMARY KEY (ort_id),
    CONSTRAINT uq_ort_plz_land UNIQUE (plz, country)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Kunde (
    customer_id INT          NOT NULL AUTO_INCREMENT,
    surname     VARCHAR(50)  NOT NULL,
    name        VARCHAR(50)  NOT NULL,
    birthdate   DATE         NOT NULL,
    street      VARCHAR(100),
    ort_id      INT          NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_kunde_ort FOREIGN KEY (ort_id) REFERENCES Ort (ort_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SELECT k.customer_id, k.surname, o.plz, o.city, o.country
FROM Kunde k JOIN Ort o ON o.ort_id = k.ort_id ORDER BY k.customer_id;

-- Gegentest: denselben Ort ein zweites Mal anlegen
INSERT INTO Ort (plz, city, country) VALUES ('9020','Klagenfurt am Wörthersee','Österreich');
```

**Beschreibung:** Wir haben die Variante am 03.12.2026 in einem eigenen Wegwerf-Container (MySQL 8.4.11) ausgeführt, nicht in unserer Datenbank `lf8`. Erst `Ort` mit acht Orten, dann `Kunde` mit den neun Kunden, danach setzt der JOIN die Anschrift wieder zusammen. Der Gegentest zeigt, dass die `UNIQUE`-Regel einen doppelten Ort verhindert.

**Ergebnis** (Ausgabe mit `mysql -t -vv`, gekürzt):

```
Query OK, 8 rows affected
Records: 8  Duplicates: 0  Warnings: 0

Query OK, 9 rows affected
Records: 9  Duplicates: 0  Warnings: 0

+-------------+---------------+-------+----------------+-------------+
| customer_id | surname       | plz   | city           | country     |
+-------------+---------------+-------+----------------+-------------+
|           1 | Blotzek       | 59823 | Arnsberg       | Deutschland |
|           2 | Schatter      | 89176 | Augsburg       | Deutschland |
|           3 | Wojack        | 12234 | Berlin         | Deutschland |
|           4 | Virtanen      | 2150  | Espoo          | Finnland    |
|           5 | Hämäläinen    | 30100 | Forssa         | Finnland    |
|           6 | Huisman       | 1315  | Almere         | Niederlande |
|           7 | Prins         | 4600  | Bergen op Zoom | Niederlande |
|           8 | David         | 9020  | Klagenfurt     | Österreich  |
|           9 | Hardiff       | 9020  | Klagenfurt     | Österreich  |
+-------------+---------------+-------+----------------+-------------+
9 rows in set

ERROR 1062 (23000) at line 33: Duplicate entry '9020-Österreich' for key 'Ort.uq_ort_plz_land'
```

Der JOIN liefert genau die Anschriften aus unserer `Kunde`-Tabelle oben, es geht also keine Information verloren. Für die Abgabe-Datenbank `lf8` bleiben wir trotzdem bei der Anschrift in `Kunde`, aus den oben genannten Gründen.

**Ergebnis:** Sechs Tabellen, jede mit Schlüssel, Attributen und Aufgabe. Fünf davon sind vollständig in 3NF. Bei `Kunde` lassen wir die Abhängigkeit (`plz`, `country`) bestimmt `city` bewusst stehen, die strenge 3NF-Variante mit Tabelle `Ort` haben wir oben gezeigt und getestet. Keine Tabelle enthält sonst unnötig wiederholte Stammdaten.

## A1.5 Normalformen prüfen und vergleichen

**Aufgabe:** An je einem Beispiel zeigen, wie die 3NF eine Änderungs-, Einfüge- und Löschanomalie verhindert, die 3NF-Attribute mit der ursprünglichen Liste vergleichen (kein fachlicher Inhalt darf verloren gehen) und offene Annahmen für die Modellierung formulieren.

**Lösung, Prüfprotokoll Anomalien:**

| Anomalie | Beispiel in der 1NF | Warum die 3NF es verhindert |
| --- | --- | --- |
| Änderungsanomalie | Die Anschrift von Fenna Huisman steht in den Zeilen (6, 1) und (6, 2). Zieht sie um, muss man beide Zeilen ändern, sonst gibt es zwei Anschriften für dieselbe Person. | Sie steht nur einmal in `Kunde` (customer_id 6). Eine Änderung betrifft genau eine Zeile. |
| Einfügeanomalie | Ein neuer Artikel, etwa eine Logitech Webcam, kann nicht gespeichert werden, solange er in keiner Verkaufsposition vorkommt, weil Artikel und Hersteller nur in Positionszeilen existieren. | `Artikel` und `Hersteller` sind eigene Tabellen. Die Webcam wird dort ohne Verkauf eingetragen. |
| Löschanomalie | Verkauf 3 ist der einzige Verkauf eines Druckers. Wird die Zeile gelöscht, verschwinden auch der Artikel Drucker, der Hersteller Hewlett Packard und das Land USA aus der Datenbank. | Beim Löschen von Verkauf 3 und seiner Position bleiben `Artikel` (Drucker) und `Hersteller` (Hewlett Packard) erhalten. |

**Vergleich mit der ursprünglichen Liste:**

| Spalte der Rohdaten | Ziel in der 3NF |
| --- | --- |
| Kunde | `Kunde.surname`, `Kunde.name` |
| Anschrift | `Kunde.plz`, `Kunde.city`, `Kunde.street`, `Kunde.country` |
| Geburtsdatum Kunde | `Kunde.birthdate` |
| Artikel (Anzahl) | `Position.qty` |
| Artikel (Bezeichnung, Preis) | `Artikel.article`, `Artikel.unit_price` |
| Artikel (Hersteller, Herstellerland) | `Hersteller.name`, `Hersteller.country` |
| Gesamtpreis | `Verkauf.total_price` |
| Verkaufsabteilung | `Verkaeufer.surname`, `Verkaeufer.name`, `Verkaeufer.country` |

Alle sechs Spalten der Rohdaten sind in der 3NF vertreten, es geht kein fachlicher Inhalt verloren. Neu dazugekommen sind nur technische Attribute: die IDs (`sale_id`, `position_no`, `customer_id`, `salesperson_id`, `article_id`, `manufacturer_id`).

**Freigegebene Attribut- und Tabellenliste:**

- `Kunde` (customer_id, surname, name, birthdate, plz, city, street, country)
- `Verkaeufer` (salesperson_id, surname, name, country)
- `Hersteller` (manufacturer_id, name, country)
- `Artikel` (article_id, manufacturer_id, article, unit_price)
- `Verkauf` (sale_id, customer_id, salesperson_id, total_price)
- `Position` (sale_id, position_no, article_id, qty)

**Offene Annahmen für die Modellierung** (Fakten aus den Rohdaten sind die bereinigten Werte und die sechs Tabellen oben, alles Folgende sind Annahmen):

1. Alle Preise sind in Euro (in den Rohdaten nicht überall angegeben).
2. "Kramer, Lars" bei Verkauf 3 ist dieselbe Person wie "Lars Kramer" bei Verkauf 1.
3. `unit_price` ist ein fester Preis je Artikel. Soll der Verkaufspreis je Position gespeichert werden, wandert er nach `Position`.
4. `total_price` ist berechenbar (Summe aus Menge mal Preis) und wäre im Modell redundant. Wir behalten das Attribut bewusst (siehe [Kapitel 2](02%20ER-Modell%20und%20EER-Modell.md) und `sql/01_struktur.sql`).
5. Ein Verkaufsdatum fehlt in den Daten. Soll das Modell eines enthalten, muss es fachlich ergänzt werden.
6. Die PLZ sind teils unvollständig (Finnland, Niederlande) und wurden nicht ergänzt.
7. Es gibt keine Ländertabelle und keine Orts-Tabelle. Bekommen Länder oder Orte später eigene Attribute, ist das neu zu bewerten.

**Ergebnis:** Alle Ausgangsinformationen sind in der 3NF zuordenbar, und Annahmen sind klar von Fakten getrennt. Die schwierigste Normalform war für uns die 3NF, weil man dort Abhängigkeiten zwischen Nichtschlüsselattributen erkennen muss (Artikel zu Hersteller zu Land, PLZ zu Ort) und bei jeder Zerlegung abwägen muss, ob sie fachlich lohnt.
