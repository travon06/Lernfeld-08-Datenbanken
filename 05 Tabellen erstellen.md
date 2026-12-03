[← Inhaltsverzeichnis](README.md)

# 5 Tabellen erstellen

## A4.1.2 Tabellen im SQL-Skript definieren

**Aufgabe:** Für jede Tabelle des Modells `CREATE TABLE` mit Datentypen, NULL-Regeln und Primärschlüsseln in `01_struktur.sql` schreiben. Referenzierte Tabellen stehen vor den abhängigen.

**Beschreibung:**

- Es entstehen sechs Tabellen mit 27 Spalten (22 Attribute aus dem ER-Modell plus 5 Fremdschlüsselspalten, die Regeln dazu folgen in [Kapitel 6](06%20Tabellen%20verknüpfen.md)).
- IDs sind `INT NOT NULL AUTO_INCREMENT`, Geldbeträge `DECIMAL(10,2)`, weil `FLOAT` Cent-Beträge nur binär annähert und Summen verfälschen würde. `birthdate` ist ein echtes `DATE`.
- `plz` ist `VARCHAR(10)` und `street` `VARCHAR(100)`, beide NULL erlaubt. Die PLZ ist Text, damit führende Nullen und Auslandsformate möglich sind.
- `Position` ist eine schwache Entität (gibt es nur als Teil eines Verkaufs), ihr Primärschlüssel besteht aus `sale_id` und `position_no`. `position_no` zählt pro Verkauf ab 1 und hat deshalb kein `AUTO_INCREMENT`.
- Die Längen der Textspalten sind so gewählt: `VARCHAR(50)` für Nachname, Vorname und Land, `VARCHAR(80)` für den Ort (Ortsnamen sind oft länger als Personennamen, der längste in den Daten ist `Bergen op Zoom` mit 14 Zeichen) und `VARCHAR(100)` für Herstellername und Artikelbezeichnung (Produktbezeichnungen tragen häufig Zusätze). Die Grenzen liegen deutlich über den vorhandenen Werten und sind trotzdem begrenzt. `VARCHAR` belegt nur den tatsächlich gebrauchten Platz, die Reserve kostet also kaum etwas.
- Standardwerte setzen wir nirgends, damit eine vergessene Menge als Fehler auffällt statt still mit 1 gefüllt zu werden.

**SQL-Statement** (Tabellenteil von `01_struktur.sql`, Kommentare hier weggelassen, die vollständige Datei mit Kommentaren liegt unter [sql/01_struktur.sql](sql/01_struktur.sql)):

```sql
CREATE TABLE Kunde (
    customer_id INT          NOT NULL AUTO_INCREMENT,
    surname     VARCHAR(50)  NOT NULL,
    name        VARCHAR(50)  NOT NULL,
    birthdate   DATE         NOT NULL,
    plz         VARCHAR(10),
    city        VARCHAR(80)  NOT NULL,
    street      VARCHAR(100),
    country     VARCHAR(50)  NOT NULL,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Verkaeufer (
    salesperson_id INT         NOT NULL AUTO_INCREMENT,
    surname        VARCHAR(50) NOT NULL,
    name           VARCHAR(50) NOT NULL,
    country        VARCHAR(50) NOT NULL,
    PRIMARY KEY (salesperson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Hersteller (
    manufacturer_id INT          NOT NULL AUTO_INCREMENT,
    name            VARCHAR(100) NOT NULL,
    country         VARCHAR(50)  NOT NULL,
    PRIMARY KEY (manufacturer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Artikel (
    article_id      INT           NOT NULL AUTO_INCREMENT,
    manufacturer_id INT           NOT NULL,
    article         VARCHAR(100)  NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (article_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Verkauf (
    sale_id        INT           NOT NULL AUTO_INCREMENT,
    customer_id    INT           NOT NULL,
    salesperson_id INT           NOT NULL,
    total_price    DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (sale_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Position (
    sale_id     INT NOT NULL,
    position_no INT NOT NULL,
    article_id  INT NOT NULL,
    qty         INT NOT NULL,
    PRIMARY KEY (sale_id, position_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Ergebnis:** Der Tabellenteil von `01_struktur.sql` mit sechs Tabellen und 27 Spalten steht. Ausgeführt und mit `DESCRIBE` und `SHOW CREATE TABLE` geprüft wird er im nächsten Abschnitt A4.1.3.

## A4.1.3 Tabellen anlegen und Struktur prüfen

**Aufgabe:** Das Skript in der Konsole ausführen und prüfen, ob die Tabellen wie geplant angelegt wurden.

**Beschreibung:** Der Clientbefehl `source` liest die Datei und führt alle Anweisungen aus. Beim ersten Versuch fand der Client die Datei nicht, weil wir sie mit falschem Pfad in den Container kopiert hatten (Clientfehler, kein Serverfehler). `SHOW TABLES` zeigte weiterhin `Empty set`, es war also nichts halb ausgeführt. Danach haben wir die Dateien neu kopiert und das Skript erneut gestartet. Beide Läufe stehen in der Protokolldatei `/tmp/A4_1_3.txt`. Im ersten lief der Client noch mit `latin1`, im zweiten mit `utf8mb4` (siehe [Kapitel 4](04%20Datenbank%20erstellen.md)).

**Erster Versuch (falscher Pfad, Client mit latin1):**

```text
mysql> SELECT VERSION(), @@character_set_client, @@character_set_connection, @@character_set_server, @@collation_server;
+-----------+------------------------+----------------------------+------------------------+--------------------+
| VERSION() | @@character_set_client | @@character_set_connection | @@character_set_server | @@collation_server |
+-----------+------------------------+----------------------------+------------------------+--------------------+
| 8.4.11    | latin1                 | latin1                     | utf8mb4                | utf8mb4_unicode_ci |
+-----------+------------------------+----------------------------+------------------------+--------------------+
1 row in set (0.00 sec)

