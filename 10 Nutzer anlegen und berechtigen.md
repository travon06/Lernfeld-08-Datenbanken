[← Inhaltsverzeichnis](README.md)

# 10 Nutzer anlegen und berechtigen

Ein Konto besteht in MySQL aus Benutzername und Host (`'name'@'host'`). `CREATE USER` legt es an, `GRANT` vergibt Rechte (getrennte Schritte). Ein Schema ist in MySQL dasselbe wie eine Datenbank, die Rechte gelten deshalb auf `lf8.*`. Alle Ausgaben dieses Kapitels stammen vom ersten Aufbau (MySQL 8.4.11, siehe die Versionsabfrage in A5.2).

## A5.1 Rechte planen

**Aufgabe:** Drei Aufgabenbereiche (Lesen, Datenpflege, Struktur bearbeiten) definieren und daraus die nötigen Rechte ableiten.

**Beschreibung:** Jede Rolle bekommt nur das, was sie in der Praxis braucht (minimale Rechte). Globale Rechte und `GRANT OPTION` vergeben wir nicht. Bei der Schemaentwicklung fehlt bewusst `DROP`, weil das Konto sonst alle Tabellen löschen könnte.

| Rolle | Konto | Rechte auf `lf8.*` | Bewusst nicht vergeben | Begründung |
| --- | --- | --- | --- | --- |
| Lesen | `lf8_lesen` | `SELECT` | `INSERT`, `UPDATE`, `DELETE`, `CREATE`, `ALTER`, `DROP`, `GRANT OPTION` | Auswertungen und Berichte brauchen nur Lesezugriff. Wer nichts ändern muss, soll es auch nicht können, dann kann ein Versehen keine Daten zerstören |
| Datenpflege | `lf8_pflege` | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | `CREATE`, `ALTER`, `DROP`, `INDEX`, `REFERENCES`, `CREATE USER`, `GRANT OPTION` | Die tägliche Arbeit mit den Daten (Verkäufe anlegen, Preise ändern, Testdaten löschen) braucht genau diese vier Rechte. Die Struktur der Tabellen gehört nicht dazu, sonst könnte die Datenpflege den Bauplan verändern |
| Struktur bearbeiten | `lf8_struktur` | `SELECT`, `CREATE`, `ALTER`, `INDEX`, `REFERENCES` | `INSERT`, `UPDATE`, `DELETE`, `DROP`, `GRANT OPTION`, alle globalen Rechte | Wer Tabellen anlegt und verändert, muss Fremdschlüssel setzen (`REFERENCES`), Indizes anlegen (`INDEX`) und die Ergebnisse ansehen (`SELECT`). Mit den Inhalten der Datensätze hat die Rolle nichts zu tun. `DROP` ist die gefährlichste Strukturoperation und bleibt beim Administrationskonto |

Die Datenpflege ändert Inhalte, aber nicht den Bauplan der Tabellen. Wer Strukturen ändert, braucht `REFERENCES` für Fremdschlüssel und `INDEX` für Indizes, aber nicht die Inhalte der Datensätze. Zu `REFERENCES`: Seit MySQL 8.0.22 muss dieses Recht auf der Elterntabelle (der referenzierten Tabelle) vorhanden sein, damit ein Fremdschlüssel darauf angelegt werden kann. Bei Rechten auf `lf8.*` gilt das für alle Tabellen der Datenbank.

**SQL-Statement:** keins, A5.1 ist die Planung. Die `CREATE USER`- und `GRANT`-Anweisungen dazu folgen in A5.2 und A5.3.

**Ergebnis:** Das Rechtekonzept in der Tabelle oben: drei Konten mit minimalen Rechten auf `lf8.*`, ohne globale Rechte, ohne `DROP` und ohne `GRANT OPTION`. In A5.3 bestätigt `SHOW GRANTS FOR`, dass die Konten genau diese Rechte haben.

## A5.2 Benutzerkonten anlegen

**Aufgabe:** Die drei lokalen Übungskonten mit Beispielpasswörtern anlegen und prüfen.

**Beschreibung:** Wir melden uns als `root` an (`docker exec -it -e MYSQL_PWD=root lf8-mysql mysql -h localhost -uroot`) und protokollieren mit `tee` nach `/tmp/A5_2.txt`. Alle Konten bekommen den Host `localhost`. Die Passwörter sind reine Übungspasswörter:

| Konto | Beispielpasswort |
| --- | --- |
| `lf8_lesen`@`localhost` | `LF8_Beispiel_Lesen_2026!` |
| `lf8_pflege`@`localhost` | `LF8_Beispiel_Pflege_2026!` |
| `lf8_struktur`@`localhost` | `LF8_Beispiel_Struktur_2026!` |

Das `LIKE 'lf8\_%'` braucht den Backslash, weil der Unterstrich sonst "beliebiges Zeichen" bedeutet.

**SQL-Statement:**

```sql
SELECT VERSION(), CURRENT_USER();
SELECT User, Host FROM mysql.user ORDER BY User, Host;
CREATE USER 'lf8_lesen'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Lesen_2026!';
CREATE USER 'lf8_pflege'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Pflege_2026!';
CREATE USER 'lf8_struktur'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Struktur_2026!';
SELECT User, Host FROM mysql.user ORDER BY User, Host;
SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
```

