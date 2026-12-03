[← Inhaltsverzeichnis](README.md)

# 11 Herausforderungen und Reflexion

Dieses Kapitel fasst zusammen, was bei der Arbeit nicht auf Anhieb geklappt hat, woran es lag und was wir daraus mitnehmen. Alle Punkte sind in den Kapiteln 1 bis 12 mit Ausgaben oder Befehlen belegt, die Verweise stehen jeweils dabei.

## Herausforderungen und Lösungen

### 1 Falscher Dateipfad bei `source`

- **Problem:** Der erste `source /tmp/lf8/01_struktur.sql` endete mit `Failed to open file '/tmp/lf8/01_struktur.sql', error: 2`, es wurden keine Tabellen angelegt.
- **Ursache:** Wir hatten die Skripte mit falschem Pfad in den Container kopiert. Der Fehler kam vom Client, der die Datei nicht finden konnte, nicht vom Server.
- **Lösung:** Dateien neu in den Container kopieren und `source` wiederholen. Vorher haben `SHOW WARNINGS` und `SHOW TABLES` (beide `Empty set`) gezeigt, dass nichts halb ausgeführt war.
- **Mitnehmen:** Bei `source` zuerst prüfen, ob die Datei im Container am erwarteten Ort liegt, und danach mit `SHOW TABLES` kontrollieren, was wirklich angekommen ist. Beleg: [Kapitel 5](05%20Tabellen%20erstellen.md).

### 2 Der Client lief mit `latin1`

- **Problem:** Die Abfrage der Zeichensatzvariablen zeigte im ersten Lauf `latin1` für `@@character_set_client` und `@@character_set_connection`, der Server selbst nutzt `utf8mb4`.
- **Ursache:** Der Konsolenclient im Container startet ohne weitere Angabe mit `latin1`. Umlaute wie in `Hämäläinen` oder `Österreich` würden damit falsch gespeichert.
- **Lösung:** Den Client mit `--default-character-set=utf8mb4` starten. Im zweiten Lauf zeigten alle vier Zeichensatzwerte `utf8mb4`, und die Umlaut-Kontrolle in Kapitel 7 lieferte korrekte Werte.
- **Mitnehmen:** Zeichensatz gilt getrennt für Server, Verbindung und Client. Alle drei gehören in die Kontrolle, nicht nur die Servervorgabe. Beleg: [Kapitel 4](04%20Datenbank%20erstellen.md), [Kapitel 5](05%20Tabellen%20erstellen.md) und [Kapitel 7](07%20Tabellen%20mit%20Daten%20füllen.md).

### 3 Kollation `utf8mb4_0900_ai_ci` statt `utf8mb4_unicode_ci`

- **Problem:** Die Testdatenbank `db_probe` hatte die Kollation `utf8mb4_0900_ai_ci`, obwohl der Server `utf8mb4_unicode_ci` als Vorgabe hat.
- **Ursache:** Wer bei `CREATE DATABASE` nur den Zeichensatz nennt, bekommt die Standard-Kollation dieses Zeichensatzes und nicht die Servervorgabe.
- **Lösung:** Bei `lf8` die Kollation ausdrücklich angeben (`CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`) und per `information_schema.tables` kontrollieren, dass alle sechs Tabellen `utf8mb4_unicode_ci` haben.
- **Mitnehmen:** Servervorgaben gelten nicht automatisch für jede neue Datenbank. Was wichtig ist, schreiben wir ins Skript. Beleg: [Kapitel 3](03%20Server%20aufsetzen.md) (A3.3), [Kapitel 4](04%20Datenbank%20erstellen.md) und [Kapitel 5](05%20Tabellen%20erstellen.md).

### 4 `SHUTDOWN;` startet den Container neu

- **Problem:** Nach `SHUTDOWN;` war der Server nach wenigen Sekunden wieder da, "keine Verbindung mehr möglich" ließ sich damit nicht prüfen.
- **Ursache:** `mysqld` ist der Hauptprozess des Containers. Endet er, startet Docker den Container wegen der Restart-Policy `unless-stopped` selbst neu (laut Log von 06:44:12 bis 06:44:17 UTC).
- **Lösung:** Für den bewussten Stopp `docker stop lf8-mysql` nutzen, dabei greift die Restart-Policy nicht (`Exited (0)`, `TcpTestSucceeded : False`), und mit `docker start lf8-mysql` wieder starten.
- **Mitnehmen:** In Containern hängt das Stopp-Verhalten an der Restart-Policy, nicht nur am DBMS. `SHUTDOWN;` taugt hier nur als Neustart. Beleg: [Kapitel 3](03%20Server%20aufsetzen.md) (A3.4).

### 5 Warnung 1285 bei `GRANT`

