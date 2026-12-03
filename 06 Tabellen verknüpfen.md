[← Inhaltsverzeichnis](README.md)

# 6 Tabellen verknüpfen

## A4.1.4 Beziehungen und Regeln festlegen

**Aufgabe:** Für jede der fünf Beziehungen des Modells einen Fremdschlüssel anlegen und `ON UPDATE` und `ON DELETE` fachlich festlegen.

**Beschreibung:** Ein Fremdschlüssel sorgt dafür, dass ein Wert in der Kindtabelle nur vorkommt, wenn es den passenden Satz in der Elterntabelle gibt. Überall gilt `ON UPDATE CASCADE`. Bei `ON DELETE` entscheidet die Fachlichkeit:

| Regel | Kind zu Eltern | ON UPDATE | Begründung ON UPDATE | ON DELETE | Begründung ON DELETE |
| --- | --- | --- | --- | --- | --- |
| `fk_artikel_hersteller` | `Artikel` zu `Hersteller` | CASCADE | geänderte Hersteller-ID zieht in `Artikel` mit | RESTRICT | Sortiment soll nicht still verschwinden |
| `fk_verkauf_kunde` | `Verkauf` zu `Kunde` | CASCADE | geänderte Kunden-ID zieht in `Verkauf` mit | RESTRICT | Verkäufe sind Belege, ein Kunde mit Verkäufen bleibt |
| `fk_verkauf_verkaeufer` | `Verkauf` zu `Verkaeufer` | CASCADE | geänderte Verkäufer-ID zieht in `Verkauf` mit | RESTRICT | wie bei Kunde |
| `fk_position_verkauf` | `Position` zu `Verkauf` | CASCADE | geänderte Verkaufs-ID zieht in `Position` mit, sie ist Teil des Primärschlüssels | **CASCADE** | Positionen gibt es nur als Teil ihres Verkaufs, ohne Verkauf wären sie Datenmüll |
| `fk_position_artikel` | `Position` zu `Artikel` | CASCADE | geänderte Artikel-ID zieht in `Position` mit | RESTRICT | CASCADE würde sonst Verkaufspositionen und Umsätze vernichten |

Warum `ON UPDATE CASCADE`: Ändert sich der referenzierte Schlüssel einer Elternzeile, pflanzt sich die Änderung sonst nicht in die Kindtabellen fort. Mit `RESTRICT` würde der Server die Änderung ablehnen, solange Kindzeilen existieren, man müsste sie erst von Hand umhängen. `CASCADE` zieht die Kindzeilen automatisch nach. Praktisch kommt das selten vor, weil künstliche `AUTO_INCREMENT`-Schlüssel nie geändert werden. Die Regel kostet nichts und deckt den Ausnahmefall trotzdem sauber ab (Test 2 weiter unten zeigt es).

`SET NULL` kommt nicht vor, weil alle Fremdschlüsselspalten `NOT NULL` sind.

**SQL-Statement:** In diesem Schritt legen wir nur die Regeln fest. Die fünf `ALTER TABLE ... ADD CONSTRAINT`-Anweisungen dazu stehen im nächsten Abschnitt.

**Ergebnis:** Die Entscheidungstabelle oben: fünf benannte Regeln, überall `ON UPDATE CASCADE`, viermal `ON DELETE RESTRICT` und einmal `ON DELETE CASCADE` (`fk_position_verkauf`).

## A4.1.4 Fremdschlüssel anlegen und prüfen

**Aufgabe:** `02_integritaet.sql` mit `ALTER TABLE` ausführen und die gespeicherten Regeln kontrollieren.

**SQL-Statement** (`02_integritaet.sql`, Kommentare hier weggelassen, die vollständige Datei mit Kommentaren liegt unter [sql/02_integritaet.sql](sql/02_integritaet.sql)):