**Ergebnis** (Tabellenrahmen der Kontenlisten gekürzt):

```text
mysql> SELECT VERSION(), CURRENT_USER();
+-----------+----------------+
| VERSION() | CURRENT_USER() |
+-----------+----------------+
| 8.4.11    | root@localhost |
+-----------+----------------+

mysql> SELECT User, Host FROM mysql.user ORDER BY User, Host;
| mysql.infoschema | localhost |
| mysql.session    | localhost |
| mysql.sys        | localhost |
| root             | %         |
| root             | localhost |
| user             | %         |
6 rows in set (0.00 sec)

mysql> CREATE USER 'lf8_lesen'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Lesen_2026!';
Query OK, 0 rows affected (0.03 sec)

mysql> CREATE USER 'lf8_pflege'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Pflege_2026!';
Query OK, 0 rows affected (0.01 sec)

mysql> CREATE USER 'lf8_struktur'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Struktur_2026!';
Query OK, 0 rows affected (0.02 sec)

mysql> SELECT User, Host FROM mysql.user ORDER BY User, Host;
| lf8_lesen        | localhost |
| lf8_pflege       | localhost |
| lf8_struktur     | localhost |
| mysql.infoschema | localhost |
| mysql.session    | localhost |
| mysql.sys        | localhost |
| root             | %         |
| root             | localhost |
| user             | %         |
9 rows in set (0.00 sec)

mysql> SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
+--------------+-----------+
| User         | Host      |
+--------------+-----------+
| lf8_lesen    | localhost |
| lf8_pflege   | localhost |
| lf8_struktur | localhost |
+--------------+-----------+
3 rows in set (0.00 sec)
```

Die Liste hatte vorher 6 Konten, nachher 9, die vorhandenen Konten und die drei Systemkonten sind unverändert. `root` gibt es zweimal: `root@localhost` (nur im Container nutzbar) und `root@%` (von überall, wenn der Port erreichbar ist). Für eine Lernumgebung okay, in einer echten Umgebung wäre `root@%` ein Sicherheitsproblem.

## A5.3 Rechte vergeben und anzeigen

**Aufgabe:** Die in A5.1 geplanten Rechte mit `GRANT` vergeben und mit `SHOW GRANTS FOR` kontrollieren.

**Beschreibung:** Wir vergeben als `root` die Rechte auf `lf8.*` und protokollieren mit `tee` nach `/tmp/A5_3.txt`. `FLUSH PRIVILEGES` ist nach einem `GRANT` normalerweise nicht nötig.

**SQL-Statement:**

```sql
GRANT SELECT ON lf8.* TO 'lf8_lesen'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON lf8.* TO 'lf8_pflege'@'localhost';
GRANT SELECT, CREATE, ALTER, INDEX, REFERENCES ON lf8.* TO 'lf8_struktur'@'localhost';
```

**Ergebnis:**

```text
mysql> GRANT SELECT ON lf8.* TO 'lf8_lesen'@'localhost';
Query OK, 0 rows affected, 1 warning (0.03 sec)

mysql> GRANT SELECT, INSERT, UPDATE, DELETE ON lf8.* TO 'lf8_pflege'@'localhost';
Query OK, 0 rows affected, 1 warning (0.00 sec)

mysql> GRANT SELECT, CREATE, ALTER, INDEX, REFERENCES ON lf8.* TO 'lf8_struktur'@'localhost';
Query OK, 0 rows affected, 1 warning (0.01 sec)
```

Alle drei `GRANT`-Anweisungen melden `1 warning`. `SHOW WARNINGS` zeigt immer nur die Meldungen des zuletzt ausgeführten Statements, deshalb haben wir es in einer eigenen Sitzung direkt nach einem wiederholten `GRANT` für `lf8_lesen` ausgeführt (Datei `/tmp/A5_3w.txt`):

```sql
GRANT SELECT ON lf8.* TO 'lf8_lesen'@'localhost';
SHOW WARNINGS;
```

```text
mysql> GRANT SELECT ON lf8.* TO 'lf8_lesen'@'localhost';
Query OK, 0 rows affected, 1 warning (0.02 sec)

mysql> SHOW WARNINGS;
+---------+------+--------------------------------------------------------------------------------------------------------------+
| Level   | Code | Message                                                                                                      |
+---------+------+--------------------------------------------------------------------------------------------------------------+
| Warning | 1285 | MySQL is started in --skip-name-resolve mode; you must restart it without this switch for this grant to work |
+---------+------+--------------------------------------------------------------------------------------------------------------+
1 row in set (0.00 sec)
```

Die Ursache ist, dass das offizielle `mysql`-Docker-Image den Server mit `--skip-name-resolve` startet. Unsere Compose-Datei setzt die Option nicht, sie gibt dem Server nur Zeichensatz und Kollation mit. Der Server löst deshalb keine Rechnernamen auf, und Konten mit einem Rechnernamen als Host würden nicht funktionieren (die Meldung 1285 sagt das). Wir haben nur Konten mit Host `localhost`, das ist ein Sonderfall ohne Namensauflösung. Für diese Konten ist die Warnung unkritisch. Das haben auch unsere Zugriffstests mit den drei Konten gezeigt (Aufgabe A5.4 weiter unten).

