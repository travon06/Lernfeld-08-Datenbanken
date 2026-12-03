[← Inhaltsverzeichnis](README.md)

# 8 Daten abfragen, ändern und Fehler analysieren

Dieses Kapitel arbeitet mit den Daten aus [Kapitel 7](07%20Tabellen%20mit%20Daten%20füllen.md): erst auswählen (A4.2.2), dann kontrolliert ändern und löschen (A4.2.3), zuletzt Fehler untersuchen (A4.2.4). Die Ausgaben stammen aus den tee-Protokollen vom ersten Aufbau (MySQL 8.4.11, `/tmp/A4_2_2.txt`, `/tmp/A4_2_3.txt`, `/tmp/A4_2_4.txt`). Zur Kontrolle haben wir die SQL-Anweisungen aus A4.2.2 und A4.2.3 sowie die Fälle 1 und 3 aus A4.2.4 in einem frischen Wegwerf-Container (MySQL 8.4.11, Skripte 01 bis 03 ausgeführt) noch einmal laufen lassen. Die Ausgaben waren identisch.

## A4.2.2 Daten mit SELECT gezielt auswählen

**Aufgabe:** Mindestens sechs Fragen an die Testdaten mit `SELECT` beantworten (alle und ausgewählte Spalten, Preis- und Textfilter, aufsteigend und absteigend sortiert, mindestens einmal `COUNT` oder `AVG` mit Alias), jede Ausgabe mit der Soll-Tabelle aus A4.2.1 vergleichen und zwei Ergebnisse ausführlicher kommentieren.

**SQL-Statement:** Wir haben acht Fragen gestellt:

| Nr. | Frage | Anweisung |
| --- | --- | --- |
| 1 | Wie sieht die ganze Artikeltabelle aus? | `SELECT * FROM Artikel;` |
| 2 | Welche Artikel kosten mindestens 100 Euro, aufsteigend nach Preis? | `SELECT article, unit_price FROM Artikel WHERE unit_price >= 100.00 ORDER BY unit_price ASC;` |
| 3 | Welche Testartikel gibt es, absteigend nach Bezeichnung? | `SELECT article FROM Artikel WHERE article LIKE 'Test%' ORDER BY article DESC;` |
| 4 | Welche Artikel liegen zwischen 10 und 50 Euro, absteigend nach Preis? | `SELECT article, unit_price FROM Artikel WHERE unit_price BETWEEN 10.00 AND 50.00 ORDER BY unit_price DESC;` |
| 5 | Wie viele Artikel gibt es? | `SELECT COUNT(*) AS anzahl FROM Artikel;` |
| 6 | Wie hoch ist der Durchschnittspreis? | `SELECT AVG(unit_price) AS durchschnittspreis FROM Artikel;` |
| 7 | Welche Kunden wohnen in Finnland, alphabetisch? | `SELECT surname, name, city FROM Kunde WHERE country = 'Finnland' ORDER BY surname;` |
| 8 | Welche Verkäufe haben einen Gesamtbetrag ab 1000, größter zuerst? | `SELECT sale_id, total_price FROM Verkauf WHERE total_price >= 1000.00 ORDER BY total_price DESC, sale_id ASC;` |

**Beschreibung:** `SELECT` bestimmt die Ausgabespalten, `FROM` die Tabelle, `WHERE` die Auswahl und `ORDER BY` die Sortierung. `LIKE 'Test%'` prüft ein Textmuster (`%` steht für beliebig viele Zeichen), `BETWEEN` schließt beide Grenzen ein, `AS` vergibt eine lesbare Spaltenüberschrift. Alle Spalten zeigt Abfrage 1, ausgewählte Spalten die Abfragen 2 bis 8. Preisfilter sind 2, 4 und 8, Textfilter 3 und 7, aufsteigend sortiert ist 2, absteigend sind 3, 4 und 8, und die Aggregationen mit Alias sind 5 und 6.

**Ergebnis:**

