[← Inhaltsverzeichnis](README.md)

# 7 Tabellen mit Daten füllen

## A4.2.1 Testdaten planen und einfügen

**Aufgabe:** Ein Skript mit `INSERT`-Anweisungen erstellen, das zuerst die Stammdaten und danach mindestens fünf eigene Artikel einfügt, es ausführen und die Datensätze prüfen.

**Beschreibung:**

- `03_testdaten.sql` enthält 9 Kunden, 7 Verkäufer, 5 Hersteller, 6 Artikel, 9 Verkäufe, 11 Positionen plus fünf eigene Testartikel (IDs ab 101, "Testartikel A" bis "E").
- Die Reihenfolge folgt den Fremdschlüsseln: erst `Kunde`, `Verkaeufer`, `Hersteller`, dann `Artikel` und `Verkauf`, zuletzt `Position`. Andersherum käme Fehler 1452.
- Die IDs vergeben wir selbst. Die Beispieldaten sind unverändert übernommen, auch die PLZ `2150` aus Espoo ohne ergänzte führende Null.
- Die Testartikel kommen in keinem Verkauf vor und lassen sich später gefahrlos ändern und löschen.

**SQL-Statement** (`03_testdaten.sql`, Kommentare hier weggelassen, die vollständige Datei mit Kommentaren liegt unter [sql/03_testdaten.sql](sql/03_testdaten.sql)):

```sql
USE lf8;

INSERT INTO Kunde (customer_id, surname, name, birthdate, plz, city, street, country) VALUES
    (1, 'Blotzek',    'Ulrich', '1960-10-05', '59823', 'Arnsberg',       'Großkopf 4',         'Deutschland'),
    (2, 'Schatter',   'Peter',  '1980-01-01', '89176', 'Augsburg',       'Försterstrasse 56',  'Deutschland'),
    (3, 'Wojack',     'Albert', '1955-06-15', '12234', 'Berlin',         'Westendstrasse 92',  'Deutschland'),
    (4, 'Virtanen',   'Veera',  '1992-12-30', '2150',  'Espoo',          'Oyi Keilasatama 21', 'Finnland'),
    (5, 'Hämäläinen', 'Ahvo',   '1977-04-23', '30100', 'Forssa',         'Tapulikuja 56',      'Finnland'),
    (6, 'Huisman',    'Fenna',  '1971-08-17', '1315',  'Almere',         'Spoordreef 87',      'Niederlande'),
    (7, 'Prins',      'Lieke',  '1987-05-08', '4600',  'Bergen op Zoom', 'Noordgeest 21',      'Niederlande'),
    (8, 'David',      'Paula',  '1970-01-21', '9020',  'Klagenfurt',     'Murielstrasse 47',   'Österreich'),
    (9, 'Hardiff',    'Joseph', '1962-08-09', '9020',  'Klagenfurt',     'Bahnhofstrasse 139', 'Österreich');

INSERT INTO Verkaeufer (salesperson_id, surname, name, country) VALUES
    (1, 'Kramer',   'Lars',   'Deutschland'),
    (2, 'Hellberg', 'Sabine', 'Deutschland'),
    (3, 'Sommer',   'Alwin',  'Finnland'),
    (4, 'Kaufhold', 'Sabine', 'Niederlande'),
    (5, 'Michel',   'Peter',  'Niederlande'),
    (6, 'Pranzner', 'Alois',  'Österreich'),
    (7, 'Lesser',   'Martin', 'Österreich');

INSERT INTO Hersteller (manufacturer_id, name, country) VALUES
    (1, 'Logitech',        'Schweiz'),
    (2, 'Hewlett Packard', 'USA'),
    (3, 'Sony',            'Japan'),
    (4, 'Maxtor',          'USA'),
    (5, 'Medion',          'Deutschland');

INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES
    (1,   1, 'Tastatur',      20.00),
    (2,   1, 'Maus',          10.00),
    (3,   2, 'Drucker',      300.00),
    (4,   3, 'Monitor',      500.00),
    (5,   4, 'Festplatte',   400.00),
    (6,   5, 'Notebook',    2500.00),
    (101, 5, 'Testartikel A',  19.90),
    (102, 5, 'Testartikel B',  24.50),
    (103, 1, 'Testartikel C',  49.00),
    (104, 2, 'Testartikel D', 129.99),
    (105, 3, 'Testartikel E',   5.00);

INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES
    (1, 1, 1,   20.00),
    (2, 2, 2,   30.00),
    (3, 3, 1,  300.00),
    (4, 4, 3,   20.00),
    (5, 5, 3, 1000.00),
    (6, 6, 4,  820.00),
    (7, 7, 5, 2500.00),
    (8, 8, 6, 2500.00),
    (9, 9, 7,   60.00);

INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES
    (1, 1, 1, 1),
    (2, 1, 2, 3),
    (3, 1, 3, 1),
    (4, 1, 2, 2),
    (5, 1, 4, 2),
    (6, 1, 5, 2),
    (6, 2, 1, 1),
    (7, 1, 6, 1),
    (8, 1, 4, 5),
    (9, 1, 2, 2),
    (9, 2, 1, 2);
```