**Kontrolle:**

```sql
SHOW GRANTS FOR 'lf8_lesen'@'localhost';
SHOW GRANTS FOR 'lf8_pflege'@'localhost';
SHOW GRANTS FOR 'lf8_struktur'@'localhost';
```

```text
mysql> SHOW GRANTS FOR 'lf8_lesen'@'localhost';
| GRANT USAGE ON *.* TO `lf8_lesen`@`localhost`      |
| GRANT SELECT ON `lf8`.* TO `lf8_lesen`@`localhost` |

mysql> SHOW GRANTS FOR 'lf8_pflege'@'localhost';
| GRANT USAGE ON *.* TO `lf8_pflege`@`localhost`                              |
| GRANT SELECT, INSERT, UPDATE, DELETE ON `lf8`.* TO `lf8_pflege`@`localhost` |

mysql> SHOW GRANTS FOR 'lf8_struktur'@'localhost';
| GRANT USAGE ON *.* TO `lf8_struktur`@`localhost`                                        |
| GRANT SELECT, CREATE, REFERENCES, INDEX, ALTER ON `lf8`.* TO `lf8_struktur`@`localhost` |
```

`GRANT USAGE ON *.*` heißt, dass keine globalen Rechte vergeben sind (nur "darf sich anmelden").

**Vergleich mit der Rechteübersicht aus A5.1:**

| Konto | Geplant | Angezeigt | Ergebnis |
| --- | --- | --- | --- |
| `lf8_lesen` | `SELECT` | `SELECT` auf `lf8.*` | stimmt |
| `lf8_pflege` | `SELECT`, `INSERT`, `UPDATE`, `DELETE` | genau diese vier auf `lf8.*` | stimmt |
| `lf8_struktur` | `SELECT`, `CREATE`, `ALTER`, `INDEX`, `REFERENCES` | genau diese fünf auf `lf8.*` (der Server hat nur die Reihenfolge geändert) | stimmt |

Jedes Konto hat genau die in A5.1 geplanten Rechte, nicht mehr und nicht weniger.

## A5.4 Berechtigungen praktisch testen

**Aufgabe:** Für jedes der drei Übungskonten in einer eigenen Client-Sitzung nachweisen, dass erlaubte Befehle laufen und verbotene abgewiesen werden. Pro Konto prüfen wir das tatsächlich verwendete Konto (`CURRENT_USER()`), die Rechte (`SHOW GRANTS`) und mindestens zwei erlaubte und zwei verbotene Befehle.

**Beschreibung:** Für jedes Konto haben wir eine eigene Sitzung gestartet und die vorherige beendet (`notee`, `quit`). Angemeldet haben wir uns mit `mysql -h localhost -u <konto> -p` im Container. Die Protokolle liegen unter `/tmp/A5_4_lf8_lesen.txt`, `..._pflege.txt` und `..._struktur.txt`. Als Vorbereitung hat `root` die Hilfstabelle `lf8.tmp_probe` (eine Zeile) angelegt, damit die `DROP`-Tests nicht an echten Tabellen stattfinden. Vor den Tests, die laut Plan verboten sind, haben wir mit `SHOW GRANTS` in der Sitzung geprüft, welche Rechte das Konto wirklich hat, denn bei einem Fehler in der Rechtevergabe würden sie echten Schaden anrichten. Eine erwartete Ablehnung ist hier ein erfolgreicher Nachweis der Rechtebegrenzung.

**SQL-Statement:** Pro Konto die Anweisungen, die im jeweiligen Protokoll stehen (Anmeldung außerhalb von SQL im Betriebssystem):

```text
mysql -h localhost -u lf8_lesen -p        (entsprechend lf8_pflege und lf8_struktur)
```

**Ergebnis, Konto `lf8_lesen`** (Rolle Lesen):

```text
mysql> SELECT USER(), CURRENT_USER();
| lf8_lesen@localhost | lf8_lesen@localhost |

mysql> SHOW GRANTS;
| GRANT USAGE ON *.* TO `lf8_lesen`@`localhost`      |
| GRANT SELECT ON `lf8`.* TO `lf8_lesen`@`localhost` |

mysql> SHOW DATABASES;
| information_schema | lf8 | performance_schema |

mysql> USE lf8;
Database changed
mysql> SELECT COUNT(*) AS anzahl FROM Artikel;
| 10 |
mysql> SELECT article_id, article, unit_price FROM Artikel WHERE article_id IN (103, 105) ORDER BY article_id;
| 103 | Testartikel C | 49.00 |
| 105 | Testartikel E |  5.00 |

mysql> UPDATE Artikel SET unit_price = 1.00 WHERE article_id = 103;
ERROR 1142 (42000): UPDATE command denied to user 'lf8_lesen'@'localhost' for table 'Artikel'
mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (120, 5, 'Testartikel Z', 1.00);
ERROR 1142 (42000): INSERT command denied to user 'lf8_lesen'@'localhost' for table 'Artikel'
mysql> DELETE FROM Artikel WHERE article_id = 105;
ERROR 1142 (42000): DELETE command denied to user 'lf8_lesen'@'localhost' for table 'Artikel'
mysql> CREATE TABLE tmp_lesen (id INT);
ERROR 1142 (42000): CREATE command denied to user 'lf8_lesen'@'localhost' for table 'tmp_lesen'
```