- **Problem:** Alle drei `GRANT`-Anweisungen meldeten `1 warning`, `SHOW WARNINGS` zeigte Code 1285 (`--skip-name-resolve`).
- **Ursache:** Das offizielle `mysql`-Docker-Image startet den Server mit `--skip-name-resolve`, unsere Compose-Datei setzt die Option nicht.
- **Lösung:** Keine Änderung nötig. Unsere Konten haben den Host `localhost`, dafür ist die Warnung unkritisch.
- **Mitnehmen:** Eine Warnung ernst nehmen heißt, sie mit `SHOW WARNINGS` zu lesen und die Ursache zu klären, statt sie zu ignorieren oder gleich etwas umzubauen. `SHOW WARNINGS` zeigt nur das letzte Statement, deshalb direkt danach ausführen. Beleg: [Kapitel 10](10%20Nutzer%20anlegen%20und%20berechtigen.md) (A5.3).

### 6 Container startet "plötzlich" neu, wenn keine WSL-Sitzung offen ist

- **Problem:** Der Container zeigte im Status dauernd `Up 1 second` und startete von selbst neu.
- **Ursache:** Beendet sich die letzte WSL-Sitzung, fährt WSL den Docker-Daemon herunter, der Container bekommt ein Stopp-Signal und startet über `unless-stopped` neu.
- **Lösung:** Eine WSL-Sitzung offen halten, zum Beispiel mit `wsl sleep 7200`.
- **Mitnehmen:** Auch die Umgebung unter dem Container (hier WSL) gehört zum Betriebswissen. Beleg: [Kapitel 3](03%20Server%20aufsetzen.md) (A3.2).

### 7 Der Prompt `->` bei fehlendem Semikolon

- **Problem:** Nach einer `SELECT`-Zeile ohne Semikolon passierte nichts, der Client zeigte nur `    ->`.
- **Ursache:** Der Client wartet auf das Anweisungsende. Das ist ein Zustand des Clients, keine Fehlermeldung des Servers.
- **Lösung:** `\c` verwirft die Eingabe, oder ein `;` auf der nächsten Zeile beendet sie. In einer Terminalsitzung in einem Wegwerf-Container haben wir das Verhalten nachgestellt und bestätigt.
- **Mitnehmen:** Eine Fehlermeldung mit `ERROR` und Nummer kommt vom Server, der Prompt `->` nicht. Beleg: [Kapitel 8](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md) (A4.2.4).

### 8 Normalisierung: Entscheidungen bei unvollständigen Daten

- **Problem:** Die Rohdaten hatten unterschiedliche Schreibweisen (Holland, Östereich), fehlende Währung, ein Sammelfeld mit zwei Beträgen und unvollständige PLZ.
- **Ursache:** Die Daten stammen aus einer frei gepflegten Tabelle, nicht aus einem System mit Prüfregeln.
- **Lösung:** Wir haben in der Prüfliste getrennt: Schreibweisen vereinheitlichen (sichere Korrektur), fehlende Fakten wie die Währung oder ein Verkaufsdatum nicht erfinden, sondern als Annahme dokumentieren. Den Ort aus der PLZ haben wir bewusst nicht in eine eigene Tabelle ausgelagert: Für neun Kunden wäre das mehr Aufwand als Nutzen, und die PLZ ist nur zusammen mit dem Land eindeutig und teils unvollständig. Die Anschrift bleibt deshalb in `Kunde`. Damit sichtbar ist, dass wir die strenge Form beherrschen, haben wir die 3NF-Variante mit Tabelle `Ort` zusätzlich aufgeschrieben und in einem Testcontainer ausgeführt. Auch `total_price` bleibt als bekannte Redundanz erhalten.
- **Mitnehmen:** Die 3NF ist ein Werkzeug, kein Selbstzweck. Jede Abweichung muss begründet und als Annahme sichtbar sein. Beleg: [Kapitel 1](01%20Normalisierung%20von%20Verkaufsdaten.md).

### 9 ER- und EER-Modell: Position als schwache Entität

- **Problem:** Eine Verkaufsposition hat keinen eigenen natürlichen Schlüssel, die Positionsnummer ist allein mehrfach vergeben.
- **Ursache:** Die Nummer zählt pro Verkauf ab 1, (6, 1) und (9, 1) haben dieselbe Positionsnummer.
- **Lösung:** Im EER-Modell als schwache Entität mit partiellem Schlüssel und identifizierender Beziehung, im Tabellenmodell als zusammengesetzter Primärschlüssel (`sale_id`, `position_no`). Eine eigene Positions-ID haben wir bewusst nicht eingeführt. Die Regel "mindestens eine Position je Verkauf" lässt sich mit Schlüsseln nicht erzwingen.
- **Mitnehmen:** Nicht jede Anforderung des Modells lässt sich mit PK und FK abbilden, manches bleibt Sache der Anwendung. Beleg: [Kapitel 2](02%20ER-Modell%20und%20EER-Modell.md).

### 10 Skripte einer anderen Gruppe prüfen