```text
mysql> SELECT * FROM Artikel;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|          1 |               1 | Tastatur      |      20.00 |
|          2 |               1 | Maus          |      10.00 |
|          3 |               2 | Drucker       |     300.00 |
|          4 |               3 | Monitor       |     500.00 |
|          5 |               4 | Festplatte    |     400.00 |
|          6 |               5 | Notebook      |    2500.00 |
|        101 |               5 | Testartikel A |      19.90 |
|        102 |               5 | Testartikel B |      24.50 |
|        103 |               1 | Testartikel C |      49.00 |
|        104 |               2 | Testartikel D |     129.99 |
|        105 |               3 | Testartikel E |       5.00 |
+------------+-----------------+---------------+------------+
11 rows in set (0.00 sec)

mysql> SELECT article, unit_price FROM Artikel WHERE unit_price >= 100.00 ORDER BY unit_price ASC;
+---------------+------------+
| article       | unit_price |
+---------------+------------+
| Testartikel D |     129.99 |
| Drucker       |     300.00 |
| Festplatte    |     400.00 |
| Monitor       |     500.00 |
| Notebook      |    2500.00 |
+---------------+------------+
5 rows in set (0.01 sec)

mysql> SELECT article FROM Artikel WHERE article LIKE 'Test%' ORDER BY article DESC;
+---------------+
| article       |
+---------------+
| Testartikel E |
| Testartikel D |
| Testartikel C |
| Testartikel B |
| Testartikel A |
+---------------+
5 rows in set (0.00 sec)

mysql> SELECT article, unit_price FROM Artikel WHERE unit_price BETWEEN 10.00 AND 50.00 ORDER BY unit_price DESC;
+---------------+------------+
| article       | unit_price |
+---------------+------------+
| Testartikel C |      49.00 |
| Testartikel B |      24.50 |
| Tastatur      |      20.00 |
| Testartikel A |      19.90 |
| Maus          |      10.00 |
+---------------+------------+
5 rows in set (0.01 sec)

mysql> SELECT COUNT(*) AS anzahl FROM Artikel;
+--------+
| anzahl |
+--------+
|     11 |
+--------+
1 row in set (0.00 sec)

mysql> SELECT AVG(unit_price) AS durchschnittspreis FROM Artikel;
+--------------------+
| durchschnittspreis |
+--------------------+
|         359.853636 |
+--------------------+
1 row in set (0.00 sec)

mysql> SELECT surname, name, city FROM Kunde WHERE country = 'Finnland' ORDER BY surname;
+---------------+-------+--------+
| surname       | name  | city   |
+---------------+-------+--------+
| Hämäläinen    | Ahvo  | Forssa |
| Virtanen      | Veera | Espoo  |
+---------------+-------+--------+
2 rows in set (0.00 sec)

mysql> SELECT sale_id, total_price FROM Verkauf WHERE total_price >= 1000.00 ORDER BY total_price DESC, sale_id ASC;
+---------+-------------+
| sale_id | total_price |
+---------+-------------+
|       7 |     2500.00 |
|       8 |     2500.00 |
|       5 |     1000.00 |
+---------+-------------+
3 rows in set (0.00 sec)
```

**Vergleich mit der Soll-Tabelle aus A4.2.1:**

| Nr. | Ergebnis | Passt zur Soll-Tabelle? |
| --- | --- | --- |
| 1 | 11 Zeilen, alle Spalten | ja, identisch |
| 2 | 5 Zeilen: Testartikel D 129.99, Drucker 300.00, Festplatte 400.00, Monitor 500.00, Notebook 2500.00 | ja |
| 3 | E, D, C, B, A | ja, fünf Testartikel |
| 4 | Testartikel C 49.00, Testartikel B 24.50, Tastatur 20.00, Testartikel A 19.90, Maus 10.00 | ja, `BETWEEN` schließt die Grenzen ein, deshalb ist die Maus (10.00) dabei |
| 5 | 11 | ja |
| 6 | 359.853636 | ja, siehe Kommentar unten |
| 7 | Hämäläinen Ahvo (Forssa), Virtanen Veera (Espoo) | ja, zwei finnische Kunden |
| 8 | Verkauf 7 (2500.00), 8 (2500.00), 5 (1000.00) | ja |

**Kommentierter Ausschnitt 1: Preisfilter mit Sortierung (Abfrage 2).** `WHERE` filtert zuerst, `ORDER BY` sortiert danach das Ergebnis. Die Artikel 1, 2, 101, 102, 103 und 105 fehlen, weil ihr Preis unter 100 liegt. Wir zählen gegen die Soll-Tabelle nach: Preise ab 100 haben 104, 3, 5, 4 und 6, also genau diese fünf. Der Testartikel steht ganz oben, weil die Sortierung nur nach dem Preis geht und nicht danach, ob es ein Testartikel ist.