| Konto | Befehl | Erwartet | Tatsächlich |
| --- | --- | --- | --- |
| `lf8_lesen` | `SELECT COUNT(*) FROM Artikel` | erlaubt | 10, erlaubt |
| `lf8_lesen` | `SELECT ... WHERE article_id IN (103, 105)` | erlaubt | 2 Zeilen, erlaubt |
| `lf8_lesen` | `UPDATE Artikel SET unit_price = 1.00 ...` | abgewiesen | `ERROR 1142`, abgewiesen |
| `lf8_lesen` | `INSERT INTO Artikel ...` | abgewiesen | `ERROR 1142`, abgewiesen |
| `lf8_lesen` | `DELETE FROM Artikel WHERE article_id = 105` | abgewiesen | `ERROR 1142`, abgewiesen |
| `lf8_lesen` | `CREATE TABLE tmp_lesen ...` | abgewiesen | `ERROR 1142`, abgewiesen |

Eine abschließende Kontrolle in der gleichen Sitzung zeigte, dass die Preise von 103 und 105 unverändert waren (49.00 und 5.00) und Artikel 120 nicht existierte.

**Ergebnis, Konto `lf8_pflege`** (Rolle Datenpflege):

```text
mysql> SELECT USER(), CURRENT_USER();
| lf8_pflege@localhost | lf8_pflege@localhost |

mysql> SHOW GRANTS;
| GRANT USAGE ON *.* TO `lf8_pflege`@`localhost`                              |
| GRANT SELECT, INSERT, UPDATE, DELETE ON `lf8`.* TO `lf8_pflege`@`localhost` |

mysql> UPDATE Artikel SET unit_price = 52.00 WHERE article_id = 103;
Query OK, 1 row affected (0.02 sec)
Rows matched: 1  Changed: 1  Warnings: 0
mysql> SELECT article_id, article, unit_price FROM Artikel WHERE article_id = 103;
| 103 | Testartikel C | 52.00 |
mysql> UPDATE Artikel SET unit_price = 49.00 WHERE article_id = 103;
Query OK, 1 row affected (0.01 sec)

mysql> INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES (120, 5, 'Testartikel Z', 9.99);
Query OK, 1 row affected (0.01 sec)
mysql> DELETE FROM Artikel WHERE article_id = 120;
Query OK, 1 row affected (0.01 sec)
mysql> SELECT COUNT(*) AS anzahl FROM Artikel;
| 10 |

mysql> CREATE TABLE tmp_pflege (id INT);
ERROR 1142 (42000): CREATE command denied to user 'lf8_pflege'@'localhost' for table 'tmp_pflege'
mysql> ALTER TABLE Artikel ADD COLUMN bemerkung VARCHAR(20);
ERROR 1142 (42000): ALTER command denied to user 'lf8_pflege'@'localhost' for table 'Artikel'
mysql> DROP TABLE tmp_probe;
ERROR 1142 (42000): DROP command denied to user 'lf8_pflege'@'localhost' for table 'tmp_probe'
mysql> SELECT User, Host FROM mysql.user;
ERROR 1142 (42000): SELECT command denied to user 'lf8_pflege'@'localhost' for table 'user'
```

| Konto | Befehl | Erwartet | Tatsächlich |
| --- | --- | --- | --- |
| `lf8_pflege` | `SELECT ... WHERE article_id = 103` | erlaubt | erlaubt |
| `lf8_pflege` | `UPDATE` Preis von 103 auf 52.00 (danach zurück auf 49.00) | erlaubt | `Rows matched: 1  Changed: 1` |
| `lf8_pflege` | `INSERT` Testartikel 120, danach `DELETE` | erlaubt | beide `Query OK, 1 row affected` |
| `lf8_pflege` | `CREATE TABLE tmp_pflege ...` | abgewiesen | `ERROR 1142` |
| `lf8_pflege` | `ALTER TABLE Artikel ADD COLUMN ...` | abgewiesen | `ERROR 1142` |
| `lf8_pflege` | `DROP TABLE tmp_probe` | abgewiesen | `ERROR 1142` |
| `lf8_pflege` | `SELECT ... FROM mysql.user` | abgewiesen | `ERROR 1142` (kein Zugriff auf das Systemschema) |

Der Preis von Artikel 103 steht nach dem Test wieder auf 49.00, die Testzeile 120 ist gelöscht, es sind 10 Artikel.

**Ergebnis, Konto `lf8_struktur`** (Rolle Schemaentwicklung):

