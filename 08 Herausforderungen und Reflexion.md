[← Inhaltsverzeichnis](README.md)

# 8 Herausforderungen und Reflexion

Dieses Kapitel fasst zusammen, was bei der Arbeit nicht auf Anhieb geklappt hat, woran es lag und was wir daraus mitnehmen. Alle Punkte sind in den Kapiteln 1 bis 7 mit Ausgaben oder Befehlen belegt, die Verweise stehen jeweils dabei.

## Herausforderungen und Lösungen

### 1 Falscher Dateipfad bei `source`

- **Problem:** Der erste `source /tmp/lf8/01_struktur.sql` endete mit `Failed to open file '/tmp/lf8/01_struktur.sql', error: 2`, es wurden keine Tabellen angelegt.
- **Ursache:** Wir hatten die Skripte mit falschem Pfad in den Container kopiert. Der Fehler kam vom Client, der die Datei nicht finden konnte, nicht vom Server.
- **Lösung:** Dateien neu in den Container kopieren und `source` wiederholen. Vorher haben `SHOW WARNINGS` und `SHOW TABLES` (beide `Empty set`) gezeigt, dass nichts halb ausgeführt war.
- **Mitnehmen:** Bei `source` zuerst prüfen, ob die Datei im Container am erwarteten Ort liegt, und danach mit `SHOW TABLES` kontrollieren, was wirklich angekommen ist. Beleg: [Kapitel 3](03%20Tabellen%20erstellen.md).

### 2 Der Client lief mit `latin1`

- **Problem:** Die Abfrage der Zeichensatzvariablen zeigte im ersten Lauf `latin1` für `@@character_set_client` und `@@character_set_connection`, der Server selbst nutzt `utf8mb4`.
- **Ursache:** Der Konsolenclient im Container startet ohne weitere Angabe mit `latin1`. Umlaute wie in `Hämäläinen` oder `Österreich` würden damit falsch gespeichert.
- **Lösung:** Den Client mit `--default-character-set=utf8mb4` starten. Im zweiten Lauf zeigten alle vier Zeichensatzwerte `utf8mb4`, und die Umlaut-Kontrolle in Kapitel 5 lieferte korrekte Werte.
- **Mitnehmen:** Zeichensatz gilt getrennt für Server, Verbindung und Client. Alle drei gehören in die Kontrolle, nicht nur die Servervorgabe. Beleg: [Kapitel 2](02%20Datenbank%20erstellen.md), [Kapitel 3](03%20Tabellen%20erstellen.md) und [Kapitel 5](05%20Tabellen%20mit%20Daten%20füllen.md).

### 3 Kollation `utf8mb4_0900_ai_ci` statt `utf8mb4_unicode_ci`

- **Problem:** Die Testdatenbank `db_probe` hatte die Kollation `utf8mb4_0900_ai_ci`, obwohl der Server `utf8mb4_unicode_ci` als Vorgabe hat.
- **Ursache:** Wer bei `CREATE DATABASE` nur den Zeichensatz nennt, bekommt die Standard-Kollation dieses Zeichensatzes und nicht die Servervorgabe.
- **Lösung:** Bei `lf8` die Kollation ausdrücklich angeben (`CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`) und per `information_schema.tables` kontrollieren, dass alle sechs Tabellen `utf8mb4_unicode_ci` haben.
- **Mitnehmen:** Servervorgaben gelten nicht automatisch für jede neue Datenbank. Was wichtig ist, schreiben wir ins Skript. Beleg: [Kapitel 1](01%20Server%20aufsetzen.md) (A3.3), [Kapitel 2](02%20Datenbank%20erstellen.md) und [Kapitel 3](03%20Tabellen%20erstellen.md).

### 4 `SHUTDOWN;` startet den Container neu

- **Problem:** Nach `SHUTDOWN;` war der Server nach wenigen Sekunden wieder da, "keine Verbindung mehr möglich" ließ sich damit nicht prüfen.
- **Ursache:** `mysqld` ist der Hauptprozess des Containers. Endet er, startet Docker den Container wegen der Restart-Policy `unless-stopped` selbst neu (laut Log von 06:44:12 bis 06:44:17 UTC).
- **Lösung:** Für den bewussten Stopp `docker stop lf8-mysql` nutzen, dabei greift die Restart-Policy nicht (`Exited (0)`, `TcpTestSucceeded : False`), und mit `docker start lf8-mysql` wieder starten.
- **Mitnehmen:** In Containern hängt das Stopp-Verhalten an der Restart-Policy, nicht nur am DBMS. `SHUTDOWN;` taugt hier nur als Neustart. Beleg: [Kapitel 1](01%20Server%20aufsetzen.md) (A3.4).

### 5 Container und Volume waren weg, Neuaufbau am 02.12.2026

