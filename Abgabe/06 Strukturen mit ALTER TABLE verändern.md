[← Inhaltsverzeichnis](README.md)

# 6 Strukturen mit ALTER TABLE verändern

`ALTER TABLE` verändert eine bestehende Tabelle, ohne sie neu anzulegen (DDL, wie `CREATE TABLE`).

## A4.1.4 Fremdschlüssel nachträglich mit ALTER TABLE

**Aufgabe:** Die Beziehungen zwischen den Tabellen nachträglich per `ALTER TABLE` als Fremdschlüssel ergänzen.

**SQL-Statement** (Beispiel mit der ersten der fünf Regeln, alle fünf `ALTER TABLE`-Statements (`Artikel`, zweimal `Verkauf`, zweimal `Position`) stehen vollständig in [Kapitel 4](04%20Tabellen%20verknüpfen.md), die Datei liegt unter [sql/02_integritaet.sql](sql/02_integritaet.sql)):

```sql
ALTER TABLE Artikel
    ADD CONSTRAINT fk_artikel_hersteller
    FOREIGN KEY (manufacturer_id)
    REFERENCES Hersteller (manufacturer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;
```

**Beschreibung:** Weil die Fremdschlüssel nicht schon in `CREATE TABLE` stehen, ist die Reihenfolge beim Anlegen egal, und Struktur und Integritätsregeln liegen in getrennten Dateien. `ADD CONSTRAINT` vergibt den Namen, `FOREIGN KEY ... REFERENCES` legt Spalte und Elterntabelle fest.

**Ergebnis:** Fünf Mal `Query OK, 0 rows affected`, jeweils `Records: 0  Duplicates: 0  Warnings: 0`. Die echte Konsolenausgabe des `source`-Aufrufs, die gespeicherten Regeln und die Testfälle stehen in [Kapitel 4](04%20Tabellen%20verknüpfen.md).

## Z4.1 Spalte hinzufügen

Die folgenden Änderungen stehen in [sql/04_alter.sql](sql/04_alter.sql) und laufen nach den Skripten 01 bis 03. Ausgeführt mit `mysql -t -vvv < 04_alter.sql` gegen `lf8` (MySQL 8.4.13), die Ausgaben sind gekürzt.

**Aufgabe:** Kunden sollen optional eine E-Mail-Adresse haben.

**SQL-Statement:**

```sql
ALTER TABLE Kunde ADD COLUMN email VARCHAR(100) NULL AFTER street;
DESCRIBE Kunde;
```

**Beschreibung:** `NULL` bleibt erlaubt, weil für die neun Kunden keine Adresse vorliegt. `AFTER street` setzt die Spalte hinter die Straße.

**Ergebnis:**

```text
Query OK, 0 rows affected (0.03 sec)
Records: 0  Duplicates: 0  Warnings: 0

...
| street      | varchar(100) | YES  |     | NULL    |                |
| email       | varchar(100) | YES  |     | NULL    |                |
| country     | varchar(50)  | NO   |     | NULL    |                |
9 rows in set (0.00 sec)
```

## Z4.1 Spalte ändern und umbenennen

**Aufgabe:** Die Länge der Spalte erweitern und sie umbenennen.

**SQL-Statement:**

```sql
ALTER TABLE Kunde MODIFY COLUMN email VARCHAR(150) NULL;
ALTER TABLE Kunde RENAME COLUMN email TO mail;
SHOW COLUMNS FROM Kunde LIKE 'mail';
```

**Beschreibung:** 100 Zeichen sind für E-Mail-Adressen knapp, der Name soll kürzer werden. `MODIFY COLUMN` ändert Typ und Eigenschaften (die komplette Definition muss dastehen, auch `NULL`), `RENAME COLUMN` nur den Namen.

**Ergebnis:**

```text
Query OK, 0 rows affected (0.01 sec)
Query OK, 0 rows affected (0.03 sec)

| Field | Type         | Null | Key | Default | Extra |
| mail  | varchar(150) | YES  |     | NULL    |       |
```