```text
mysql> SELECT USER(), CURRENT_USER();
| lf8_struktur@localhost | lf8_struktur@localhost |

mysql> SHOW GRANTS;
| GRANT USAGE ON *.* TO `lf8_struktur`@`localhost`                                        |
| GRANT SELECT, CREATE, REFERENCES, INDEX, ALTER ON `lf8`.* TO `lf8_struktur`@`localhost` |

mysql> CREATE TABLE tmp_struktur (id INT PRIMARY KEY, bem VARCHAR(20)) ENGINE=InnoDB;
Query OK, 0 rows affected (0.06 sec)
mysql> ALTER TABLE tmp_struktur ADD COLUMN notiz VARCHAR(40);
Query OK, 0 rows affected (0.10 sec)
mysql> CREATE INDEX idx_tmp_bem ON tmp_struktur (bem);
Query OK, 0 rows affected (0.03 sec)
mysql> SHOW CREATE TABLE tmp_struktur\G
Create Table: CREATE TABLE `tmp_struktur` (
  `id` int NOT NULL,
  `bem` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notiz` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tmp_bem` (`bem`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci

mysql> INSERT INTO tmp_struktur (id, bem) VALUES (1, 'x');
ERROR 1142 (42000): INSERT command denied to user 'lf8_struktur'@'localhost' for table 'tmp_struktur'
mysql> DELETE FROM Artikel WHERE article_id = 105;
ERROR 1142 (42000): DELETE command denied to user 'lf8_struktur'@'localhost' for table 'Artikel'
mysql> DROP TABLE tmp_probe;
ERROR 1142 (42000): DROP command denied to user 'lf8_struktur'@'localhost' for table 'tmp_probe'
mysql> CREATE USER 'lf8_fremd'@'localhost' IDENTIFIED BY 'LF8_Beispiel_Fremd_2026!';
ERROR 1227 (42000): Access denied; you need (at least one of) the CREATE USER privilege(s) for this operation
```

| Konto | Befehl | Erwartet | Tatsächlich |
| --- | --- | --- | --- |
| `lf8_struktur` | `SELECT COUNT(*) FROM Artikel` | erlaubt | 10, erlaubt |
| `lf8_struktur` | `CREATE TABLE tmp_struktur ...` | erlaubt | `Query OK` |
| `lf8_struktur` | `ALTER TABLE tmp_struktur ADD COLUMN ...` | erlaubt | `Query OK` |
| `lf8_struktur` | `CREATE INDEX idx_tmp_bem ...` | erlaubt | `Query OK` |
| `lf8_struktur` | `INSERT INTO tmp_struktur ...` | abgewiesen | `ERROR 1142` |
| `lf8_struktur` | `DELETE FROM Artikel WHERE article_id = 105` | abgewiesen | `ERROR 1142` |
| `lf8_struktur` | `DROP TABLE tmp_probe` | abgewiesen | `ERROR 1142` |
| `lf8_struktur` | `CREATE USER 'lf8_fremd'@'localhost' ...` | abgewiesen | `ERROR 1227` (anderes Recht: globales `CREATE USER`) |

Artikel 105 war danach noch vorhanden. Die von `lf8_struktur` angelegte Tabelle `tmp_struktur` konnte das Konto nicht selbst entfernen (kein `DROP`), das hat am Ende `root` erledigt (siehe A5.6). Die Ausgaben sind in den Protokollen etwas ausführlicher (zum Beispiel stehen bei den `ALTER`-Anweisungen noch die `Records`-Zeilen), hier stehen die Anweisungen und die Kernaussage. Zur Kontrolle haben wir alle drei Sitzungen in einem frischen Wegwerf-Container (MySQL 8.4.11, gleiche Konten und Rechte) wiederholt. Alle Meldungen und Fehlercodes waren dieselben.

**Wichtig bei den Ergebnissen:**

- In jeder Sitzung zeigte `SELECT USER(), CURRENT_USER()` dasselbe Konto, mit dem wir uns angemeldet haben. Es wirkte also keine unerwartete Konto-Zuordnung.
- Die Fehlermeldung nennt Befehl, Konto und Tabelle. Das hilft bei der Fehlersuche. `ERROR 1142` ist ein fehlendes Tabellenrecht, `ERROR 1227` ein fehlendes globales Recht.
- Die tatsächlich erlaubten und abgewiesenen Zugriffe entsprechen der Rechteübersicht aus A5.1.

## A5.5 Speicherorte der Rechte untersuchen

**Aufgabe:** Als `root` die Anzeige der Rechte (`SHOW GRANTS FOR`, `SHOW CREATE USER`) mit der internen Speicherung in den Systemtabellen (`mysql.user`, `mysql.db`, bei MariaDB ab 10.4 `mysql.global_priv`) vergleichen und erklären, warum direkte Änderungen daran ungeeignet sind.

**Beschreibung:** Produkt und Version: MySQL Community Server 8.4.11 (`@@version_comment` ist `MySQL Community Server - GPL`). Der Teil zu MariaDB ab 10.4 ist für uns nur eine Gegenprobe: `mysql.global_priv` gibt es hier nicht. Die Systemtabellen lesen wir nur, geändert wird nichts. `SHOW GRANTS FOR` kam schon in A5.3, hier ergänzen wir `SHOW CREATE USER`. Protokoll: `/tmp/A5_5.txt`.

**SQL-Statement:**