**Kommentierter Ausschnitt 2: Durchschnitt (Abfrage 6).** Nachrechnen: Die sechs Artikel aus der Normalisierung ergeben 20 + 10 + 300 + 500 + 400 + 2500 = 3730,00, die fünf Testartikel 19,90 + 24,50 + 49,00 + 129,99 + 5,00 = 228,39. Zusammen sind das 3958,39, geteilt durch 11 Artikel ergibt 359,8536..., das passt. `AS durchschnittspreis` ist nur die Spaltenüberschrift. Dass sechs Nachkommastellen erscheinen, liegt am Server: `AVG` auf einer `DECIMAL(10,2)`-Spalte liefert vier Stellen mehr als die Spalte. Der Durchschnitt ist mit den Testartikeln gerechnet, ohne sie wäre er 621,67. Wer nur über echte Artikel mitteln will, müsste filtern.

**Selbstkontrolle:** Jede Abfrage beantwortet ihre Frage, Preis- und Textfilter, beide Sortierrichtungen und die Aggregationen sind enthalten, und die Ergebnisse stimmen mit den Testdaten überein.

## A4.2.3 Daten kontrolliert ändern und löschen

**Aufgabe:** Genau einen Testartikel mit `UPDATE` ändern und einen anderen Testdatensatz mit `DELETE` entfernen, jeweils mit einer `SELECT`-Abfrage mit derselben `WHERE`-Bedingung vorher und nachher, die vorhandenen Fremdschlüssel beachten und die Soll-Tabelle aktualisieren.

**SQL-Statement:** Wir ändern Testartikel A (101) und löschen Testartikel B (102). Als Gegentest versuchen wir, die Tastatur (Artikel 1) zu löschen.

```sql
SELECT * FROM Artikel WHERE article_id = 101;
UPDATE Artikel SET unit_price = 21.50 WHERE article_id = 101;
SELECT * FROM Artikel WHERE article_id = 101;

SELECT COUNT(*) AS positionen_mit_artikel_102 FROM Position WHERE article_id = 102;
SELECT * FROM Artikel WHERE article_id = 102;
DELETE FROM Artikel WHERE article_id = 102;
SELECT * FROM Artikel WHERE article_id = 102;

SELECT COUNT(*) AS positionen_mit_artikel_1 FROM Position WHERE article_id = 1;
DELETE FROM Artikel WHERE article_id = 1;
SELECT * FROM Artikel ORDER BY article_id;
```

**Beschreibung:** Die Vorab-Abfrage zeigt, welche Zeilen die `WHERE`-Bedingung trifft. Erst wenn es genau die vorgesehene Zeile ist, führen wir `UPDATE` oder `DELETE` aus. Vor dem `DELETE` prüfen wir außerdem, ob eine `Position` auf den Artikel verweist, denn `fk_position_artikel` steht auf `RESTRICT` (siehe [Kapitel 6](06%20Tabellen%20verknüpfen.md)). Ohne `WHERE` würden beide Befehle alle Zeilen der Tabelle treffen, deshalb arbeiten wir nur mit unseren eigenen Testartikeln.

**Ergebnis:**