- **Problem:** Die Skripte der Gruppe von Nils sind T-SQL für Microsoft SQL Server, unser Server ist MySQL, ausführen konnten wir sie dort nicht.
- **Ursache:** Die Dialekte unterscheiden sich (zum Beispiel Syntax für Schlüssel, Typen und Zeichenketten).
- **Lösung:** Wir haben die Skripte statisch geprüft, daraus das relationale Modell und eine Soll-Tabelle selbst abgeleitet (als "von uns abgeleitet" gekennzeichnet) und die INSERTs mit den Rohdaten verglichen. Das Prüfprotokoll enthält 13 Prüfpunkte.
- **Mitnehmen:** Prüfen heißt, ein Soll aus der Aufgabe abzuleiten und gegen das Ist zu halten. Beleg: [Kapitel 12](12%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md) (A4.2.5).

## Was wir gelernt haben

**Normalisierung (0NF bis 3NF):** Wir haben die Rohdaten Schritt für Schritt zerlegt und bei jedem Schritt die Abhängigkeit benannt: Teilabhängigkeiten in der 2NF, transitive Abhängigkeiten in der 3NF. Die Anomalien (Ändern, Einfügen, Löschen) haben wir an konkreten Zeilen gezeigt. Gelernt haben wir vor allem, dass Annahmen von Fakten getrennt werden müssen und dass eine strenge 3NF nicht immer die beste Lösung ist (Ort und PLZ, `total_price`).

**ER- und EER-Modell:** Aus der 3NF haben wir Entitäten, Beziehungen und (min,max)-Angaben in Look-across-Schreibweise abgeleitet und an zwei Verkäufen geprüft. Die Verkaufsposition als schwache Entität hat gezeigt, wie ein zusammengesetzter Schlüssel fachlich entsteht. Beim Ableiten des Tabellenschemas haben wir acht Vergleichspunkte dokumentiert, darunter die Grenzen von Schlüsseln.

**3NF begründet strukturieren:** Das Tabellenschema in den Kapiteln 5 bis 7 folgt den Spalten der Normalisierung. Wir haben für jede Entscheidung eine Begründung festgehalten: `DECIMAL(10,2)` für Geldbeträge statt `FLOAT`, `VARCHAR` für die PLZ wegen führender Nullen, ein zusammengesetzter Primärschlüssel bei `Position` als schwacher Entität und fünf Fremdschlüssel mit fachlich gewählten Regeln für `ON UPDATE` und `ON DELETE`.

**ER-Modell, EER-Modell und SQL umsetzen:** Aus dem ER- und EER-Modell sind sechs Tabellen mit 27 Spalten geworden, getrennt in `01_struktur.sql` (Struktur), `02_integritaet.sql` (Fremdschlüssel), `03_testdaten.sql` (Daten) und `04_alter.sql` (Änderungen). Die Trennung hat sich bewährt, weil die Reihenfolge beim Anlegen egal ist und sich jede Datei einzeln ausführen und prüfen ließ. Die Testfälle in Kapitel 6 haben gezeigt, dass die Regeln wirklich greifen, nicht nur im Skript stehen.

**Rechte einrichten und prüfen:** Wir haben drei Konten mit minimalen Rechten geplant (Lesen, Datenpflege, Struktur bearbeiten), angelegt und mit `SHOW GRANTS FOR` gegen den Plan geprüft. Dabei haben wir `DROP` und `GRANT OPTION` bewusst nicht vergeben, den Unterschied zwischen `USAGE` und echten Rechten gesehen und die Warnung 1285 eingeordnet. Im Praxistest (A5.4) haben die Konten genau das gedurft, was geplant war, die Fehler 1142, 1044 und 1227 zeigten die Grenzen. Die Speicherorte (`mysql.user`, `mysql.db`) haben wir in A5.5 untersucht, und beim Entziehen (A5.6) stellte sich heraus, dass schon `USE lf8` ohne Recht scheitert. Zum Schluss haben wir die Umgebung aufgeräumt und mit einer Gegenkontrolle der `SHOW GRANTS` bestätigt, dass nichts Fremdes verändert wurde.

**Fehleranalyse und SQL verbessern:** In Kapitel 8 haben wir Fehler nach Befehlsgruppe (DDL, DML, DQL) eingeordnet und gelernt, Meldungen des Servers (`ERROR` mit Nummer) von Zuständen des Clients (Prompt `->`) zu unterscheiden. Dazu gehört der Blick auf stille Fehler wie das verlorene `Ö`.

**Arbeitsweise:** Die Protokolle mit `tee` haben sich bewährt. Konsolenausgaben und Fehlermeldungen konnten wir damit nachlesen, statt sie aus dem Gedächtnis zu beschreiben. Fehler wie der falsche Pfad oder der `latin1`-Client sind dadurch in den Kapiteln dokumentiert, nicht übergangen.