```sql
SHOW CREATE USER 'lf8_lesen'@'localhost'\G
SELECT Host, User, plugin, Select_priv, Insert_priv, Update_priv, Delete_priv, Create_priv, Drop_priv, Alter_priv, Grant_priv, Shutdown_priv FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User;
SELECT * FROM mysql.global_priv;
SELECT Host, Db, User, Select_priv, Insert_priv, Update_priv, Delete_priv, Create_priv, Drop_priv, Alter_priv, Index_priv, References_priv, Grant_priv FROM mysql.db WHERE Db = 'lf8' AND User LIKE 'lf8\_%' ORDER BY User, Host;
SELECT Host, Db, User, Table_name, Table_priv FROM mysql.tables_priv WHERE User LIKE 'lf8\_%';
```

**Ergebnis:**

```text
mysql> SHOW CREATE USER 'lf8_lesen'@'localhost'\G
CREATE USER for lf8_lesen@localhost: CREATE USER `lf8_lesen`@`localhost` IDENTIFIED WITH 'caching_sha2_password' AS '<Hash gekürzt>' REQUIRE NONE PASSWORD EXPIRE DEFAULT ACCOUNT UNLOCK PASSWORD HISTORY DEFAULT PASSWORD REUSE INTERVAL DEFAULT PASSWORD REQUIRE CURRENT DEFAULT

mysql> SELECT Host, User, plugin, Select_priv, Insert_priv, Update_priv, Delete_priv, Create_priv, Drop_priv, Alter_priv, Grant_priv, Shutdown_priv FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User;
+-----------+--------------+-----------------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+---------------+
| Host      | User         | plugin                | Select_priv | Insert_priv | Update_priv | Delete_priv | Create_priv | Drop_priv | Alter_priv | Grant_priv | Shutdown_priv |
+-----------+--------------+-----------------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+---------------+
| localhost | lf8_lesen    | caching_sha2_password | N           | N           | N           | N           | N           | N         | N          | N          | N             |
| localhost | lf8_pflege   | caching_sha2_password | N           | N           | N           | N           | N           | N         | N          | N          | N             |
| localhost | lf8_struktur | caching_sha2_password | N           | N           | N           | N           | N           | N         | N          | N          | N             |
+-----------+--------------+-----------------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+---------------+

mysql> SELECT * FROM mysql.global_priv;
ERROR 1146 (42S02): Table 'mysql.global_priv' doesn't exist

mysql> SELECT Host, Db, User, Select_priv, Insert_priv, Update_priv, Delete_priv, Create_priv, Drop_priv, Alter_priv, Index_priv, References_priv, Grant_priv FROM mysql.db WHERE Db = 'lf8' AND User LIKE 'lf8\_%' ORDER BY User, Host;
+-----------+-----+--------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+-----------------+------------+
| Host      | Db  | User         | Select_priv | Insert_priv | Update_priv | Delete_priv | Create_priv | Drop_priv | Alter_priv | Index_priv | References_priv | Grant_priv |
+-----------+-----+--------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+-----------------+------------+
| localhost | lf8 | lf8_lesen    | Y           | N           | N           | N           | N           | N         | N          | N          | N               | N          |
| localhost | lf8 | lf8_pflege   | Y           | Y           | Y           | Y           | N           | N         | N          | N          | N               | N          |
| localhost | lf8 | lf8_struktur | Y           | N           | N           | N           | Y           | N         | Y          | Y          | Y               | N          |
+-----------+-----+--------------+-------------+-------------+-------------+-------------+-------------+-----------+------------+------------+-----------------+------------+

mysql> SELECT Host, Db, User, Table_name, Table_priv FROM mysql.tables_priv WHERE User LIKE 'lf8\_%';
Empty set (0.00 sec)
```

`SHOW CREATE USER` zeigt die **Kontodefinition**: Plugin `caching_sha2_password`, den Passwort-Hash (hier von uns gekürzt, im Klartext steht kein Passwort) und die Kontooptionen wie `ACCOUNT UNLOCK` oder Passwortablauf. Die **Rechte** zeigt es nicht, das macht `SHOW GRANTS`. Zur Kontrolle haben wir die Abfragen in einem frischen Wegwerf-Container wiederholt, Ergebnis und Fehlermeldung waren dieselben (nur der Hash ist dort naturgemäß ein anderer).

**Vergleichstabelle zu Anzeige und Speicherung:**

| Aspekt | Anzeige (Kontrollbefehl) | Speicherort (Systemobjekt) | Ergebnis bei unseren Konten |
| --- | --- | --- | --- |
| Kontodefinition (Name, Host, Plugin, Hash, Optionen) | `SHOW CREATE USER` | `mysql.user` (bei MariaDB ab 10.4: `mysql.global_priv`, `mysql.user` ist dort nur eine Ansicht) | Plugin `caching_sha2_password`, Host `localhost`, Passwort nur als Hash |
| Globale Rechte (`*.*`) | `SHOW GRANTS` zeigt `GRANT USAGE ON *.*` | `mysql.user`, Spalten `*_priv` | alle `N`, also keine globalen Rechte, passend zu `USAGE` |
| Datenbankrechte (`lf8.*`) | `SHOW GRANTS` zeigt `GRANT ... ON lf8.*` | `mysql.db` | `lf8_lesen`: nur Select `Y`. `lf8_pflege`: Select, Insert, Update, Delete `Y`. `lf8_struktur`: Select, Create, Alter, Index, References `Y` |
| Tabellenrechte | `SHOW GRANTS` (`ON lf8.Artikel`) | `mysql.tables_priv` | leer, weil wir keine Tabellenrechte vergeben haben |
| Spaltenrechte | `SHOW GRANTS` | `mysql.columns_priv` | nicht abgefragt, keine vergeben |