```text
mysql> SELECT * FROM Artikel WHERE article_id = 101;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|        101 |               5 | Testartikel A |      19.90 |
+------------+-----------------+---------------+------------+
1 row in set (0.00 sec)

mysql> UPDATE Artikel SET unit_price = 21.50 WHERE article_id = 101;
Query OK, 1 row affected (0.02 sec)
Rows matched: 1  Changed: 1  Warnings: 0

mysql> SELECT * FROM Artikel WHERE article_id = 101;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|        101 |               5 | Testartikel A |      21.50 |
+------------+-----------------+---------------+------------+
1 row in set (0.00 sec)

mysql> SELECT COUNT(*) AS positionen_mit_artikel_102 FROM Position WHERE article_id = 102;
+----------------------------+
| positionen_mit_artikel_102 |
+----------------------------+
|                          0 |
+----------------------------+
1 row in set (0.00 sec)

mysql> SELECT * FROM Artikel WHERE article_id = 102;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|        102 |               5 | Testartikel B |      24.50 |
+------------+-----------------+---------------+------------+
1 row in set (0.00 sec)

mysql> DELETE FROM Artikel WHERE article_id = 102;
Query OK, 1 row affected (0.01 sec)

mysql> SELECT * FROM Artikel WHERE article_id = 102;
Empty set (0.00 sec)

mysql> SELECT COUNT(*) AS positionen_mit_artikel_1 FROM Position WHERE article_id = 1;
+--------------------------+
| positionen_mit_artikel_1 |
+--------------------------+
|                        3 |
+--------------------------+
1 row in set (0.00 sec)

mysql> DELETE FROM Artikel WHERE article_id = 1;
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`lf8`.`Position`, CONSTRAINT `fk_position_artikel` FOREIGN KEY (`article_id`) REFERENCES `Artikel` (`article_id`) ON DELETE RESTRICT ON UPDATE CASCADE)

mysql> SELECT * FROM Artikel ORDER BY article_id;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|          1 |               1 | Tastatur      |      20.00 |
|          2 |               1 | Maus          |      10.00 |
|          3 |               2 | Drucker       |     300.00 |
|          4 |               3 | Monitor       |     500.00 |
|          5 |               4 | Festplatte    |     400.00 |
|          6 |               5 | Notebook      |    2500.00 |
|        101 |               5 | Testartikel A |      21.50 |
|        103 |               1 | Testartikel C |      49.00 |
|        104 |               2 | Testartikel D |     129.99 |
|        105 |               3 | Testartikel E |       5.00 |
+------------+-----------------+---------------+------------+
10 rows in set (0.01 sec)
```

**Erklärung:**

- **UPDATE:** Die Vorab-Abfrage liefert genau eine Zeile, die Bedingung trifft also nur den vorgesehenen Datensatz. `Rows matched: 1  Changed: 1` bestätigt das. Die Nachher-Abfrage zeigt den neuen Preis 21.50 statt 19.90, alle anderen Spalten sind gleich geblieben.
- **DELETE:** Keine `Position` verweist auf Artikel 102 (Ergebnis 0), deshalb greift `RESTRICT` nicht, und das `DELETE` löscht genau eine Zeile. Die Nachher-Abfrage liefert `Empty set`. Die Tabelle `Artikel` selbst ist unverändert da, nur die Zeile ist weg (im Gegensatz zu `DROP TABLE`).
- **Gegentest:** Die Tastatur steckt in drei Positionen (Verkauf 1, 6 und 9). Die Regel `fk_position_artikel` mit `RESTRICT` verhindert das Löschen mit `ERROR 1451`, der Server hat nichts verändert.

**Aktualisierte Soll-Tabelle `Artikel`** (10 Zeilen, der Abgleich mit `SELECT ... ORDER BY article_id` oben ist identisch):

| article_id | manufacturer_id | article | unit_price | Änderung gegenüber A4.2.1 |
| --- | --- | --- | --- | --- |
| 1 | 1 | Tastatur | 20.00 | |
| 2 | 1 | Maus | 10.00 | |
| 3 | 2 | Drucker | 300.00 | |
| 4 | 3 | Monitor | 500.00 | |
| 5 | 4 | Festplatte | 400.00 | |
| 6 | 5 | Notebook | 2500.00 | |
| 101 | 5 | Testartikel A | **21.50** | **geändert** (vorher 19.90) |
| ~~102~~ | | | | **gelöscht** (Testartikel B, 24.50) |
| 103 | 1 | Testartikel C | 49.00 | |
| 104 | 2 | Testartikel D | 129.99 | |
| 105 | 3 | Testartikel E | 5.00 | |

Von den ursprünglich fünf Testartikeln ist 101 geändert und 102 gelöscht, 103 bis 105 sind unberührt. Die Artikel 1 bis 6 sind unverändert, weil sie in Verkäufen stecken.

**Warum nicht jedes Benutzerkonto `UPDATE` oder `DELETE` ausführen dürfen sollte:** Beide Befehle sind schwer rückgängig zu machen (ohne Transaktion und Sicherung gibt es keinen Papierkorb), und ein vergessenes `WHERE` trifft die ganze Tabelle. Ein Konto zum Lesen, etwa für Auswertungen, hat damit nichts verloren. Wer nur Daten pflegt, braucht kein `DROP`, und wer nur ansieht, braucht gar keine Schreibrechte. Das setzen wir in [Kapitel 10](10%20Nutzer%20anlegen%20und%20berechtigen.md) praktisch um (Prinzip der minimalen Rechte).

