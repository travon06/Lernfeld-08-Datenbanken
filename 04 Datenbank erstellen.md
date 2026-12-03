[← Inhaltsverzeichnis](README.md)

# 4 Datenbank erstellen

## A4.1.1 Befehlsgruppen und Anweisungsaufbau

**Aufgabe:** In eigenen Worten den Unterschied zwischen Datenbankstruktur, gespeicherten Datensätzen und Zugriffsrechten erklären, die Befehle `CREATE`, `ALTER`, `DROP`, `INSERT`, `UPDATE`, `DELETE`, `SELECT`, `GRANT`, `REVOKE`, `COMMIT` und `ROLLBACK` den Befehlsgruppen DDL, DML, DQL, DCL und TCL zuordnen und ein `CREATE`-Beispiel nach seinem Aufbau kommentieren. Das Beispiel wird noch nicht ausgeführt.

**SQL-Statement** (Beispiel aus der Aufgabe, nicht ausgeführt):

```sql
CREATE TABLE beispiel (
    id INT PRIMARY KEY,
    bezeichnung VARCHAR(80) NOT NULL

);
```

**Beschreibung:**

- Die **Datenbankstruktur** ist der Bauplan: welche Tabellen es gibt, welche Spalten mit welchen Datentypen und welche Schlüssel. Beispiel: Die Tabelle `Verkauf` hat die Spalten `sale_id`, `customer_id`, `salesperson_id` und `total_price`.
- Die **gespeicherten Datensätze** sind der Inhalt, der in diese Form passt. Beispiel: die Zeile `(6, 6, 4, 820.00)` in `Verkauf`.
- **Zugriffsrechte** regeln, wer mit Struktur und Datensätzen was tun darf. Beispiel: ein Konto, das `Verkauf` lesen, aber nichts ändern darf.
- Ein Befehl wirkt also immer auf genau eine dieser drei Ebenen: entweder am Bauplan, am Inhalt oder an der Erlaubnis.

| Gruppe | Zweck | Befehle aus der Aufgabe | Eigenes Anwendungsbeispiel |
| --- | --- | --- | --- |
| DDL | Strukturen anlegen, ändern, entfernen | `CREATE`, `ALTER`, `DROP` | `CREATE TABLE Hersteller (...)` legt die Herstellertabelle an. `ALTER TABLE Artikel ADD CONSTRAINT fk_artikel_hersteller ...` ergänzt später den Fremdschlüssel |
| DML | Datensätze verändern | `INSERT`, `UPDATE`, `DELETE` | `UPDATE Artikel SET unit_price = 21.50 WHERE article_id = 101;` ändert einen Preis |
| DQL | Datensätze auswählen | `SELECT` | `SELECT article, unit_price FROM Artikel WHERE unit_price >= 100.00;` listet die teuren Artikel |
| DCL | Zugriffsrechte steuern | `GRANT`, `REVOKE` | `GRANT SELECT ON lf8.* TO 'lf8_lesen'@'localhost';` erlaubt einem Konto das Lesen (praktisch in [Kapitel 10](10%20Nutzer%20anlegen%20und%20berechtigen.md)) |
| TCL | Transaktionen steuern | `COMMIT`, `ROLLBACK` (Beginn mit `START TRANSACTION`) | Ein Verkauf mit mehreren Positionen wird in einer Transaktion eingefügt und mit `COMMIT` bestätigt, bei einem Fehler mit `ROLLBACK` verworfen |

`SELECT` zählt in diesem Unterricht als DQL, in anderen Quellen als DML, das verwechselt man leicht. Unsere Merkhilfe: **D**efinieren (DDL) ist der Bauplan, **M**anipulieren (DML) ändert den Inhalt, **Q**uery (DQL) liest den Inhalt, **C**ontrol (DCL) regelt Rechte, **T**ransaction (TCL) bestätigt oder nimmt Änderungen zurück.

**Ergebnis:** Alle elf Befehle sind einer Gruppe zugeordnet. `CREATE TABLE` betrifft eine Struktur, `INSERT` einen Datensatz, `GRANT` eine Berechtigung. Das Syntaxbeispiel gliedert sich so:

| Teil | Was es ist |
| --- | --- |
| `CREATE TABLE` | Schlüsselwörter, sie sagen "lege eine Tabelle an" (DDL) |
| `beispiel` | Objektname, der Name der neuen Tabelle |
| `( ... )` | Definition in Klammern, hier die Spaltenliste, getrennt durch Kommas |
| `id`, `bezeichnung` | Objektnamen der Spalten |
| `INT`, `VARCHAR(80)` | Datentypen (Schlüsselwörter), die Zahl in Klammern ist die maximale Länge |
| `PRIMARY KEY`, `NOT NULL` | Schlüsselwörter für Regeln: eindeutiger Schlüssel, Wert darf nicht fehlen |
| leere Zeile vor `)` | ändert nichts, weil Leerzeilen und Einrückung ignoriert werden |
| `;` | Anweisungsende, in der Konsole schickt es den Befehl ab. Nach der letzten Spalte steht kein Komma |

Zeilenumbrüche und Einrückungen ändern nichts an der Wirkung, aber wir sehen auf einen Blick, dass jede Spalte eine eigene Zeile hat, und ein fehlendes Komma oder eine fehlende Klammer fällt sofort auf. Das hilft bei langen Anweisungen wie unserem `CREATE TABLE Kunde` mit acht Spalten.

## A4.1.2 Datenbank im SQL-Skript definieren

**Aufgabe:** Ein SQL-Skript `01_struktur.sql` erstellen, das die Datenbank und ihre Tabellen anlegt. Dieser Abschnitt behandelt den Teil für die Datenbank.

**SQL-Statement** (Anfang von `01_struktur.sql`):

```sql
CREATE DATABASE IF NOT EXISTS lf8
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE lf8;
```

**Beschreibung:**

- `IF NOT EXISTS` verhindert einen Fehler, wenn `lf8` schon da ist (der Container legt sie über `MYSQL_DATABASE` selbst an), das Skript läuft aber auch auf einem leeren Server.
- `utf8mb4` ist nötig für Umlaute und Sonderzeichen. Die Kollation `utf8mb4_unicode_ci` nennen wir ausdrücklich, sonst gäbe es die Standard-Kollation `utf8mb4_0900_ai_ci` (siehe `db_probe` in [Kapitel 3](03%20Server%20aufsetzen.md)). Das vollständige Skript mit Kommentaren steht in [sql/01_struktur.sql](sql/01_struktur.sql).
- `USE lf8;` wählt die Datenbank für alle folgenden Befehle aus.

**Ergebnis:** Der Datenbankteil von `01_struktur.sql` steht. Ausgeführt und geprüft wird er im nächsten Abschnitt A4.1.3.

## A4.1.3 Datenbank anlegen und prüfen

**Aufgabe:** Prüfen, ob die Datenbank schon existiert, damit nichts überschrieben wird, und sie anschließend mit dem Skript anlegen.

**Beschreibung:** Die Aufgabe nennt den Namen `dbverkauf`, wir haben stattdessen `lf8` genommen, weil der Container diese Datenbank über `MYSQL_DATABASE` ohnehin anlegt und wir damit keine vorhandenen Arbeitsergebnisse überschreiben (der Name steht konsequent in allen Skripten). `lf8` existiert schon, ist aber leer (`SHOW TABLES` liefert `Empty set`). Das Skript quittiert `IF NOT EXISTS` mit einer harmlosen Note, die `SHOW WARNINGS` anzeigt. Den Client starten wir mit `--default-character-set=utf8mb4`, weil er im Container sonst mit `latin1` läuft und Umlaute falsch speichern würde. Dass das nötig ist, zeigt das tee-Protokoll aus [Kapitel 5](05%20Tabellen%20erstellen.md): Beim ersten Versuch lief der Client noch mit `latin1` für Client und Verbindung, beim zweiten (mit der Option) mit `utf8mb4`.

**SQL-Statement:**

```sql
CREATE DATABASE IF NOT EXISTS lf8 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
SHOW WARNINGS;
SELECT VERSION(), @@character_set_client, @@character_set_connection, @@character_set_server, @@collation_server;
```

**Ergebnis:**

```text
mysql> CREATE DATABASE IF NOT EXISTS lf8 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
Query OK, 1 row affected, 1 warning (0.02 sec)

mysql> SHOW WARNINGS;
+-------+------+----------------------------------------------+
| Level | Code | Message                                      |
+-------+------+----------------------------------------------+
| Note  | 1007 | Can't create database 'lf8'; database exists |
+-------+------+----------------------------------------------+

mysql> SELECT VERSION(), @@character_set_client, @@character_set_connection, @@character_set_server, @@collation_server;
| 8.4.11 | utf8mb4 | utf8mb4 | utf8mb4 | utf8mb4_unicode_ci |
```

Die Note bestätigt, dass die Datenbank nicht neu angelegt oder überschrieben wurde. Client, Verbindung und Server nutzen denselben Zeichensatz.