mysql> source /tmp/lf8/01_struktur.sql
ERROR: 
Failed to open file '/tmp/lf8/01_struktur.sql', error: 2
mysql> SHOW WARNINGS;
Empty set (0.00 sec)

mysql> SHOW TABLES;
Empty set (0.01 sec)

mysql> DESCRIBE Kunde;
ERROR 1146 (42S02): Table 'lf8.Kunde' doesn't exist
```

`source` meldet `Failed to open file`, `SHOW WARNINGS` und `SHOW TABLES` zeigen `Empty set`, und `DESCRIBE Kunde` liefert `ERROR 1146` (die gleiche Fehlermeldung kam für die übrigen fünf Tabellen). Es wurde also nichts angelegt.

**Zweiter Versuch (richtiger Pfad, Client mit utf8mb4):**

**SQL-Statement** (mit `tee` protokolliert):

```sql
USE lf8;
SHOW TABLES;
source /tmp/lf8/01_struktur.sql
SHOW TABLES;
```

**Ergebnis** (leere Zeilen zwischen den Rückmeldungen weggelassen):

```text
mysql> USE lf8;
Database changed
mysql> SHOW TABLES;
Empty set (0.00 sec)

mysql> source /tmp/lf8/01_struktur.sql
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 1 row affected, 1 warning (0.01 sec)
Database changed
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.00 sec)
Query OK, 0 rows affected (0.05 sec)

mysql> SHOW WARNINGS;
Empty set (0.00 sec)
```

Die 28 Rückmeldungen `Query OK` und die eine Rückmeldung `Database changed` gehören zu den Anweisungen und Kommentarzeilen der Datei. Die Rückmeldung mit `1 warning` ist `CREATE DATABASE IF NOT EXISTS` (Note 1007, `lf8` existierte schon), sie wurde damals nicht einzeln mit `SHOW WARNINGS` angezeigt. Echte Arbeit sind die sechs Rückmeldungen mit 0,05 Sekunden für die `CREATE TABLE`-Anweisungen. Danach liefert `SHOW WARNINGS` `Empty set`.

**Strukturprüfung:**

```sql
SHOW TABLES;
DESCRIBE Kunde;
DESCRIBE Position;
SHOW CREATE TABLE Kunde\G
SHOW CREATE TABLE Verkaeufer\G
SHOW CREATE TABLE Hersteller\G
SHOW CREATE TABLE Artikel\G
SHOW CREATE TABLE Verkauf\G
SHOW CREATE TABLE Position\G
SELECT table_name, engine, table_collation FROM information_schema.tables WHERE table_schema = 'lf8' ORDER BY table_name;
```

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
6 rows in set (0.00 sec)

mysql> DESCRIBE Kunde;
+-------------+--------------+------+-----+---------+----------------+
| Field       | Type         | Null | Key | Default | Extra          |
+-------------+--------------+------+-----+---------+----------------+
| customer_id | int          | NO   | PRI | NULL    | auto_increment |
| surname     | varchar(50)  | NO   |     | NULL    |                |
| name        | varchar(50)  | NO   |     | NULL    |                |
| birthdate   | date         | NO   |     | NULL    |                |
| plz         | varchar(10)  | YES  |     | NULL    |                |
| city        | varchar(80)  | NO   |     | NULL    |                |
| street      | varchar(100) | YES  |     | NULL    |                |
| country     | varchar(50)  | NO   |     | NULL    |                |
+-------------+--------------+------+-----+---------+----------------+
8 rows in set (0.00 sec)

mysql> DESCRIBE Position;
+-------------+------+------+-----+---------+-------+
| Field       | Type | Null | Key | Default | Extra |
+-------------+------+------+-----+---------+-------+
| sale_id     | int  | NO   | PRI | NULL    |       |
| position_no | int  | NO   | PRI | NULL    |       |
| article_id  | int  | NO   |     | NULL    |       |
| qty         | int  | NO   |     | NULL    |       |
+-------------+------+------+-----+---------+-------+
4 rows in set (0.00 sec)
```

