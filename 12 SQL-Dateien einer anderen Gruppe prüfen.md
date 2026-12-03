[← Inhaltsverzeichnis](README.md)

# 12 SQL-Dateien einer anderen Gruppe prüfen

## A4.2.5 Prüfprotokoll zu den Skripten der Gruppe von Nils

**Aufgabe:** Die drei Skripte `01_struktur.sql`, `02_integritaet.sql` und `03_testdaten.sql` einer anderen Gruppe anhand konkreter Stellen prüfen, mindestens fünf Prüfpunkte als erfüllt, begründeter Mangel oder offene Frage kennzeichnen und bei Mängeln Auswirkung und Korrektur nennen.

**Geprüfte Dateien:** die Skripte der Gruppe von Nils, Stand 03.12.2026 08:47. Wir prüfen Kopien in [sql_andere_gruppe/](sql_andere_gruppe/), die Originale haben wir nicht verändert.

**Datenstand:** Die Preise in `03_testdaten.sql` entsprechen den Rohdaten (Tastatur 20.00 bis Notebook 2500.00), es gibt keine späteren Änderungen wie in A4.2.3 ([Kapitel 8](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md)). Das Skript entspricht also dem Stand nach A4.2.1. Ein relationales Tabellenmodell und eine Soll-Tabelle der Gruppe lagen uns nicht vor. Wir haben beides selbst aus ihren Skripten und den Rohdaten abgeleitet (siehe die beiden folgenden Abschnitte, jeweils als "von uns abgeleitet" gekennzeichnet). Als Maßstab dienen außerdem unser eigenes Modell und die Prüftabelle aus Abschnitt 7 des Nachschlagewerks (Struktur, Daten, Integrität).

**Relationales Tabellenmodell der Gruppe (von uns aus `01_struktur.sql` und `02_integritaet.sql` abgeleitet):** Primärschlüssel sind fett, Fremdschlüssel mit Pfeil auf die Zieltabelle.

| Tabelle | Attribute | Besonderheiten |
| --- | --- | --- |
| `ort` | **ort_id**, plz, ortsname, land | `UNIQUE (plz, land)` |
| `hersteller` | **hersteller_id**, name, land | `UNIQUE (name)` |
| `verkaeufer` | **verkaeufer_id**, vorname, nachname, abteilung | |
| `kunde` | **kunden_id**, vorname, nachname, geburtsdatum, strasse, hausnr, ort_id → `ort` | |
| `artikel` | **artikel_id**, bezeichnung, einzelpreis, hersteller_id → `hersteller` | `CHECK (einzelpreis >= 0)` |
| `verkauf` | **verkaufs_id**, kunden_id → `kunde`, verkaeufer_id → `verkaeufer` | kein Gesamtpreis |
| `verkaufsposition` | **verkaufs_id** → `verkauf`, **pos_nr**, artikel_id → `artikel`, anzahl | `CHECK (pos_nr >= 1)`, `CHECK (anzahl >= 1)`, `DEFAULT 1` für `anzahl` |

Die sechs Fremdschlüssel sind `fk_kunde_ort`, `fk_artikel_hersteller`, `fk_verkauf_kunde`, `fk_verkauf_verkaeufer`, `fk_verkaufsposition_verkauf` (`ON DELETE CASCADE`) und `fk_verkaufsposition_artikel`, alle anderen mit `NO ACTION`.

**Soll-Tabelle (von uns aus den Rohdaten aus Aufgabenpaket 1 abgeleitet, im Schema der Gruppe):** Die Rohdaten enthalten neun Zeilen mit uneinheitlichen Schreibweisen (zum Beispiel "Holland" statt Niederlande, "Hawlett Packard", Geburtsdaten als Excel-Datum). Wir haben sie bereinigt und auf die Tabellen der Gruppe verteilt. Die Kunden- und Verkaufsnummern 1 bis 9 folgen der Zeilenreihenfolge der Rohdaten, die Artikel tragen die Nummern 101 bis 106 der Gruppe (bei uns 1 bis 6).

`ort` (8 Zeilen, Klagenfurt kommt bei zwei Kunden vor):

