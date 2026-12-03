[← Inhaltsverzeichnis](README.md)

# 9 SQL-Dateien einer anderen Gruppe prüfen

## A4.2.5 Prüfprotokoll zu den Skripten der Gruppe von Nils

**Aufgabe:** Die drei Skripte `01_struktur.sql`, `02_integritaet.sql` und `03_testdaten.sql` einer anderen Gruppe anhand konkreter Stellen prüfen, mindestens fünf Prüfpunkte als erfüllt, begründeter Mangel oder offene Frage kennzeichnen und bei Mängeln Auswirkung und Korrektur nennen.

**Geprüfte Dateien:** die Skripte der Gruppe von Nils, Stand 03.12.2026 08:47. Wir prüfen Kopien in [sql_andere_gruppe/](sql_andere_gruppe/), die Originale haben wir nicht verändert.

**Datenstand:** Die Preise in `03_testdaten.sql` entsprechen den Rohdaten (Tastatur 20.00 bis Notebook 2500.00), es gibt keine späteren Änderungen wie in A4.2.3. Das Skript entspricht also dem Stand nach A4.2.1. Ein relationales Tabellenmodell und eine Soll-Tabelle der Gruppe lagen uns nicht vor. Als Maßstab dienen deshalb die Rohdaten aus Aufgabenpaket 1, unser eigenes Modell und die Prüftabelle aus Abschnitt 7 des Nachschlagewerks (Struktur, Daten, Integrität).

**Beschreibung, Vorgehen:** Die Skripte sind in T-SQL für Microsoft SQL Server geschrieben, erkennbar an `GO` als Batch-Trenner, `IDENTITY(1,1)`, `NVARCHAR`, den Unicode-Literalen `N'...'` und `SET IDENTITY_INSERT`. Auf unserem MySQL-Server laufen sie deshalb nicht. Das ist kein Mangel, das Aufgabenblatt lässt Microsoft SQL Server ausdrücklich zu. Eine Ausführung ist laut Arbeitsauftrag 4 nur nötig, falls sie zur Prüfung gebraucht wird. Wir haben die Skripte deshalb statisch geprüft: jede Anweisung gelesen, auf `DROP` durchsucht (keins vorhanden) und die Testdaten Zeile für Zeile mit den Rohdaten und unserem `03_testdaten.sql` verglichen.

**SQL-Statement:** Die geprüften Stellen stehen jeweils in der Spalte "Stelle", die vollständigen Dateien liegen in [sql_andere_gruppe/](sql_andere_gruppe/).

**Ergebnis:**