`DESCRIBE` lief für alle sechs Tabellen, hier stehen `Kunde` und `Position` (zusammengesetzter Schlüssel) stellvertretend. `SHOW CREATE TABLE` für alle sechs Tabellen (Stand vor den Fremdschlüsseln):

```text
mysql> SHOW CREATE TABLE Kunde\G
*************************** 1. row ***************************
       Table: Kunde
Create Table: CREATE TABLE `Kunde` (
  `customer_id` int NOT NULL AUTO_INCREMENT,
  `surname` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `birthdate` date NOT NULL,
  `plz` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `street` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.01 sec)

mysql> SHOW CREATE TABLE Verkaeufer\G
*************************** 1. row ***************************
       Table: Verkaeufer
Create Table: CREATE TABLE `Verkaeufer` (
  `salesperson_id` int NOT NULL AUTO_INCREMENT,
  `surname` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`salesperson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)

mysql> SHOW CREATE TABLE Hersteller\G
*************************** 1. row ***************************
       Table: Hersteller
Create Table: CREATE TABLE `Hersteller` (
  `manufacturer_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`manufacturer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)

mysql> SHOW CREATE TABLE Artikel\G
*************************** 1. row ***************************
       Table: Artikel
Create Table: CREATE TABLE `Artikel` (
  `article_id` int NOT NULL AUTO_INCREMENT,
  `manufacturer_id` int NOT NULL,
  `article` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`article_id`)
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
  PRIMARY KEY (`sale_id`)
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
  PRIMARY KEY (`sale_id`,`position_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
1 row in set (0.00 sec)

mysql> SELECT table_name, engine, table_collation FROM information_schema.tables WHERE table_schema = 'lf8' ORDER BY table_name;
+------------+--------+--------------------+
| TABLE_NAME | ENGINE | TABLE_COLLATION    |
+------------+--------+--------------------+
| Artikel    | InnoDB | utf8mb4_unicode_ci |
| Hersteller | InnoDB | utf8mb4_unicode_ci |
| Kunde      | InnoDB | utf8mb4_unicode_ci |
| Position   | InnoDB | utf8mb4_unicode_ci |
| Verkaeufer | InnoDB | utf8mb4_unicode_ci |
| Verkauf    | InnoDB | utf8mb4_unicode_ci |
+------------+--------+--------------------+
6 rows in set (0.00 sec)
```

`information_schema.tables` bestätigt, dass alle sechs Tabellen die Engine `InnoDB` und die Kollation `utf8mb4_unicode_ci` haben (Abfrage und Ausgabe stehen am Ende des Blocks oben). Die Ausgabe von `SHOW CREATE TABLE` zeigt außerdem den Zeichensatz je Textspalte und, dass noch keine Fremdschlüssel existieren.

Tabellen, Spaltennamen, Datentypen und `NOT NULL`-Regeln stimmen mit `01_struktur.sql` und dem Tabellenmodell überein. Dass `plz` als `DEFAULT NULL` erscheint, ist gewollt: Eine nullbare Spalte hat implizit den Standardwert NULL.