| ort_id | plz | ortsname | land |
| --- | --- | --- | --- |
| 1 | 59823 | Arnsberg | Deutschland |
| 2 | 89176 | Augsburg | Deutschland |
| 3 | 12234 | Berlin | Deutschland |
| 4 | 2150 | Espoo | Finnland |
| 5 | 30100 | Forssa | Finnland |
| 6 | 1315 | Almere | Niederlande |
| 7 | 4600 | Bergen op Zoom | Niederlande |
| 8 | 9020 | Klagenfurt | Österreich |

`hersteller` (5 Zeilen):

| hersteller_id | name | land |
| --- | --- | --- |
| 1 | Logitech | Schweiz |
| 2 | Hewlett Packard | USA |
| 3 | Sony | Japan |
| 4 | Maxtor | USA |
| 5 | Medion | Deutschland |

`verkaeufer` (7 Zeilen, `abteilung` enthält das Vertriebsland aus den Rohdaten):

| verkaeufer_id | vorname | nachname | abteilung |
| --- | --- | --- | --- |
| 1 | Lars | Kramer | Deutschland |
| 2 | Sabine | Hellberg | Deutschland |
| 3 | Alwin | Sommer | Finnland |
| 4 | Sabine | Kaufhold | Niederlande |
| 5 | Peter | Michel | Niederlande |
| 6 | Alois | Pranzner | Österreich |
| 7 | Martin | Lesser | Österreich |

`kunde` (9 Zeilen):

| kunden_id | vorname | nachname | geburtsdatum | strasse | hausnr | ort_id |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ulrich | Blotzek | 1960-10-05 | Großkopf | 4 | 1 |
| 2 | Peter | Schatter | 1980-01-01 | Försterstrasse | 56 | 2 |
| 3 | Albert | Wojack | 1955-06-15 | Westendstrasse | 92 | 3 |
| 4 | Veera | Virtanen | 1992-12-30 | Oyi Keilasatama | 21 | 4 |
| 5 | Ahvo | Hämäläinen | 1977-04-23 | Tapulikuja | 56 | 5 |
| 6 | Fenna | Huisman | 1971-08-17 | Spoordreef | 87 | 6 |
| 7 | Lieke | Prins | 1987-05-08 | Noordgeest | 21 | 7 |
| 8 | Paula | David | 1970-01-21 | Murielstrasse | 47 | 8 |
| 9 | Joseph | Hardiff | 1962-08-09 | Bahnhofstrasse | 139 | 8 |

`artikel` (Soll aus den Rohdaten: 6 Zeilen):

| artikel_id | bezeichnung | einzelpreis | hersteller_id |
| --- | --- | --- | --- |
| 101 | Tastatur | 20.00 | 1 |
| 102 | Maus | 10.00 | 1 |
| 103 | Drucker | 300.00 | 2 |
| 104 | Monitor | 500.00 | 3 |
| 105 | Festplatte | 400.00 | 4 |
| 106 | Notebook | 2500.00 | 5 |

`verkauf` (9 Zeilen, Kunde und Verkäufer je Verkauf aus den Rohdaten):

| verkaufs_id | kunden_id | verkaeufer_id |
| --- | --- | --- |
| 1 | 1 | 1 |
| 2 | 2 | 2 |
| 3 | 3 | 1 |
| 4 | 4 | 3 |
| 5 | 5 | 3 |
| 6 | 6 | 4 |
| 7 | 7 | 5 |
| 8 | 8 | 6 |
| 9 | 9 | 7 |

`verkaufsposition` (11 Zeilen, aus der Spalte "Artikel" der Rohdaten, Verkauf 6 und 9 haben je zwei Positionen):

| verkaufs_id | pos_nr | artikel_id | anzahl |
| --- | --- | --- | --- |
| 1 | 1 | 101 | 1 |
| 2 | 1 | 102 | 3 |
| 3 | 1 | 103 | 1 |
| 4 | 1 | 102 | 2 |
| 5 | 1 | 104 | 2 |
| 6 | 1 | 105 | 2 |
| 6 | 2 | 101 | 1 |
| 7 | 1 | 106 | 1 |
| 8 | 1 | 104 | 5 |
| 9 | 1 | 102 | 2 |
| 9 | 2 | 101 | 2 |