**Gegenprobe:** Verkürzt man eine Spalte unter die Länge vorhandener Werte, bricht der Server ab, statt Daten abzuschneiden (strenger SQL-Modus).

```sql
ALTER TABLE Kunde MODIFY COLUMN surname VARCHAR(5) NOT NULL;
```

```text
ERROR 1265 (01000): Data truncated for column 'surname' at row 1
```

Der Nachname `Blotzek` hat sieben Zeichen, die Tabelle blieb unverändert. Am 03.12.2026 haben wir den Fall noch einmal mit Protokoll wiederholt ([protokolle/Z4_1_fehlerfaelle_2026-12-03.txt](protokolle/Z4_1_fehlerfaelle_2026-12-03.txt)): gleiche Meldung, und `SHOW COLUMNS FROM Kunde LIKE 'surname'` zeigt danach weiterhin `varchar(50)`.

## Z4.1 Spalte mit Standardwert

**Aufgabe:** Für Artikel soll es einen Lagerbestand geben, und wir wollen sehen, was mit den bestehenden Zeilen passiert.

**SQL-Statement:**

```sql
ALTER TABLE Artikel ADD COLUMN stock INT NOT NULL DEFAULT 0;
SELECT article_id, article, stock FROM Artikel WHERE article_id <= 3;
```

**Beschreibung:** `NOT NULL DEFAULT 0` gibt auch den elf vorhandenen Artikeln sofort einen gültigen Wert.

**Ergebnis:**

```text
| article_id | article  | stock |
|          1 | Tastatur |     0 |
|          2 | Maus     |     0 |
|          3 | Drucker  |     0 |
```

## Z4.1 Regel und Index ergänzen

**Aufgabe:** Ein Preis darf nie 0 oder negativ sein, und Suchen nach der Artikelbezeichnung sollen schneller werden. Die Regel wird mit einem absichtlich falschen Wert getestet.

**SQL-Statement:**

```sql
ALTER TABLE Artikel ADD CONSTRAINT chk_artikel_preis CHECK (unit_price > 0);
ALTER TABLE Artikel ADD INDEX idx_artikel_bezeichnung (article);
SHOW CREATE TABLE Artikel;
```

**Beschreibung:** `CHECK` ist eine Wertebereichsregel, der Index beschleunigt Suchen nach `article`. Beim `CHECK` meldet der Server `11 rows affected`, weil er alle vorhandenen Zeilen gegen die neue Regel prüft.

**Ergebnis:**

```text
Query OK, 11 rows affected (0.14 sec)
Records: 11  Duplicates: 0  Warnings: 0

Query OK, 0 rows affected (0.04 sec)
Records: 0  Duplicates: 0  Warnings: 0
```

In `SHOW CREATE TABLE Artikel` stehen danach:

```text
  `stock` int NOT NULL DEFAULT '0',
  KEY `idx_artikel_bezeichnung` (`article`),
  CONSTRAINT `chk_artikel_preis` CHECK ((`unit_price` > 0))
```

**Test der Regel** (in `04_alter.sql` nur auskommentiert, damit das Skript fehlerfrei durchläuft):

```sql
INSERT INTO Artikel (manufacturer_id, article, unit_price) VALUES (1, 'Fehlpreis', -5.00);
```

```text
ERROR 3819 (HY000): Check constraint 'chk_artikel_preis' is violated.
```

Die Regel greift, der Artikel wurde nicht gespeichert (weiterhin 11 Artikel). In der protokollierten Wiederholung am 03.12.2026 auf dem ersten Aufbau (gleiche Datei wie oben) kam dieselbe Meldung, die Artikelzahl blieb dort bei 10, danach haben wir die Testregel mit `DROP CHECK` wieder entfernt. Den kompletten Lauf von `04_alter.sql` an diesem Tag enthält [protokolle/Z4_1_04_alter_2026-12-03.txt](protokolle/Z4_1_04_alter_2026-12-03.txt).

