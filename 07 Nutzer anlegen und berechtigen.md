[← Inhaltsverzeichnis](README.md)

# 7 Nutzer anlegen und berechtigen

Ein Konto besteht in MySQL aus Benutzername und Host (`'name'@'host'`). `CREATE USER` legt es an, `GRANT` vergibt Rechte (getrennte Schritte). Ein Schema ist in MySQL dasselbe wie eine Datenbank, die Rechte gelten deshalb auf `lf8.*`. Alle Ausgaben dieses Kapitels stammen vom ersten Aufbau (MySQL 8.4.11, siehe die Versionsabfrage in A5.2). Beim Neuaufbau am 02.12.2026 (8.4.13) wurden die Übungskonten nicht neu angelegt.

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

**Beschreibung:** Wir melden uns als `root` an (`docker exec -it -e MYSQL_PWD=root lf8-mysql mysql -h localhost -uroot`) und protokolliere mit `tee` nach `/tmp/A5_2.txt`. Alle Konten bekommen den Host `localhost`. Die Passwörter sind reine Übungspasswörter:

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

Die Ursache ist, dass das offizielle `mysql`-Docker-Image den Server mit `--skip-name-resolve` startet. Unsere Compose-Datei setzt die Option nicht, sie gibt dem Server nur Zeichensatz und Kollation mit. Der Server löst deshalb keine Rechnernamen auf, und Konten mit einem Rechnernamen als Host würden nicht funktionieren (die Meldung 1285 sagt das). Wir haben nur Konten mit Host `localhost`, das ist ein Sonderfall ohne Namensauflösung. Für diese Konten ist die Warnung unkritisch. Das haben auch unsere Zugriffstests mit den drei Konten gezeigt (Aufgabe A5.4, nicht Teil dieser Abgabe).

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

`GRANT USAGE ON *.*` heißt, dass keine globalen Rechte vergeben sind (nur "darf sich anmelden"). Jedes Konto hat genau die in A5.1 geplanten Rechte, nicht mehr und nicht weniger (beim Strukturkonto hat der Server nur die Reihenfolge geändert).