Die Gesamtpreise der Rohdaten (20, 30, 300, 20, 1000, 820, 2500, 2500, 60) gehören nicht in die Soll-Tabelle, weil die Gruppe sie bewusst nicht speichert. Sie stimmen aber mit Menge mal Einzelpreis überein (Verkauf 6: 2 mal 400 plus 20 gleich 820, Verkauf 9: 2 mal 10 plus 2 mal 20 gleich 60).

**Abgleich der `INSERT`-Anweisungen gegen die Soll-Tabelle:** Wir haben `03_testdaten.sql` Zeile für Zeile mit den Tabellen oben verglichen (die Geburtsdaten zusätzlich rechnerisch aus den Excel-Seriennummern der Rohdaten umgerechnet).

| Tabelle | Zeilen im `INSERT` | Zeilen in der Soll-Tabelle | Ergebnis |
| --- | --- | --- | --- |
| `ort` | 8 | 8 | alle Werte gleich |
| `hersteller` | 5 | 5 | alle Werte gleich |
| `verkaeufer` | 7 | 7 | alle Werte gleich (die Schreibweisen "Holland" und "Österreich" aus den Rohdaten sind bereinigt) |
| `kunde` | 9 | 9 | alle Werte gleich, auch alle neun Geburtsdaten und die Zuordnung zu `ort_id` (Kunde 8 und 9 zeigen beide auf Ort 8) |
| `artikel` | 8 | 6 | 101 bis 106 gleich, 107 und 108 sind die eigenen Testartikel der Gruppe und nicht aus den Rohdaten ableitbar |
| `verkauf` | 9 | 9 | alle Werte gleich |
| `verkaufsposition` | 11 | 11 | alle Werte gleich |

Es gibt also keine Abweichung zwischen dem `INSERT`-Skript und den Rohdaten. Die offene Frage zu den Testartikeln (Punkt 12 unten) bleibt bestehen.

**Beschreibung, Vorgehen:** Die Skripte sind in T-SQL für Microsoft SQL Server geschrieben, erkennbar an `GO` als Batch-Trenner, `IDENTITY(1,1)`, `NVARCHAR`, den Unicode-Literalen `N'...'` und `SET IDENTITY_INSERT`. Auf unserem MySQL-Server laufen sie deshalb nicht. Das ist kein Mangel, das Aufgabenblatt lässt Microsoft SQL Server ausdrücklich zu. Eine Ausführung ist laut Arbeitsauftrag 4 nur nötig, falls sie zur Prüfung gebraucht wird. Wir haben die Skripte deshalb statisch geprüft: jede Anweisung gelesen, auf `DROP` durchsucht (keins vorhanden) und die Testdaten Zeile für Zeile mit den Rohdaten und unserem `03_testdaten.sql` verglichen.

**SQL-Statement:** Die geprüften Stellen stehen jeweils in der Spalte "Stelle", die vollständigen Dateien liegen in [sql_andere_gruppe/](sql_andere_gruppe/).

**Ergebnis:**