| Nr. | Bereich | Stelle | Bewertung | Begründung |
| --- | --- | --- | --- | --- |
| 1 | Struktur | `CREATE DATABASE dbverkauf COLLATE Latin1_General_100_CI_AS_SC;` | erfüllt | Alle Textspalten sind `NVARCHAR` und alle Texte `N'...'`-Literale. Damit speichert SQL Server Unicode (UTF-16) unabhängig von der Kollation, Umlaute wie in `Hämäläinen` und `Österreich` gehen nicht verloren. Die Endung `_SC` unterstützt auch Zeichen außerhalb der Basisebene |
| 2 | Struktur | `CREATE DATABASE dbverkauf` ohne vorherige Prüfung | begründeter Mangel (gering) | Gibt es `dbverkauf` schon, bricht das Skript mit einem Fehler ab. A4.1.3 verlangt, vorher zu prüfen, ob die Datenbank existiert, damit nichts überschrieben wird. Überschrieben wird hier zwar nichts, aber das Skript ist nicht wiederholbar. Korrektur: `IF DB_ID(N'dbverkauf') IS NULL CREATE DATABASE dbverkauf ...;` |
| 3 | Struktur | eigene Tabelle `ort` (`plz`, `ortsname`, `land`) mit `UNIQUE (plz, land)`, in `kunde` nur `ort_id` | erfüllt, anderer Entwurf | Ort und Land hängen von der PLZ ab, nicht vom Kunden. Die Gruppe hat diese transitive Abhängigkeit in eine eigene Tabelle ausgelagert, das ist streng nach 3NF. Belegt durch die Daten: 9 Kunden, aber nur 8 Orte, weil Kunde 8 und 9 beide `9020 Klagenfurt` haben. Wir haben PLZ und Ort in `Kunde` gelassen. Beide Entwürfe sind fachlich vertretbar |
| 4 | Struktur | `strasse NVARCHAR(80)` und `hausnr NVARCHAR(10)` getrennt | erfüllt, besser als bei uns | Straße und Hausnummer sind getrennt, also atomare Werte (1NF). Bei uns steht `Großkopf 4` in einer Spalte. `hausnr` als Text ist richtig, weil es Nummern wie `12a` gibt |
| 5 | Struktur | `verkaeufer.abteilung NVARCHAR(40)`, gefüllt mit `N'Deutschland'`, `N'Finnland'` usw. | begründeter Mangel | Der Spaltenname passt nicht zum Inhalt. In den Rohdaten ist das das Vertriebsland des Verkäufers, keine Abteilung. Auswirkung: Wer die Tabelle liest oder Abfragen schreibt, versteht die Spalte falsch, etwa bei einer Auswertung "Umsatz je Abteilung". Korrektur: Spalte in `vertriebsland` umbenennen (`EXEC sp_rename 'verkaeufer.abteilung', 'vertriebsland', 'COLUMN';`) |
| 6 | Struktur | `verkauf` ohne Spalte für den Gesamtpreis | erfüllt, anderer Entwurf | Der Gesamtpreis lässt sich aus `anzahl * einzelpreis` berechnen, die Gruppe speichert ihn deshalb nicht. Das vermeidet die Redundanz, die bei uns `total_price` hat (siehe unsere Selbstprüfung, Punkt 11). Der Gesamtpreis kommt dann per `SUM` in einer Abfrage |
| 7 | Struktur | `einzelpreis DECIMAL(10,2)` mit `CHECK (einzelpreis >= 0)` | erfüllt | Exakter Dezimaltyp für Geld. Die Regel verhindert negative Preise, lässt aber 0 zu. Ob kostenlose Artikel erlaubt sein sollen, ist eine fachliche Entscheidung, bei uns gilt `> 0` (Kapitel 6) |
| 8 | Struktur | `verkaufsposition`: `PRIMARY KEY (verkaufs_id, pos_nr)`, `CHECK (pos_nr >= 1)`, `CHECK (anzahl >= 1)`, `DEFAULT 1` für `anzahl` | erfüllt, mit Hinweis | Zusammengesetzter Schlüssel der schwachen Entität wie bei uns, dazu sinnvolle Wertebereichsregeln. Der Standardwert 1 ist eine vertretbare Entscheidung, hat aber den Nachteil, den wir in Kapitel 3 genannt haben: Eine vergessene Menge fällt nicht auf, sondern wird still zu 1 |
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
- Der Verzicht auf einen gespeicherten Gesamtpreis bestätigt unsere eigene offene Stelle zu `total_price`.
- Umgekehrt ist unser `IF NOT EXISTS` beim Anlegen der Datenbank ein Punkt, den die Gruppe übernehmen könnte.
- Je nach DBMS unterscheidet sich die Syntax deutlich (`IDENTITY` statt `AUTO_INCREMENT`, `NVARCHAR` statt `VARCHAR` mit `utf8mb4`, kein automatischer Index auf Fremdschlüsseln). Das Modell dahinter ist trotzdem fast gleich.

**Ehrliche Einschränkung:** Wir haben die Skripte nicht ausgeführt, weil uns kein Microsoft SQL Server zur Verfügung stand. Die Prüfung beruht auf dem Lesen der Anweisungen und dem Vergleich der Daten. Die Syntaxfehlerfreiheit ist deshalb nicht durch einen Lauf belegt.