Die Einträge in `mysql.db` entsprechen genau den Rechten aus `SHOW GRANTS FOR` (A5.3) und der Rechteübersicht (A5.1): `Y` heißt vergeben, `N` heißt nicht auf dieser Ebene vergeben. Ein `N` allein beweist keinen Entzug (Rechte könnten auch auf anderen Ebenen oder über Rollen kommen), deshalb gilt zusammen: `SHOW GRANTS` und der praktische Test aus A5.4 bestätigen, was in `mysql.db` steht. Produktunterschied: Bei diesem MySQL gibt es `mysql.global_priv` gar nicht (`ERROR 1146`), die globalen Daten liegen in `mysql.user`. Bei MariaDB ab 10.4 wäre es umgekehrt.

**Warum direkte Änderungen an diesen Systemobjekten ungeeignet sind:**

- Die Tabellen sind ein interner Speicher, den der Server beim Start in den Arbeitsspeicher liest. Ein direktes `UPDATE` wirkt erst nach `FLUSH PRIVILEGES`, und bis dahin weichen Anzeige und echtes Verhalten voneinander ab.
- `CREATE USER`, `GRANT` und `REVOKE` prüfen die Eingabe, erzeugen den Passwort-Hash, halten den Rechte-Zwischenspeicher aktuell und passen alle zusammengehörigen Tabellen gemeinsam an. Bei einer Handänderung kann ein Teil fehlen. Dann entsteht ein Konto, das nicht funktioniert, oder schlimmer, eines mit zu vielen Rechten.
- Die Struktur hängt von Produkt und Version ab (MySQL: `mysql.user`, MariaDB: `mysql.global_priv`). Ein Skript mit direkten Änderungen wäre nicht übertragbar.
- Ein Konto mit Schreibrecht auf `mysql.*` hätte praktisch Administratorrechte, weil es sich selbst alles geben könnte.

Darum haben wir die Systemobjekte nur gelesen (als `root`) und nichts daran geändert.

## A5.6 Rechte entziehen und Umgebung aufräumen

**Aufgabe:** Einem Übungskonto ein Recht mit `REVOKE` entziehen, die Änderung mit `SHOW GRANTS FOR` und einem praktischen Test in einer neuen Sitzung nachweisen, danach die drei Übungskonten mit `DROP USER` entfernen und die Kontenliste prüfen. Projektdatenbank und Administrationskonto bleiben erhalten.

**Beschreibung:** Teil 1 läuft als `root` (`/tmp/A5_6a.txt`): Wir entziehen `lf8_lesen` das einzige Recht, `SELECT`. Teil 2 ist der Praxistest in einer neuen Sitzung als `lf8_lesen` (`/tmp/A5_6b.txt`). Teil 3 räumt als `root` auf (`/tmp/A5_6c.txt`, die Testsitzungen sind beendet). Vor `DROP USER` prüfen wir den genauen Hostteil (`localhost`) und löschen nur die drei in A5.2 angelegten Konten.

**SQL-Statement:**

```sql
-- Teil 1 (root)
SHOW GRANTS FOR 'lf8_lesen'@'localhost';
REVOKE SELECT ON lf8.* FROM 'lf8_lesen'@'localhost';
SHOW GRANTS FOR 'lf8_lesen'@'localhost';

-- Teil 2 (neue Sitzung als lf8_lesen)
SELECT USER(), CURRENT_USER();
SHOW GRANTS;
SELECT * FROM lf8.Artikel;
USE lf8;
SELECT COUNT(*) FROM lf8.Verkauf;

-- Teil 3 (root)
SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
DROP USER 'lf8_lesen'@'localhost';
DROP USER 'lf8_pflege'@'localhost';
DROP USER 'lf8_struktur'@'localhost';
SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
SELECT User, Host FROM mysql.user ORDER BY User, Host;
SELECT Host, Db, User FROM mysql.db WHERE User LIKE 'lf8\_%';
DROP TABLE tmp_probe;
DROP TABLE tmp_struktur;
SHOW TABLES;
```

**Ergebnis, Teil 1: REVOKE als root**

```text
mysql> SHOW GRANTS FOR 'lf8_lesen'@'localhost';
| GRANT USAGE ON *.* TO `lf8_lesen`@`localhost`      |
| GRANT SELECT ON `lf8`.* TO `lf8_lesen`@`localhost` |

mysql> REVOKE SELECT ON lf8.* FROM 'lf8_lesen'@'localhost';
Query OK, 0 rows affected, 1 warning (0.02 sec)

mysql> SHOW GRANTS FOR 'lf8_lesen'@'localhost';
| GRANT USAGE ON *.* TO `lf8_lesen`@`localhost` |
1 row in set (0.00 sec)
```