| Nr. | Bereich | Stelle | Bewertung | Begründung |
| --- | --- | --- | --- | --- |
| 1 | Struktur | `CREATE DATABASE dbverkauf COLLATE Latin1_General_100_CI_AS_SC;` | erfüllt | Alle Textspalten sind `NVARCHAR` und alle Texte `N'...'`-Literale. Damit speichert SQL Server Unicode (UTF-16) unabhängig von der Kollation, Umlaute wie in `Hämäläinen` und `Österreich` gehen nicht verloren. Die Endung `_SC` unterstützt auch Zeichen außerhalb der Basisebene |
| 2 | Struktur | `CREATE DATABASE dbverkauf` ohne vorherige Prüfung | begründeter Mangel (gering) | Gibt es `dbverkauf` schon, bricht das Skript mit einem Fehler ab. A4.1.3 verlangt, vorher zu prüfen, ob die Datenbank existiert, damit nichts überschrieben wird. Überschrieben wird hier zwar nichts, aber das Skript ist nicht wiederholbar. Korrektur: `IF DB_ID(N'dbverkauf') IS NULL CREATE DATABASE dbverkauf ...;` |
| 3 | Struktur | eigene Tabelle `ort` (`plz`, `ortsname`, `land`) mit `UNIQUE (plz, land)`, in `kunde` nur `ort_id` | erfüllt, anderer Entwurf | Ort und Land hängen von der PLZ ab, nicht vom Kunden. Die Gruppe hat diese transitive Abhängigkeit in eine eigene Tabelle ausgelagert, das ist streng nach 3NF. Belegt durch die Daten: 9 Kunden, aber nur 8 Orte, weil Kunde 8 und 9 beide `9020 Klagenfurt` haben. Wir haben PLZ und Ort bewusst in `Kunde` gelassen und die strenge Variante mit Tabelle `Ort` nur als getestete Alternative gezeigt ([Kapitel 1](01%20Normalisierung%20von%20Verkaufsdaten.md), A1.4). Beide Entwürfe sind fachlich vertretbar, der der Gruppe ist der strengere |
| 4 | Struktur | `strasse NVARCHAR(80)` und `hausnr NVARCHAR(10)` getrennt | erfüllt, besser als bei uns | Straße und Hausnummer sind getrennt, also atomare Werte (1NF). Bei uns steht `Großkopf 4` in einer Spalte. `hausnr` als Text ist richtig, weil es Nummern wie `12a` gibt |
| 5 | Struktur | `verkaeufer.abteilung NVARCHAR(40)`, gefüllt mit `N'Deutschland'`, `N'Finnland'` usw. | begründeter Mangel | Der Spaltenname passt nicht zum Inhalt. In den Rohdaten ist das das Vertriebsland des Verkäufers, keine Abteilung. Auswirkung: Wer die Tabelle liest oder Abfragen schreibt, versteht die Spalte falsch, etwa bei einer Auswertung "Umsatz je Abteilung". Korrektur: Spalte in `vertriebsland` umbenennen (`EXEC sp_rename 'verkaeufer.abteilung', 'vertriebsland', 'COLUMN';`) |
| 6 | Struktur | `verkauf` ohne Spalte für den Gesamtpreis | erfüllt, anderer Entwurf | Der Gesamtpreis lässt sich aus `anzahl * einzelpreis` berechnen, die Gruppe speichert ihn deshalb nicht. Das vermeidet die Redundanz, die bei uns `total_price` hat (im Kommentar zu `Verkauf` in `01_struktur.sql` als bewusste Redundanz benannt). Der Gesamtpreis kommt dann per `SUM` in einer Abfrage |
| 7 | Struktur | `einzelpreis DECIMAL(10,2)` mit `CHECK (einzelpreis >= 0)` | erfüllt | Exakter Dezimaltyp für Geld. Die Regel verhindert negative Preise, lässt aber 0 zu. Ob kostenlose Artikel erlaubt sein sollen, ist eine fachliche Entscheidung, bei uns gilt `> 0` (Kapitel 9) |
| 8 | Struktur | `verkaufsposition`: `PRIMARY KEY (verkaufs_id, pos_nr)`, `CHECK (pos_nr >= 1)`, `CHECK (anzahl >= 1)`, `DEFAULT 1` für `anzahl` | erfüllt, mit Hinweis | Zusammengesetzter Schlüssel der schwachen Entität wie bei uns, dazu sinnvolle Wertebereichsregeln. Der Standardwert 1 ist eine vertretbare Entscheidung, hat aber den Nachteil, den wir in Kapitel 5 genannt haben: Eine vergessene Menge fällt nicht auf, sondern wird still zu 1 |
| 9 | Integrität | sechs Fremdschlüssel in `02_integritaet.sql`, `ON DELETE CASCADE` nur bei `fk_verkaufsposition_verkauf`, sonst `NO ACTION` | erfüllt | Alle Beziehungen sind abgesichert und sprechend benannt. Positionen werden mit ihrem Verkauf gelöscht, alles andere ist gegen Löschen geschützt, das entspricht unserer Entscheidung. `ON UPDATE NO ACTION` ist hier konsequent, weil SQL Server `IDENTITY`-Spalten ohnehin nicht per `UPDATE` ändern lässt |
| 10 | Integrität | fünf `CREATE INDEX ix_...` auf den Fremdschlüsselspalten | erfüllt | SQL Server legt für Fremdschlüssel, anders als MySQL, nicht automatisch einen Index an. Die Gruppe hat das bedacht. `verkaufsposition.verkaufs_id` braucht keinen eigenen Index, weil der Primärschlüssel damit beginnt, das ist richtig weggelassen |
| 11 | Daten | `INSERT`-Reihenfolge und Werte in `03_testdaten.sql` | erfüllt | Reihenfolge `ort`, `hersteller`, `verkaeufer`, `kunde`, `artikel`, `verkauf`, `verkaufsposition` passt zu den Fremdschlüsseln. Alle 9 Kunden, 7 Verkäufer, 5 Hersteller, 9 Verkäufe und 11 Positionen stimmen mit den Rohdaten überein. Wir haben jede Position über die Artikel-Zuordnung (bei der Gruppe 101 bis 106, bei uns 1 bis 6) mit unserem Skript verglichen, keine Abweichung. Umlaute sind korrekt geschrieben (`Hämäläinen`, `Försterstrasse`, `Österreich`) |
| 12 | Daten | zwei eigene Testartikel (`Testartikel USB-Stick`, `Testartikel Webcam`) | offene Frage | A4.2.1 verlangt "mindestens fünf eigene Artikel". Zählt man die sechs Artikel aus den Rohdaten mit, sind es acht Artikel. Sind nur selbst ausgedachte Artikel gemeint, fehlen drei. Wir haben das Blatt so gelesen, dass fünf eigene Testartikel nötig sind. Das sollte die Gruppe mit der Lehrkraft klären |
| 13 | Daten | PLZ als `NVARCHAR(10)`, Werte `N'2150'`, `N'1315'`, `N'4600'`, `N'9020'` | erfüllt, mit offener Frage | Text erlaubt führende Nullen und ausländische Formate. Die Werte stammen unverändert aus den Rohdaten, genau wie bei uns. Ob die finnische PLZ eigentlich `02150` lauten müsste, ist eine Frage an die Quelldaten, kein Fehler des Skripts |