Ausgeführt mit `source /tmp/lf8/03_testdaten.sql`.

**Ergebnis** (Datei `/tmp/A4_2_1.txt`, Rückmeldungen der Kommentarzeilen weggelassen):

```text
Query OK, 9 rows affected (0.02 sec)     Records: 9  Duplicates: 0  Warnings: 0   (Kunde)
Query OK, 7 rows affected (0.01 sec)     Records: 7  Duplicates: 0  Warnings: 0   (Verkaeufer)
Query OK, 5 rows affected (0.01 sec)     Records: 5  Duplicates: 0  Warnings: 0   (Hersteller)
Query OK, 11 rows affected (0.00 sec)    Records: 11 Duplicates: 0  Warnings: 0   (Artikel)
Query OK, 9 rows affected (0.02 sec)     Records: 9  Duplicates: 0  Warnings: 0   (Verkauf)
Query OK, 11 rows affected (0.01 sec)    Records: 11 Duplicates: 0  Warnings: 0   (Position)
```

Alle Anweisungen liefen ohne Fehler und Warnung, die Zeilenzahlen entsprechen der Planung.

## A4.2.1 Ergebnis kontrollieren

**Aufgabe:** Die Testartikel mit den gespeicherten Werten vergleichen.

**Beschreibung:** Damit der Vergleich nicht zirkulär ist, steht der Soll-Stand der fünf Testartikel hier als eigene Tabelle, aufgestellt aus der Planung (IDs ab 101, unterschiedliche Bezeichnungen und Preise, Hersteller aus den Stammdaten) und nicht aus der Ausgabe abgeschrieben:

| Soll: article_id | Soll: manufacturer_id (Hersteller) | Soll: article | Soll: unit_price |
| --- | --- | --- | --- |
| 101 | 5 (Medion) | Testartikel A | 19.90 |
| 102 | 5 (Medion) | Testartikel B | 24.50 |
| 103 | 1 (Logitech) | Testartikel C | 49.00 |
| 104 | 2 (Hewlett Packard) | Testartikel D | 129.99 |
| 105 | 3 (Sony) | Testartikel E | 5.00 |

Die sechs Artikel aus der Normalisierung (IDs 1 bis 6) stehen im `INSERT` oben. Mit `SELECT * FROM Artikel;` lesen wir den gespeicherten Stand und vergleichen ihn Zeile für Zeile mit der Soll-Tabelle und den sechs Beispielartikeln.

**SQL-Statement:**

