[← Inhaltsverzeichnis](README.md)

# 2 Datenbank erstellen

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
- `utf8mb4` ist nötig für Umlaute und Sonderzeichen. Die Kollation `utf8mb4_unicode_ci` nennen wir ausdrücklich, sonst gäbe es die Standard-Kollation `utf8mb4_0900_ai_ci` (siehe `db_probe` in [Kapitel 1](01%20Server%20aufsetzen.md)). Das vollständige Skript mit Kommentaren steht in [sql/01_struktur.sql](sql/01_struktur.sql).
- `USE lf8;` wählt die Datenbank für alle folgenden Befehle aus.

**Ergebnis:** Der Datenbankteil von `01_struktur.sql` steht. Ausgeführt und geprüft wird er im nächsten Abschnitt A4.1.3.

## A4.1.3 Datenbank anlegen und prüfen

**Aufgabe:** Prüfen, ob die Datenbank schon existiert, damit nichts überschrieben wird, und sie anschließend mit dem Skript anlegen.

**Beschreibung:** `lf8` existiert schon, ist aber leer (`SHOW TABLES` liefert `Empty set`). Das Skript quittiert `IF NOT EXISTS` mit einer harmlosen Note, die `SHOW WARNINGS` anzeigt. Den Client starten wir mit `--default-character-set=utf8mb4`, weil er im Container sonst mit `latin1` läuft und Umlaute falsch speichern würde. Dass das nötig ist, zeigt das tee-Protokoll aus [Kapitel 3](03%20Tabellen%20erstellen.md): Beim ersten Versuch lief der Client noch mit `latin1` für Client und Verbindung, beim zweiten (mit der Option) mit `utf8mb4`.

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