**Auswirkungen und Korrekturen der Mängel:**

- **Punkt 2:** Das Skript läuft nur auf einem Server, auf dem `dbverkauf` noch fehlt. Mit der Prüfung über `DB_ID` lässt es sich gefahrlos erneut ausführen, so wie unser `CREATE DATABASE IF NOT EXISTS`.
- **Punkt 5:** Die Daten sind richtig, nur ihre Bedeutung ist falsch beschriftet. Das Umbenennen ändert keine Daten, muss aber in allen Abfragen nachgezogen werden, die `abteilung` schon verwenden.

**Was wir für unsere eigene Datenbank mitnehmen:**

- Die eigene Tabelle `ort` und die getrennte Hausnummer sind sauberer normalisiert als unser Entwurf. Bei einer Überarbeitung würden wir beides übernehmen.
- Der Verzicht auf einen gespeicherten Gesamtpreis bestätigt, dass unser gespeichertes `total_price` eine bewusste Redundanz ist, die sich vermeiden ließe.
- Umgekehrt ist unser `IF NOT EXISTS` beim Anlegen der Datenbank ein Punkt, den die Gruppe übernehmen könnte.
- Je nach DBMS unterscheidet sich die Syntax deutlich (`IDENTITY` statt `AUTO_INCREMENT`, `NVARCHAR` statt `VARCHAR` mit `utf8mb4`, kein automatischer Index auf Fremdschlüsseln). Das Modell dahinter ist trotzdem fast gleich.

**Ehrliche Einschränkung:** Relationales Modell und Soll-Tabelle der Gruppe haben wir nicht von ihr bekommen, sondern selbst abgeleitet. Falls die Gruppe ein eigenes Modell oder eine abweichende Soll-Tabelle hat, kann sich die Bewertung einzelner Punkte ändern. Außerdem haben wir die Skripte nicht ausgeführt, weil uns kein Microsoft SQL Server zur Verfügung stand. Die Prüfung beruht auf dem Lesen der Anweisungen und dem Vergleich der Daten. Die Syntaxfehlerfreiheit ist deshalb nicht durch einen Lauf belegt.