**Selbstkontrolle:** Die `WHERE`-Bedingung traf jeweils genau den vorgesehenen Testdatensatz, und kein anderer Datensatz wurde geändert oder gelöscht (die Gesamtzahl ging von 11 auf 10).

## A4.2.4 Fehler analysieren und SQL verbessern

**Aufgabe:** Drei Fälle kontrolliert untersuchen (falscher Tabellenname, fehlendes Semikolon, ungültiger Wert für einen Datentyp), jeweils Anweisung, Beobachtung, Ursache und Korrektur festhalten, die Anweisung einer Befehlsgruppe zuordnen und nach der Korrektur erneut ausführen. Pro Versuch ändern wir nur eine vermutete Ursache.

**SQL-Statement:**

```sql
SHOW TABLES;
SELECT * FROM artikel WHERE article_id = 101;
SELECT * FROM Artikel WHERE article_id = 101;

SELECT COUNT(*) AS anzahl FROM Artikel
\c
SELECT COUNT(*) AS anzahl FROM Artikel
;

SELECT @@SESSION.sql_mode;
INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (106, 5, 'Testartikel F', 'zwanzig');
SHOW WARNINGS;
SELECT * FROM Artikel WHERE article_id = 106;
INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (106, 5, 'Testartikel F', 20.00);
SELECT * FROM Artikel WHERE article_id = 106;
DELETE FROM Artikel WHERE article_id = 106;
```

**Beschreibung:**

| Fall | Anweisung | Beobachtung | Ursache | Korrektur | Gruppe |
| --- | --- | --- | --- | --- | --- |
| 1. Falscher Tabellenname | `SELECT * FROM artikel WHERE article_id = 101;` | `ERROR 1146 (42S02): Table 'lf8.artikel' doesn't exist` | Groß- und Kleinschreibung: Die Tabelle heißt `Artikel`. Unter Linux (`lower_case_table_names = 0`) sind Tabellennamen case-sensitive | Mit `SHOW TABLES` den echten Namen nachsehen und `Artikel` schreiben | DQL |
| 2. Fehlendes Semikolon | `SELECT COUNT(*) AS anzahl FROM Artikel` und Enter | Kein Ergebnis, sondern der Fortsetzungsprompt `    ->` | Der Client wartet auf das Anweisungsende, es ist keine Fehlermeldung des Servers | `\c` verwirft die Eingabe, oder ein `;` auf der nächsten Zeile beendet sie | DQL |
| 3. Ungültiger Datentypwert | `INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (106, 5, 'Testartikel F', 'zwanzig');` | `ERROR 1366 (HY000): Incorrect decimal value: 'zwanzig' for column 'unit_price' at row 1` | Text in einer `DECIMAL(10,2)`-Spalte. Wegen `STRICT_TRANS_TABLES` im SQL-Modus gibt es einen Fehler und keine stille Umwandlung | Den Preis als Zahl mit Punkt schreiben: `20.00` | DML |

Den SQL-Modus haben wir nicht verändert. Der Fall 2 lässt sich nur in einer interaktiven Sitzung zeigen, deshalb stammt seine Ausgabe aus unserem tee-Protokoll. Zur Kontrolle haben wir den Fall am 03.12.2026 in einem Wegwerf-Container (MySQL 8.4.11) in einer Terminalsitzung nachgestellt: Dasselbe Verhalten, nach der Zeile ohne Semikolon erschien der Prompt `    ->`, `\c` verwarf die Eingabe (`mysql>` ohne Ergebnis), und eine neue Eingabe mit `;` auf der Folgezeile lieferte das Ergebnis.

**Ergebnis:**

Fall 1 (erst falsch, dann korrigiert):

```text
mysql> SHOW TABLES;
+---------------+
| Tables_in_lf8 |
+---------------+
| Artikel       |
| Hersteller    |
| Kunde         |
| Position      |
| Verkaeufer    |
| Verkauf       |
+---------------+
6 rows in set (0.01 sec)

mysql> SELECT * FROM artikel WHERE article_id = 101;
ERROR 1146 (42S02): Table 'lf8.artikel' doesn't exist

mysql> SELECT * FROM Artikel WHERE article_id = 101;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|        101 |               5 | Testartikel A |      21.50 |
+------------+-----------------+---------------+------------+
1 row in set (0.00 sec)
```