## Z4.1 Änderungen zurückbauen

**Aufgabe:** Alle Änderungen rückgängig machen, sodass die Struktur wieder dem Stand nach `01_struktur.sql` und `02_integritaet.sql` entspricht.

**SQL-Statement:**

```sql
ALTER TABLE Artikel DROP CHECK chk_artikel_preis;
ALTER TABLE Artikel DROP INDEX idx_artikel_bezeichnung;
ALTER TABLE Artikel DROP COLUMN stock;
ALTER TABLE Kunde DROP COLUMN mail;
SHOW CREATE TABLE Artikel;
```

**Beschreibung:** Jede Änderung wird einzeln zurückgenommen. `DROP COLUMN` entfernt die Spalte samt Inhalt endgültig, in einer echten Datenbank müsste man vorher sichern. Hier waren die Spalten leer bzw. nur mit dem Standardwert gefüllt.

**Ergebnis:**

```text
Query OK, 0 rows affected (0.01 sec)
Query OK, 0 rows affected (0.03 sec)
Query OK, 0 rows affected (0.03 sec)
Query OK, 0 rows affected (0.03 sec)
```

**Soll-Stand:** Nach dem Zurückbauen muss `Artikel` wieder so aussehen wie nach `01_struktur.sql` und `02_integritaet.sql`. Das ist der Stand, den `SHOW CREATE TABLE Artikel` in [Kapitel 4](04%20Tabellen%20verknüpfen.md) gezeigt hat (aus dem Protokoll `/tmp/A4_1_4.txt` vom ersten Aufbau mit 8.4.11, vor den Daten und vor allen Z4.1-Änderungen):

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
```

**Nachweis:** Je ein `mysqldump --no-data` (ohne `AUTO_INCREMENT`-Zähler) vor und nach dem Skript, per `diff` verglichen, keine Unterschiede (je 99 Zeilen). Der Vergleich belegt, dass die gesamte Struktur nach dem Zurückbauen genau dem Soll-Stand entspricht, also auch `Artikel` ohne `stock`, ohne Index `idx_artikel_bezeichnung` und ohne `chk_artikel_preis`, und `Kunde` ohne `mail`. Das Skript lief außerdem ein zweites Mal fehlerfrei, ist also wiederholbar.

**Wiederholung am 03.12.2026:** Zur Kontrolle haben wir `04_alter.sql` noch einmal auf dem ersten Aufbau (8.4.11) laufen lassen, mit `mysql -t -vvv lf8 < 04_alter.sql`. Alle Anweisungen liefen ohne Fehler. Dort gibt es nur 10 Artikel, weil wir in A4.2.3 den Testartikel B (ID 102) gelöscht haben, deshalb meldet der `CHECK` hier `10 rows affected`. Die Ausgabe von `SHOW CREATE TABLE Artikel` am Ende des Skripts (Tabellenrahmen weggelassen):

```text
ALTER TABLE Kunde DROP COLUMN mail
Query OK, 0 rows affected (0.04 sec)
Records: 0  Duplicates: 0  Warnings: 0

SHOW CREATE TABLE Artikel
| Artikel | CREATE TABLE `Artikel` (
  `article_id` int NOT NULL AUTO_INCREMENT,
  `manufacturer_id` int NOT NULL,
  `article` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`article_id`),
  KEY `fk_artikel_hersteller` (`manufacturer_id`),
  CONSTRAINT `fk_artikel_hersteller` FOREIGN KEY (`manufacturer_id`) REFERENCES `Hersteller` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=902 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci |
1 row in set (0.00 sec)
```

Bis auf den `AUTO_INCREMENT`-Zähler (ein Zählerstand, keine Struktur) ist das genau der Soll-Stand von oben: kein `stock`, kein `idx_artikel_bezeichnung`, kein `chk_artikel_preis`. Auch hier ergab der `diff` der beiden `mysqldump --no-data` vor und nach dem Lauf keine Unterschiede (je 135 Zeilen).