- **Problem:** Vor der Abgabe zeigte `docker ps -a` keinen Container `lf8-mysql` und `docker volume ls` kein Volume `datenbank_mysql-data` mehr.
- **Ursache:** Warum Container und Volume verschwunden sind, wissen wir nicht, belegt ist nur der Befund.
- **Lösung:** Server mit `docker compose up -d` neu aufsetzen und die Skripte `01_struktur.sql` bis `03_testdaten.sql` erneut ausführen. Die Compose-Datei blieb unverändert, danach haben die Prüfungen in A3.2 den Stand bestätigt (jetzt 8.4.13).
- **Mitnehmen:** Weil Server (`docker-compose.yml`) und Datenbank (Skripte 01 bis 04) als Dateien vorliegen, ließ sich alles reproduzieren. Daten, die nur im Volume liegen, wären verloren gewesen. Die Skripte liegen deshalb zusätzlich im Ordner [sql/](sql/). Beleg: [Kapitel 1](01%20Server%20aufsetzen.md) (A3.2).

### 6 Warnung 1285 bei `GRANT`

- **Problem:** Alle drei `GRANT`-Anweisungen meldeten `1 warning`, `SHOW WARNINGS` zeigte Code 1285 (`--skip-name-resolve`).
- **Ursache:** Das offizielle `mysql`-Docker-Image startet den Server mit `--skip-name-resolve`, unsere Compose-Datei setzt die Option nicht.
- **Lösung:** Keine Änderung nötig. Unsere Konten haben den Host `localhost`, dafür ist die Warnung unkritisch.
- **Mitnehmen:** Eine Warnung ernst nehmen heißt, sie mit `SHOW WARNINGS` zu lesen und die Ursache zu klären, statt sie zu ignorieren oder gleich etwas umzubauen. `SHOW WARNINGS` zeigt nur das letzte Statement, deshalb direkt danach ausführen. Beleg: [Kapitel 7](07%20Nutzer%20anlegen%20und%20berechtigen.md) (A5.3).

### 7 Container startet "plötzlich" neu, wenn keine WSL-Sitzung offen ist

- **Problem:** Der Container zeigte im Status dauernd `Up 1 second` und startete von selbst neu.
- **Ursache:** Beendet sich die letzte WSL-Sitzung, fährt WSL den Docker-Daemon herunter, der Container bekommt ein Stopp-Signal und startet über `unless-stopped` neu.
- **Lösung:** Eine WSL-Sitzung offen halten, zum Beispiel mit `wsl sleep 7200`.
- **Mitnehmen:** Auch die Umgebung unter dem Container (hier WSL) gehört zum Betriebswissen. Beleg: [Kapitel 1](01%20Server%20aufsetzen.md) (A3.2).

### 8 Unterschiedliche Versionen 8.4.11 und 8.4.13

- **Problem:** Die Protokolle nennen mal 8.4.11, mal 8.4.13.
- **Ursache:** Das Image `mysql:8.4` ist ein Tag, der auf die jeweils aktuelle Patch-Version zeigt. Der erste Aufbau im Oktober lief mit 8.4.11, der Neuaufbau am 02.12.2026 mit 8.4.13.
- **Lösung:** In den Kapiteln steht bei den Ausgaben, von welchem Aufbau sie stammen (siehe auch den Hinweis im [Inhaltsverzeichnis](README.md)).
- **Mitnehmen:** Ein Versions-Tag ohne Patch-Stand ist nicht exakt reproduzierbar. Für wirklich identische Aufbauten müsste man die Version in der Compose-Datei genauer festlegen.

## Was wir gelernt haben

**3NF begründet strukturieren:** Das Tabellenschema in den Kapiteln 3 bis 5 folgt den Spalten der Normalisierung. Wir haben für jede Entscheidung eine Begründung festgehalten: `DECIMAL(10,2)` für Geldbeträge statt `FLOAT`, `VARCHAR` für die PLZ wegen führender Nullen, ein zusammengesetzter Primärschlüssel bei `Position` als schwacher Entität und fünf Fremdschlüssel mit fachlich gewählten Regeln für `ON UPDATE` und `ON DELETE`.

**ER-Modell, EER-Modell und SQL umsetzen:** Aus dem ER- und EER-Modell sind sechs Tabellen mit 27 Spalten geworden, getrennt in `01_struktur.sql` (Struktur), `02_integritaet.sql` (Fremdschlüssel), `03_testdaten.sql` (Daten) und `04_alter.sql` (Änderungen). Die Trennung hat sich bewährt, weil die Reihenfolge beim Anlegen egal ist und die Skripte nach dem Neuaufbau am 02.12.2026 wiederverwendbar waren. Die Testfälle in Kapitel 4 haben gezeigt, dass die Regeln wirklich greifen, nicht nur im Skript stehen.

**Rechte einrichten und prüfen:** Wir haben drei Konten mit minimalen Rechten geplant (Lesen, Datenpflege, Struktur bearbeiten), angelegt und mit `SHOW GRANTS FOR` gegen den Plan geprüft. Dabei haben wir `DROP` und `GRANT OPTION` bewusst nicht vergeben, den Unterschied zwischen `USAGE` und echten Rechten gesehen und die Warnung 1285 eingeordnet.

**Arbeitsweise:** Die Protokolle mit `tee` haben sich bewährt. Konsolenausgaben und Fehlermeldungen konnten wir damit nachlesen, statt sie aus dem Gedächtnis zu beschreiben. Fehler wie der falsche Pfad oder der `latin1`-Client sind dadurch in den Kapiteln dokumentiert, nicht übergangen.