Fall 2 (Auszug aus dem tee-Protokoll):

```text
mysql> SELECT COUNT(*) AS anzahl FROM Artikel
    -> \c
mysql> SELECT COUNT(*) AS anzahl FROM Artikel
    -> ;
+--------+
| anzahl |
+--------+
|     10 |
+--------+
1 row in set (0.00 sec)
```

Im ersten Versuch hat `\c` die wartende Eingabe verworfen, ohne dass etwas an den Server ging. Im zweiten Versuch haben wir die Anweisung mit dem Semikolon auf der Folgezeile abgeschlossen. Danach liefert sie 10 Artikel (nach dem Löschen aus A4.2.3). Entscheidend ist der Unterschied: Der Prompt `->` ist ein Zustand des Clients, eine Meldung mit `ERROR` und Nummer kommt vom Server.

Fall 3 (inklusive SQL-Modus und Warnung):

```text
mysql> SELECT @@SESSION.sql_mode;
+-----------------------------------------------------------------------------------------------------------------------+
| @@SESSION.sql_mode                                                                                                    |
+-----------------------------------------------------------------------------------------------------------------------+
| ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION |
+-----------------------------------------------------------------------------------------------------------------------+
1 row in set (0.00 sec)

mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (106, 5, 'Testartikel F', 'zwanzig');
ERROR 1366 (HY000): Incorrect decimal value: 'zwanzig' for column 'unit_price' at row 1

mysql> SHOW WARNINGS;
+-------+------+---------------------------------------------------------------------+
| Level | Code | Message                                                             |
+-------+------+---------------------------------------------------------------------+
| Error | 1366 | Incorrect decimal value: 'zwanzig' for column 'unit_price' at row 1 |
+-------+------+---------------------------------------------------------------------+
1 row in set (0.00 sec)

mysql> SELECT * FROM Artikel WHERE article_id = 106;
Empty set (0.00 sec)

mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (106, 5, 'Testartikel F', 20.00);
Query OK, 1 row affected (0.01 sec)

mysql> SELECT * FROM Artikel WHERE article_id = 106;
+------------+-----------------+---------------+------------+
| article_id | manufacturer_id | article       | unit_price |
+------------+-----------------+---------------+------------+
|        106 |               5 | Testartikel F |      20.00 |
+------------+-----------------+---------------+------------+
1 row in set (0.00 sec)

mysql> DELETE FROM Artikel WHERE article_id = 106;
Query OK, 1 row affected (0.01 sec)
```

Der fehlgeschlagene `INSERT` hat nichts gespeichert (`Empty set`). Die korrigierte Anweisung lief, danach haben wir den Testdatensatz 106 gezielt wieder gelöscht, es bleiben 10 Artikel.

**Fehler gegen Warnung:** Dieselbe Sorte Fehler kann je nach Zusammenhang eine Warnung statt eines Fehlers sein. Zum Vergleich:

```sql
SELECT CAST('12abc' AS DECIMAL(10,2)) AS umgewandelt;
SHOW WARNINGS;
```

```text
mysql> SELECT CAST('12abc' AS DECIMAL(10,2)) AS umgewandelt;
+-------------+
| umgewandelt |
+-------------+
|       12.00 |
+-------------+
1 row in set, 1 warning (0.00 sec)

mysql> SHOW WARNINGS;
+---------+------+--------------------------------------------+
| Level   | Code | Message                                    |
+---------+------+--------------------------------------------+
| Warning | 1292 | Truncated incorrect DECIMAL value: '12abc' |
+---------+------+--------------------------------------------+
1 row in set (0.00 sec)
```

Hier wandelt der Server den Text still in 12.00 um und meldet nur eine Warnung. Das ist die gefährliche Variante: Das Ergebnis sieht normal aus, nur der Hinweis `1 warning` unter dem Ergebnis verrät es. Bei einem `INSERT` in eine Tabelle mit strengem SQL-Modus gibt es dagegen den Fehler 1366 wie in Fall 3.

**Selbstkontrolle:** Ursache und Korrektur passen zur beobachteten Reaktion, der wartende Prompt in Fall 2 wurde nicht mit einem Serverfehler verwechselt, und alle drei korrigierten Anweisungen funktionieren.