```sql
USE lf8;

ALTER TABLE Artikel
    ADD CONSTRAINT fk_artikel_hersteller
    FOREIGN KEY (manufacturer_id)
    REFERENCES Hersteller (manufacturer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

ALTER TABLE Verkauf
    ADD CONSTRAINT fk_verkauf_kunde
    FOREIGN KEY (customer_id)
    REFERENCES Kunde (customer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

ALTER TABLE Verkauf
    ADD CONSTRAINT fk_verkauf_verkaeufer
    FOREIGN KEY (salesperson_id)
    REFERENCES Verkaeufer (salesperson_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

ALTER TABLE Position
    ADD CONSTRAINT fk_position_verkauf
    FOREIGN KEY (sale_id)
    REFERENCES Verkauf (sale_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE;

ALTER TABLE Position
    ADD CONSTRAINT fk_position_artikel
    FOREIGN KEY (article_id)
    REFERENCES Artikel (article_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;
```

Ausgeführt mit `source /tmp/lf8/02_integritaet.sql`.

**Beschreibung:** `ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES` legt je eine benannte Regel an (`fk_<kindtabelle>_<elterntabelle>`), so lassen sich Fehlermeldungen später zuordnen. Die Tabellen waren beim Ausführen noch leer, damit kein Datensatz die neue Regel verletzen kann.

**Ergebnis** (Datei `/tmp/A4_1_4.txt`, leere Zeilen weggelassen):

```text
mysql> source /tmp/lf8/02_integritaet.sql
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Database changed
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.14 sec)
Records: 0  Duplicates: 0  Warnings: 0
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.14 sec)
Records: 0  Duplicates: 0  Warnings: 0
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.17 sec)
Records: 0  Duplicates: 0  Warnings: 0
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.12 sec)
Records: 0  Duplicates: 0  Warnings: 0
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.01 sec)
Query OK, 0 rows affected (0.15 sec)
Records: 0  Duplicates: 0  Warnings: 0
```

Die fünf `ALTER TABLE`-Anweisungen stehen als die fünf Rückmeldungen mit `Records: 0  Duplicates: 0  Warnings: 0` (0,12 bis 0,17 Sekunden), es gab keine Fehlermeldung. Die übrigen Rückmeldungen mit `Query OK, 0 rows affected` gehören zu den Kommentarzeilen und zu `USE lf8;` (`Database changed`).

**Gespeicherte Regeln:**

```sql
SHOW CREATE TABLE Artikel\G
SHOW CREATE TABLE Verkauf\G
SHOW CREATE TABLE Position\G
```

```text
mysql> SHOW CREATE TABLE Artikel\G
*************************** 1. row ***************************
       Table: Artikel
Create Table: CREATE TABLE `Artikel` (
  `article_id` int NOT NULL AUTO_INCREMENT,
  `manufacturer_id` int NOT NULL,
  `article` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`article_id`),
  KEY `fk_artikel_hersteller` (`manufacturer_id`),
  CONSTRAINT `fk_artikel_hersteller` FOREIGN KEY (`manufacturer_id`) REFERENCES `Hersteller` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)

mysql> SHOW CREATE TABLE Verkauf\G
*************************** 1. row ***************************
       Table: Verkauf
Create Table: CREATE TABLE `Verkauf` (
  `sale_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `salesperson_id` int NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`sale_id`),
  KEY `fk_verkauf_kunde` (`customer_id`),
  KEY `fk_verkauf_verkaeufer` (`salesperson_id`),
  CONSTRAINT `fk_verkauf_kunde` FOREIGN KEY (`customer_id`) REFERENCES `Kunde` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_verkauf_verkaeufer` FOREIGN KEY (`salesperson_id`) REFERENCES `Verkaeufer` (`salesperson_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)

mysql> SHOW CREATE TABLE Position\G
*************************** 1. row ***************************
       Table: Position