```sql
SELECT * FROM Artikel;
```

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
```

Alle 11 Zeilen stimmen in ID, Hersteller, Bezeichnung und Preis überein: die fünf Testartikel mit der Soll-Tabelle, die sechs Beispielartikel mit dem `INSERT` oben.

**Zeilen je Tabelle:**

```sql
SELECT 'Kunde' AS tabelle, COUNT(*) AS zeilen FROM Kunde UNION ALL SELECT 'Verkaeufer', COUNT(*) FROM Verkaeufer UNION ALL SELECT 'Hersteller', COUNT(*) FROM Hersteller UNION ALL SELECT 'Artikel', COUNT(*) FROM Artikel UNION ALL SELECT 'Verkauf', COUNT(*) FROM Verkauf UNION ALL SELECT 'Position', COUNT(*) FROM Position;
```

```text
mysql> SELECT 'Kunde' AS tabelle, COUNT(*) AS zeilen FROM Kunde UNION ALL SELECT 'Verkaeufer', COUNT(*) FROM Verkaeufer UNION ALL SELECT 'Hersteller', COUNT(*) FROM Hersteller UNION ALL SELECT 'Artikel', COUNT(*) FROM Artikel UNION ALL SELECT 'Verkauf', COUNT(*) FROM Verkauf UNION ALL SELECT 'Position', COUNT(*) FROM Position;
+------------+--------+
| tabelle    | zeilen |
+------------+--------+
| Kunde      |      9 |
| Verkaeufer |      7 |
| Hersteller |      5 |
| Artikel    |     11 |
| Verkauf    |      9 |
| Position   |     11 |
+------------+--------+
6 rows in set (0.01 sec)
```

Die Zahlen entsprechen der Planung (9 Kunden, 7 Verkäufer, 5 Hersteller, 6 plus 5 Artikel, 9 Verkäufe, 11 Positionen).

**Umlaute:** Die Umlaute müssen richtig gespeichert sein (`Hämäläinen`, `Försterstrasse 56`, `Österreich`).

```sql
SELECT customer_id, surname, name, plz, city, street, country FROM Kunde WHERE customer_id IN (2, 4, 5, 8);
```

```text
mysql> SELECT customer_id, surname, name, plz, city, street, country FROM Kunde WHERE customer_id IN (2, 4, 5, 8);
+-------------+---------------+-------+-------+------------+--------------------+-------------+
| customer_id | surname       | name  | plz   | city       | street             | country     |
+-------------+---------------+-------+-------+------------+--------------------+-------------+
|           2 | Schatter      | Peter | 89176 | Augsburg   | Försterstrasse 56  | Deutschland |
|           4 | Virtanen      | Veera | 2150  | Espoo      | Oyi Keilasatama 21 | Finnland    |
|           5 | Hämäläinen    | Ahvo  | 30100 | Forssa     | Tapulikuja 56      | Finnland    |
|           8 | David         | Paula | 9020  | Klagenfurt | Murielstrasse 47   | Österreich  |
+-------------+---------------+-------+-------+------------+--------------------+-------------+
4 rows in set (0.00 sec)
```

**Summen:** Die `total_price`-Werte aller 9 Verkäufe müssen mit der Summe aus Menge mal Einzelpreis übereinstimmen, geprüft per `JOIN` über `Verkauf`, `Position` und `Artikel`.

```sql
SELECT v.sale_id, v.total_price, SUM(p.qty * a.unit_price) AS berechnet FROM Verkauf v JOIN Position p ON p.sale_id = v.sale_id JOIN Artikel a ON a.article_id = p.article_id GROUP BY v.sale_id, v.total_price ORDER BY v.sale_id;
```

```text
mysql> SELECT v.sale_id, v.total_price, SUM(p.qty * a.unit_price) AS berechnet FROM Verkauf v JOIN Position p ON p.sale_id = v.sale_id JOIN Artikel a ON a.article_id = p.article_id GROUP BY v.sale_id, v.total_price ORDER BY v.sale_id;
+---------+-------------+-----------+
| sale_id | total_price | berechnet |
+---------+-------------+-----------+
|       1 |       20.00 |     20.00 |
|       2 |       30.00 |     30.00 |
|       3 |      300.00 |    300.00 |
|       4 |       20.00 |     20.00 |
|       5 |     1000.00 |   1000.00 |
|       6 |      820.00 |    820.00 |
|       7 |     2500.00 |   2500.00 |
|       8 |     2500.00 |   2500.00 |
|       9 |       60.00 |     60.00 |
+---------+-------------+-----------+
9 rows in set (0.00 sec)
```

In jeder Zeile sind `total_price` und `berechnet` gleich (z. B. Verkauf 6: 820.00 und 820.00).