Die `SELECT`-Zeile ist weg, das Konto existiert weiter (`USAGE`). Die eine Warnung haben wir im Protokoll nicht einzeln abgefragt. Beim Nachstellen in einem frischen Wegwerf-Container zeigte `SHOW WARNINGS` direkt nach dem `REVOKE` wieder Code 1285 (`--skip-name-resolve`, siehe A5.3), also dieselbe unkritische Meldung wie bei den `GRANT`-Anweisungen.

**Ergebnis, Teil 2: Praxistest als `lf8_lesen`**

```text
mysql> SELECT USER(), CURRENT_USER();
| lf8_lesen@localhost | lf8_lesen@localhost |

mysql> SHOW GRANTS;
| GRANT USAGE ON *.* TO `lf8_lesen`@`localhost` |

mysql> SELECT * FROM lf8.Artikel;
ERROR 1142 (42000): SELECT command denied to user 'lf8_lesen'@'localhost' for table 'Artikel'
mysql> USE lf8;
ERROR 1044 (42000): Access denied for user 'lf8_lesen'@'localhost' to database 'lf8'
mysql> SELECT COUNT(*) FROM lf8.Verkauf;
ERROR 1142 (42000): SELECT command denied to user 'lf8_lesen'@'localhost' for table 'Verkauf'
```

Der Test, der vorher in A5.4 lief (`SELECT COUNT(*) FROM Artikel` ergab 10), scheitert jetzt. Das Recht ist praktisch nicht mehr nutzbar. Auffällig: Ohne jedes Recht auf `lf8` ist schon `USE lf8` abgewiesen (`ERROR 1044`), vorher ging das.

**Ergebnis, Teil 3: Aufräumen als root**

```text
mysql> SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
| lf8_lesen    | localhost |
| lf8_pflege   | localhost |
| lf8_struktur | localhost |

mysql> DROP USER 'lf8_lesen'@'localhost';
Query OK, 0 rows affected (0.01 sec)
mysql> DROP USER 'lf8_pflege'@'localhost';
Query OK, 0 rows affected (0.01 sec)
mysql> DROP USER 'lf8_struktur'@'localhost';
Query OK, 0 rows affected (0.01 sec)

mysql> SELECT User, Host FROM mysql.user WHERE User LIKE 'lf8\_%' ORDER BY User, Host;
Empty set (0.00 sec)

mysql> SELECT User, Host FROM mysql.user ORDER BY User, Host;
+------------------+-----------+
| User             | Host      |
+------------------+-----------+
| mysql.infoschema | localhost |
| mysql.session    | localhost |
| mysql.sys        | localhost |
| root             | %         |
| root             | localhost |
| user             | %         |
+------------------+-----------+
6 rows in set (0.00 sec)

mysql> SELECT Host, Db, User FROM mysql.db WHERE User LIKE 'lf8\_%';
Empty set (0.00 sec)

mysql> DROP TABLE tmp_probe;
Query OK, 0 rows affected (0.04 sec)
mysql> DROP TABLE tmp_struktur;
Query OK, 0 rows affected (0.04 sec)
mysql> SHOW TABLES;
| Artikel | Hersteller | Kunde | Position | Verkaeufer | Verkauf |
```

`root` (beide Hosts) und `user` blieben unangetastet, das Administrationskonto und die Projektdatenbank sind erhalten. `mysql.db` enthält keine Einträge der Übungskonten mehr, `DROP USER` hat auch deren Rechte entfernt. Als Gegenkontrolle haben wir die `SHOW GRANTS` von `root@localhost`, `root@%` und `user@%` vor dem ganzen Paket und danach als Prüfsumme verglichen: identisch (laut unserem tee-Protokoll). Den Nachher-Stand haben wir am 03.12.2026 auf demselben Container (8.4.11) noch einmal nur lesend abgefragt (`SELECT user, host FROM mysql.user`, `SHOW GRANTS FOR ...`, `SELECT COUNT(*) FROM mysql.db WHERE user LIKE 'lf8\_%'`). Ergebnis: genau die sechs Konten `mysql.infoschema`, `mysql.session`, `mysql.sys` (alle `localhost`), `root@%`, `root@localhost` und `user@%`. `user@%` hat weiterhin nur `GRANT USAGE ON *.*` und `GRANT ALL PRIVILEGES ON lf8.*`, beide `root`-Konten haben die vollen Standardrechte `WITH GRANT OPTION`, und `mysql.db` enthält 0 Einträge der Übungskonten. Die beiden Hilfstabellen `tmp_probe` (unsere Vorbereitung) und `tmp_struktur` (von `lf8_struktur` angelegt) hat `root` ebenfalls entfernt. Die Daten blieben bis auf die Änderungen aus [Kapitel 8](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md) unverändert: `Kunde` 9, `Verkaeufer` 7, `Hersteller` 5, `Artikel` 10, `Verkauf` 9, `Position` 11 Zeilen, Artikel 103 wieder bei 49.00.

**Selbstkontrolle:** Das entzogene Recht ist praktisch nicht mehr nutzbar (`ERROR 1142` und `ERROR 1044`), und alle drei Übungskonten sind entfernt. Der Server hat danach genau die sechs Konten wie am Anfang.