Create Table: CREATE TABLE `Position` (
  `sale_id` int NOT NULL,
  `position_no` int NOT NULL,
  `article_id` int NOT NULL,
  `qty` int NOT NULL,
  PRIMARY KEY (`sale_id`,`position_no`),
  KEY `fk_position_artikel` (`article_id`),
  CONSTRAINT `fk_position_artikel` FOREIGN KEY (`article_id`) REFERENCES `Artikel` (`article_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_position_verkauf` FOREIGN KEY (`sale_id`) REFERENCES `Verkauf` (`sale_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)
```

MySQL legt zu jedem Fremdschlüssel automatisch einen Index an. Bei `Position.sale_id` ist keiner nötig, weil der Primärschlüssel damit beginnt.

**Übersicht der Regeln aus dem Server:**

```sql
SELECT constraint_name, table_name, referenced_table_name, update_rule, delete_rule FROM information_schema.referential_constraints WHERE constraint_schema = 'lf8' ORDER BY constraint_name;
```

```text
mysql> SELECT constraint_name, table_name, referenced_table_name, update_rule, delete_rule FROM information_schema.referential_constraints WHERE constraint_schema = 'lf8' ORDER BY constraint_name;
+-----------------------+------------+-----------------------+-------------+-------------+
| CONSTRAINT_NAME       | TABLE_NAME | REFERENCED_TABLE_NAME | UPDATE_RULE | DELETE_RULE |
+-----------------------+------------+-----------------------+-------------+-------------+
| fk_artikel_hersteller | Artikel    | Hersteller            | CASCADE     | RESTRICT    |
| fk_position_artikel   | Position   | Artikel               | CASCADE     | RESTRICT    |
| fk_position_verkauf   | Position   | Verkauf               | CASCADE     | CASCADE     |
| fk_verkauf_kunde      | Verkauf    | Kunde                 | CASCADE     | RESTRICT    |
| fk_verkauf_verkaeufer | Verkauf    | Verkaeufer            | CASCADE     | RESTRICT    |
+-----------------------+------------+-----------------------+-------------+-------------+
5 rows in set (0.01 sec)
```

**Testfälle:** Nach dem Laden der Daten aus [Kapitel 7](07%20Tabellen%20mit%20Daten%20füllen.md) haben wir jede Regel getestet, jeweils in einer Transaktion (`START TRANSACTION` bis `ROLLBACK`) und ohne die Fremdschlüsselprüfung auszuschalten. Die Tabelle gibt die Übersicht, darunter stehen alle Testfälle mit SQL und der echten Konsolenausgabe aus der Datei `/tmp/A4_1_4_tests.txt`.

| Regel | Erlaubter Fall | Unzulässiger Fall | Tatsächlich |
| --- | --- | --- | --- |
| `fk_artikel_hersteller` | `INSERT` Artikel mit Hersteller 5 | `INSERT` mit Hersteller 99, `DELETE` Hersteller 1 | Insert OK, dann `ERROR 1452` und `ERROR 1451` |
| `fk_artikel_hersteller` (ON UPDATE) | Hersteller 4 auf ID 50 ändern | | Artikel 5 zeigte danach `manufacturer_id` 50, nach `ROLLBACK` wieder 4 |
| `fk_verkauf_kunde` | die 9 Verkäufe aus `03_testdaten.sql` | `INSERT` mit Kunde 99, `DELETE` Kunde 1 | Laden OK, dann `ERROR 1452` und `ERROR 1451` |
| `fk_verkauf_verkaeufer` | wie oben | `INSERT` mit Verkäufer 99, `DELETE` Verkäufer 1 | Laden OK, dann `ERROR 1452` und `ERROR 1451` |
| `fk_position_verkauf` | die 11 Positionen | `INSERT` zu Verkauf 99 | Laden OK, dann `ERROR 1452` |
| `fk_position_verkauf` (ON DELETE CASCADE) | `DELETE FROM Verkauf WHERE sale_id = 6` | | Positionen zu Verkauf 6 von 2 auf 0, nach `ROLLBACK` wieder 2 |
| `fk_position_artikel` | Positionen mit vorhandenem Artikel | `INSERT` mit Artikel 999, `DELETE` Artikel 1 | `ERROR 1452` und `ERROR 1451` |

**Test 1: Artikel zu Hersteller (`fk_artikel_hersteller`, ON DELETE RESTRICT)**

Die Transaktion beginnt, ein Artikel mit vorhandenem Hersteller 5 geht durch, einer mit Hersteller 99 scheitert mit Fehler 1452, und das Löschen von Hersteller 1 (hat Artikel) scheitert mit Fehler 1451.

```sql
START TRANSACTION;
INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (900, 5, 'FK-Test erlaubt', 1.00);
INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (901, 99, 'FK-Test Hersteller fehlt', 1.00);
DELETE FROM Hersteller WHERE manufacturer_id = 1;
```

```text
mysql> START TRANSACTION;
Query OK, 0 rows affected (0.00 sec)
mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (900, 5, 'FK-Test erlaubt', 1.00);
Query OK, 1 row affected (0.00 sec)
mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (901, 99, 'FK-Test Hersteller fehlt', 1.00);
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`lf8`.`Artikel`, CONSTRAINT `fk_artikel_hersteller` FOREIGN KEY (`manufacturer_id`) REFERENCES `Hersteller` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
mysql> DELETE FROM Hersteller WHERE manufacturer_id = 1;
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`lf8`.`Artikel`, CONSTRAINT `fk_artikel_hersteller` FOREIGN KEY (`manufacturer_id`) REFERENCES `Hersteller` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
```

**Test 2: ON UPDATE CASCADE**

Die ID von Hersteller 4 wird auf 50 geändert. Artikel 5 (Festplatte) gehört zu Hersteller 4 und zieht automatisch mit.

```sql
UPDATE Hersteller SET manufacturer_id = 50 WHERE manufacturer_id = 4;
SELECT article_id, manufacturer_id, article FROM Artikel WHERE article_id = 5;
```

```text
mysql> UPDATE Hersteller SET manufacturer_id = 50 WHERE manufacturer_id = 4;
Query OK, 1 row affected (0.00 sec)
Rows matched: 1  Changed: 1  Warnings: 0
mysql> SELECT article_id, manufacturer_id, article FROM Artikel WHERE article_id = 5;
+------------+-----------------+------------+
| article_id | manufacturer_id | article    |
+------------+-----------------+------------+
|          5 |              50 | Festplatte |
+------------+-----------------+------------+
1 row in set (0.01 sec)
```

**Test 3: Verkauf zu Kunde und Verkäufer (`fk_verkauf_kunde`, `fk_verkauf_verkaeufer`)**

Ein Verkauf mit nicht vorhandenem Kunden 99 beziehungsweise Verkäufer 99 wird abgelehnt (1452), Kunde 1 und Verkäufer 1 haben Verkäufe und lassen sich nicht löschen (1451).

```sql
INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES (900, 99, 1, 1.00);
DELETE FROM Kunde WHERE customer_id = 1;
INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES (901, 1, 99, 1.00);
DELETE FROM Verkaeufer WHERE salesperson_id = 1;
```

```text
mysql> INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES (900, 99, 1, 1.00);
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`lf8`.`Verkauf`, CONSTRAINT `fk_verkauf_kunde` FOREIGN KEY (`customer_id`) REFERENCES `Kunde` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
mysql> DELETE FROM Kunde WHERE customer_id = 1;
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`lf8`.`Verkauf`, CONSTRAINT `fk_verkauf_kunde` FOREIGN KEY (`customer_id`) REFERENCES `Kunde` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
mysql> INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES (901, 1, 99, 1.00);
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`lf8`.`Verkauf`, CONSTRAINT `fk_verkauf_verkaeufer` FOREIGN KEY (`salesperson_id`) REFERENCES `Verkaeufer` (`salesperson_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
mysql> DELETE FROM Verkaeufer WHERE salesperson_id = 1;
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`lf8`.`Verkauf`, CONSTRAINT `fk_verkauf_verkaeufer` FOREIGN KEY (`salesperson_id`) REFERENCES `Verkaeufer` (`salesperson_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
```

**Test 4: Position zu Verkauf und Artikel (`fk_position_verkauf`, `fk_position_artikel`)**

Eine Position zu Verkauf 99 und eine zu Artikel 999 werden abgelehnt (1452). Artikel 1 kommt in Positionen vor und lässt sich nicht löschen (1451).

```sql
INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES (99, 1, 1, 1);
INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES (1, 2, 999, 1);
DELETE FROM Artikel WHERE article_id = 1;
```

```text
mysql> INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES (99, 1, 1, 1);
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`lf8`.`Position`, CONSTRAINT `fk_position_verkauf` FOREIGN KEY (`sale_id`) REFERENCES `Verkauf` (`sale_id`) ON DELETE CASCADE ON UPDATE CASCADE)
mysql> INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES (1, 2, 999, 1);
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails (`lf8`.`Position`, CONSTRAINT `fk_position_artikel` FOREIGN KEY (`article_id`) REFERENCES `Artikel` (`article_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
mysql> DELETE FROM Artikel WHERE article_id = 1;
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails (`lf8`.`Position`, CONSTRAINT `fk_position_artikel` FOREIGN KEY (`article_id`) REFERENCES `Artikel` (`article_id`) ON DELETE RESTRICT ON UPDATE CASCADE)
```

**Test 5: ON DELETE CASCADE (`fk_position_verkauf`)**

Verkauf 6 hat zwei Positionen. Wird der Verkauf gelöscht, verschwinden die Positionen mit.

```sql
SELECT COUNT(*) AS positionen_verkauf_6 FROM Position WHERE sale_id = 6;
DELETE FROM Verkauf WHERE sale_id = 6;
SELECT COUNT(*) AS positionen_verkauf_6 FROM Position WHERE sale_id = 6;
```

```text
mysql> SELECT COUNT(*) AS positionen_verkauf_6 FROM Position WHERE sale_id = 6;
+----------------------+
| positionen_verkauf_6 |
+----------------------+
|                    2 |
+----------------------+
1 row in set (0.00 sec)
mysql> DELETE FROM Verkauf WHERE sale_id = 6;
Query OK, 1 row affected (0.00 sec)
mysql> SELECT COUNT(*) AS positionen_verkauf_6 FROM Position WHERE sale_id = 6;
+----------------------+
| positionen_verkauf_6 |
+----------------------+
|                    0 |
+----------------------+
1 row in set (0.00 sec)
```

**Test 6: ROLLBACK und Nachkontrolle**

Mit `ROLLBACK` wird alles zurückgenommen, auch der erlaubte Insert (Artikel 900) und die geänderte Hersteller-ID.

```sql
ROLLBACK;
SELECT COUNT(*) AS positionen_verkauf_6, (SELECT COUNT(*) FROM Verkauf) AS verkaeufe, (SELECT COUNT(*) FROM Artikel) AS artikel FROM Position WHERE sale_id = 6;
SELECT article_id, manufacturer_id FROM Artikel WHERE article_id = 5;
```

```text
mysql> ROLLBACK;
Query OK, 0 rows affected (0.00 sec)
mysql> SELECT COUNT(*) AS positionen_verkauf_6, (SELECT COUNT(*) FROM Verkauf) AS verkaeufe, (SELECT COUNT(*) FROM Artikel) AS artikel FROM Position WHERE sale_id = 6;
+----------------------+-----------+---------+
| positionen_verkauf_6 | verkaeufe | artikel |
+----------------------+-----------+---------+
|                    2 |         9 |      11 |
+----------------------+-----------+---------+
1 row in set (0.00 sec)
mysql> SELECT article_id, manufacturer_id FROM Artikel WHERE article_id = 5;
+------------+-----------------+
| article_id | manufacturer_id |
+------------+-----------------+
|          5 |               4 |
+------------+-----------------+
1 row in set (0.01 sec)
```

Merkregel: 1452 heißt, die **Kindzeile** findet keinen Elternsatz. 1451 heißt, die **Elternzeile** hat noch Kinder. Nach dem `ROLLBACK` war alles wie vorher (2 Positionen bei Verkauf 6, 9 Verkäufe, 11 Artikel, Artikel 5 wieder bei Hersteller 4).
