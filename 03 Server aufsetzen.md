[← Inhaltsverzeichnis](README.md)

# 3 Server aufsetzen

## A3.1 Werkzeugentscheidung

**Aufgabe:** Begründet entscheiden, mit welcher Umgebung wir arbeiten, und einen Einrichtungsplan festhalten.

**Beschreibung:** Wir nutzen statt UniServer Zero oder XAMPP eine vorhandene Docker-Umgebung mit dem Image `mysql:8.4` (Container `lf8-mysql`, läuft über WSL). Gründe:

- Reproduzierbar: Version, Zeichensatz, Port und Zugangsdaten stehen in einer Compose-Datei.
- Kein Eingriff ins Windows-System, und es läuft nur der Datenbankserver, wie in A3.2 verlangt.
- Echtes MySQL statt MariaDB (`mysql.user` statt `mysql.global_priv`).

Nachteil: Wer Docker nicht hat, kann den Weg nicht nachbauen. Rückfallweg wäre UniServer Zero (portabel, keine Rechte nötig), den haben wir nicht ausprobiert.

**Vergleich der Varianten:**

| Kriterium | UniServer Zero | XAMPP | Docker-Container `lf8-mysql` (unsere Wahl) |
| --- | --- | --- | --- |
| Installationsrechte | keine nötig, portabel entpacken | Installer, am Schulnotebook oft problematisch | Docker und WSL müssen einmalig vorhanden sein, sind es bei uns |
| Portabilität | Ordner kopieren | fest installiert | Compose-Datei plus Volume, überall gleich startbar |
| Mitgeliefertes | Server, Apache, phpMyAdmin | MariaDB, Apache, phpMyAdmin | nur der Datenbankserver |
| Produkt | MariaDB oder MySQL je nach Paket | MariaDB | echtes MySQL 8.4 |
| Reproduzierbarkeit | Handarbeit (Passwort, Start) | Handarbeit | alles in `docker-compose.yml` festgeschrieben |

**Verwaltungswerkzeug:** Die SQL-Arbeit läuft vorrangig im Konsolenclient `mysql` im Container. phpMyAdmin gibt es in dieser Umgebung nicht, weil kein Apache läuft. DBeaver Community wäre die grafische Ergänzung, ist aber nicht eingerichtet und wurde nicht geprüft. MySQL Workbench setzen wir laut Aufgabenblatt nicht ein.

**Einrichtungsplan:**

| Punkt | Festlegung |
| --- | --- |
| Produkt, Version | MySQL Community Server, Image `mysql:8.4` (beim ersten Aufbau 8.4.11) |
| Zielordner | Compose-Datei `docker-compose.yml` im Ordner `Datenbank/`, die Daten liegen im Docker-Volume `datenbank_mysql-data` (nicht im Ordner) |
| Dokumentationsordner | dieser Abgabeordner mit den Kapiteln, die Skripte liegen unter [sql/](sql/) |
| Verwaltungswerkzeug | Konsolenclient `mysql` im Container |
| Port | 3306 (Host) auf 3306 (Container) |
| Konten | `root`/`root` und `user`/`wasser` (reine Lern-Zugangsdaten) |
| Rückfallweg | UniServer Zero, ungetestet |

Hinweis zur Sicherheit: Die Compose-Datei veröffentlicht den Port als `"3306:3306"`, also auf allen Netzwerkschnittstellen. Sauberer wäre `"127.0.0.1:3306:3306"`, für diese Lernumgebung haben wir es nicht geändert.

**SQL-Statement:** keins, A3.1 ist eine reine Planungsaufgabe. Die Umsetzung mit Befehlen folgt in A3.2.

**Ergebnis:** Entscheidung für den Docker-Container `lf8-mysql` mit MySQL 8.4 und dem Konsolenclient `mysql`, festgehalten im Vergleich und im Einrichtungsplan oben.

## A3.2 Server aufsetzen mit Docker Compose

**Aufgabe:** Den Server reproduzierbar einrichten und starten.

**Beschreibung:** Die Compose-Datei ([vollständig unter sql/docker-compose.yml](sql/docker-compose.yml)) legt Image, Containername, Datenbank `lf8`, Benutzer `user`, Port, Zeichensatz (`utf8mb4`, Kollation `utf8mb4_unicode_ci`) und das Volume für die Daten fest. Das Volume sorgt dafür, dass die Daten einen Neustart überstehen. Die Protokolle in A3.3 und A3.4 stammen vom ursprünglichen Container vom 20.10.2026 (ID `89ac8b0b849d`, MySQL 8.4.11).

```yaml
services:
  mysql:
    image: mysql:8.4
    container_name: lf8-mysql
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: lf8
      MYSQL_USER: user
      MYSQL_PASSWORD: wasser
    ports:
      - "3306:3306"
    command:
      - --character-set-server=utf8mb4
      - --collation-server=utf8mb4_unicode_ci
    volumes:
      - mysql-data:/var/lib/mysql

volumes:
  mysql-data:
```

```bash
cd Datenbank
wsl docker compose up -d
```

**Ergebnis:** Den Aufbau mit `docker compose up -d` haben wir am 03.12.2026 noch einmal echt ausgeführt. Damit der laufende Container `lf8-mysql` nicht berührt wird, haben wir dafür eine Kopie der Compose-Datei benutzt, in der nur der Containername (`lf8-mysql-test`), der Host-Port (`3307`) und der Volume-Name (`mysql-data-test`) geändert sind, dazu den Projektnamen `lf8test` (`-p lf8test`). Das Image war lokal schon vorhanden, deshalb gibt es keine `Pulled`-Zeile. Die Protokolle in A3.3 und A3.4 stammen weiterhin vom Oktober-Container.

```text
$ wsl docker compose -p lf8test -f <Kopie> up -d
 Network lf8test_default  Creating
 Network lf8test_default  Created
 Volume "lf8test_mysql-data-test"  Creating
 Volume "lf8test_mysql-data-test"  Created
 Container lf8-mysql-test  Creating
 Container lf8-mysql-test  Created
 Container lf8-mysql-test  Starting
 Container lf8-mysql-test  Started
```

Kontrolle des Testaufbaus (für diesen Aufbau gibt es kein tee-Protokoll, die Werte stehen deshalb als Tabelle):

| Prüfung | SQL/Befehl | Ergebnis |
| --- | --- | --- |
| Docker | `wsl docker version --format 'Client {{.Client.Version}} / Server {{.Server.Version}}'` | `Client 28.3.3 / Server 28.3.3` |
| Compose | `wsl docker compose version` | `Docker Compose version v2.39.1` |
| Container | `wsl docker ps --filter name=lf8-mysql-test --format '{{.Names}} {{.Status}} {{.Ports}}'` | `lf8-mysql-test Up 12 seconds 33060/tcp, 0.0.0.0:3307->3306/tcp, [::]:3307->3306/tcp` |
| Neustartverhalten | `docker inspect lf8-mysql-test --format '{{.HostConfig.RestartPolicy.Name}}'` | `unless-stopped` |
| Serverversion | `SELECT VERSION();` | `8.4.11` |
| Servervorgaben | `SELECT @@datadir, @@lower_case_table_names, @@port, @@character_set_server, @@collation_server;` | `/var/lib/mysql/`, `0`, `3306`, `utf8mb4`, `utf8mb4_unicode_ci` |
| Fehler im Log | `docker logs lf8-mysql-test`, nach `[ERROR]` durchsucht | 0 Treffer |
| Konten | `SELECT user, host FROM mysql.user;` | `root`@`%`, `root`@`localhost`, `user`@`%` plus die drei Systemkonten `mysql.infoschema`, `mysql.session`, `mysql.sys`, keine Übungskonten |

Der Port im Container ist weiterhin 3306 (`@@port`), nur der Host-Port der Kopie ist 3307. Danach haben wir den Testaufbau mit `docker compose -p lf8test down -v` entfernt. Das löscht nur den Testcontainer, sein Netzwerk und sein Volume `lf8test_mysql-data-test`. Der Container `lf8-mysql` und das Volume `datenbank_mysql-data` sind unverändert.

Die Kontenliste entspricht damit der Ausgangsliste, die [Kapitel 10](10%20Nutzer%20anlegen%20und%20berechtigen.md) vor dem Anlegen der Übungskonten zeigt (sechs Konten).

Wichtig für später: `lower_case_table_names` ist 0, Tabellennamen sind unter Linux also case-sensitive (`Kunde`, nicht `kunde`).

Betriebshinweis: Beendet sich die letzte WSL-Sitzung, fährt WSL den Docker-Daemon herunter und der Container startet über `unless-stopped` neu. Abhilfe: eine WSL-Sitzung offen halten (`wsl sleep 7200`).

## A3.3 Verbindung und Version prüfen

**Aufgabe:** Lokal anmelden, Version, Datenbanken und Port prüfen, die Testdatenbank `db_probe` anlegen und wieder löschen, alles mit `tee` protokollieren.

**Beschreibung:** Die Anmeldung entspricht `mysql -h localhost -u root -p`, im Container über `wsl docker exec`. `tee` schreibt Ein- und Ausgaben in eine Textdatei, `notee` beendet die Mitschrift (beides Clientkommandos, kein SQL). Dass `SHOW DATABASES` am Ende wieder die Anfangsliste zeigt, belegt, dass das Datenverzeichnis beschreibbar ist. Das Protokoll stammt vom ersten Aufbau (8.4.11).

```sql
SELECT VERSION();
SELECT @@version_comment, @@version_compile_os;
SHOW DATABASES;
SHOW VARIABLES LIKE 'port';
SELECT @@port AS port, @@hostname AS host, @@datadir AS datadir;
CREATE DATABASE db_probe CHARACTER SET utf8mb4;
SHOW DATABASES;
SELECT schema_name, default_character_set_name, default_collation_name FROM information_schema.schemata WHERE schema_name = 'db_probe';
DROP DATABASE db_probe;
SHOW DATABASES;
```

**Ergebnis** (Datei `/tmp/A3_3.txt`, Tabellenrahmen und Kopfzeilen weggelassen):

```text
mysql> SELECT VERSION();
| 8.4.11    |

mysql> SELECT @@version_comment, @@version_compile_os;
| MySQL Community Server - GPL | Linux |

mysql> SHOW DATABASES;
| information_schema | lf8 | mysql | performance_schema | sys |
5 rows in set (0.00 sec)

mysql> SHOW VARIABLES LIKE 'port';
| port          | 3306  |

mysql> SELECT @@port AS port, @@hostname AS host, @@datadir AS datadir;
| 3306 | 89ac8b0b849d | /var/lib/mysql/ |

mysql> CREATE DATABASE db_probe CHARACTER SET utf8mb4;
Query OK, 1 row affected (0.01 sec)

mysql> SHOW DATABASES;
| db_probe | information_schema | lf8 | mysql | performance_schema | sys |
6 rows in set (0.00 sec)

mysql> SELECT schema_name, default_character_set_name, default_collation_name FROM information_schema.schemata WHERE schema_name = 'db_probe';
| db_probe    | utf8mb4                    | utf8mb4_0900_ai_ci     |

mysql> DROP DATABASE db_probe;
Query OK, 0 rows affected (0.02 sec)

mysql> SHOW DATABASES;
| information_schema | lf8 | mysql | performance_schema | sys |
5 rows in set (0.00 sec)

mysql> notee
```

**Auswertung:**

- MySQL Community Server 8.4.11 auf Linux (im Container), kein MariaDB. Port 3306 passt zum Compose-Mapping, `host` ist die Container-ID. Vom Windows-Host aus meldete `Test-NetConnection localhost -Port 3306` `TcpTestSucceeded : True`.
- `lf8` war schon da (aus `MYSQL_DATABASE`), `db_probe` ist am Ende wieder weg.
- Auffällig: `db_probe` hat die Kollation `utf8mb4_0900_ai_ci`, nicht die Servervorgabe `utf8mb4_unicode_ci`. Wer nur den Zeichensatz nennt, bekommt die Standard-Kollation dieses Zeichensatzes. Deshalb nennen wir die Kollation bei `lf8` ausdrücklich (siehe [Kapitel 4](04%20Datenbank%20erstellen.md)).

## A3.4 Start und Stopp testen

**Aufgabe:** Den Server kontrolliert beenden, prüfen, dass keine Verbindung mehr möglich ist, und wieder starten.

**Beschreibung:** Bei Docker ist `mysqld` der Hauptprozess des Containers. `SHUTDOWN;` beendet ihn, danach startet `unless-stopped` den Container sofort neu. Deshalb testen wir `SHUTDOWN;` und `docker stop`. Damit wir zeigen können, dass Daten den Stopp überstehen, legen wir vorher die Testdatenbank `db_neustart` an (`lf8` bleibt unberührt). Die Zahlen und Ausgaben stammen vom ersten Aufbau (8.4.11), das Blatt verlangt `SELECT VERSION()` nach dem Neustart, es steht in Teil 2 und Teil 4.

**Teil 1: SHUTDOWN**

```sql
SELECT VERSION(), NOW();
CREATE DATABASE db_neustart CHARACTER SET utf8mb4;
CREATE TABLE db_neustart.marker (id INT PRIMARY KEY, text VARCHAR(40)) ENGINE=InnoDB;
INSERT INTO db_neustart.marker VALUES (1, 'vor dem Stopp');
SELECT * FROM db_neustart.marker;
SHUTDOWN;
```

```text
mysql> SELECT VERSION(), NOW();
+-----------+---------------------+
| VERSION() | NOW()               |
+-----------+---------------------+
| 8.4.11    | 2026-10-20 06:44:12 |
+-----------+---------------------+
1 row in set (0.01 sec)

mysql> CREATE DATABASE db_neustart CHARACTER SET utf8mb4;
Query OK, 1 row affected (0.01 sec)

mysql> CREATE TABLE db_neustart.marker (id INT PRIMARY KEY, text VARCHAR(40)) ENGINE=InnoDB;
Query OK, 0 rows affected (0.06 sec)

mysql> INSERT INTO db_neustart.marker VALUES (1, 'vor dem Stopp');
Query OK, 1 row affected (0.02 sec)

mysql> SELECT * FROM db_neustart.marker;
+----+---------------+
| id | text          |
+----+---------------+
|  1 | vor dem Stopp |
+----+---------------+
1 row in set (0.00 sec)

mysql> SHUTDOWN;
Query OK, 0 rows affected (0.00 sec)
```

Laut Log (UTC) kam um 06:44:12 `Received SHUTDOWN from user root`, um 06:44:14 `Shutdown complete` (Exit-Code 0), Docker startete den Container selbst neu (`RestartCount=1`) und um 06:44:17 war der Server wieder `ready for connections`.

**Teil 2: Version und Daten nach dem automatischen Neustart** (Datei `/tmp/A3_4b.txt`, Sitzung etwa 40 Sekunden nach dem Neustart)

```sql
SELECT VERSION(), NOW();
SHOW DATABASES;
SELECT * FROM db_neustart.marker;
```

```text
mysql> SELECT VERSION(), NOW();
+-----------+---------------------+
| VERSION() | NOW()               |
+-----------+---------------------+
| 8.4.11    | 2026-10-20 06:44:55 |
+-----------+---------------------+
1 row in set (0.00 sec)

mysql> SHOW DATABASES;
+--------------------+
| Database           |
+--------------------+
| db_neustart        |
| information_schema |
| lf8                |
| mysql              |
| performance_schema |
| sys                |
+--------------------+
6 rows in set (0.01 sec)

mysql> SELECT * FROM db_neustart.marker;
+----+---------------+
| id | text          |
+----+---------------+
|  1 | vor dem Stopp |
+----+---------------+
1 row in set (0.01 sec)
```

Die Version ist vor und nach dem Neustart dieselbe (8.4.11), und die Daten haben den Neustart überstanden. Die Serverlaufzeit lag laut `performance_schema` bei 39 Sekunden, der Neustart war also frisch. "Keine Verbindung mehr möglich" ist mit `SHUTDOWN;` allein kaum prüfbar, weil der Server nach vier Sekunden wieder da ist.

**Teil 3: manueller Stopp mit docker stop**

```bash
wsl docker stop lf8-mysql
wsl docker ps -a --filter name=lf8 --format '{{.Names}} | {{.Status}}'
wsl docker exec -e MYSQL_PWD=root lf8-mysql mysql -uroot -e "SELECT VERSION()"
Test-NetConnection localhost -Port 3306
```

```text
lf8-mysql | Exited (0) Less than a second ago
Error response from daemon: container 89ac8b0b849d... is not running
TcpTestSucceeded : False
```

Auch nach weiteren Sekunden blieb der Container auf `Exited (0)`, die Restart-Policy greift bei `docker stop` nicht.

**Teil 4: erneut starten**

```bash
wsl docker start lf8-mysql
wsl docker ps --filter name=lf8
```

```text
lf8-mysql | Up 5 seconds | 0.0.0.0:3306->3306/tcp, [::]:3306->3306/tcp, 33060/tcp
```

Danach in der Konsole (Datei `/tmp/A3_4c.txt`):

```sql
SELECT VERSION();
SELECT * FROM db_neustart.marker;
DROP DATABASE db_neustart;
SHOW DATABASES;
```

```text
mysql> SELECT VERSION();
+-----------+
| VERSION() |
+-----------+
| 8.4.11    |
+-----------+
1 row in set (0.00 sec)

mysql> SELECT * FROM db_neustart.marker;
+----+---------------+
| id | text          |
+----+---------------+
|  1 | vor dem Stopp |
+----+---------------+
1 row in set (0.02 sec)

mysql> DROP DATABASE db_neustart;
Query OK, 1 row affected (0.04 sec)

mysql> SHOW DATABASES;
+--------------------+
| Database           |
+--------------------+
| information_schema |
| lf8                |
| mysql              |
| performance_schema |
| sys                |
+--------------------+
5 rows in set (0.00 sec)
```

Der Server war nach etwa drei Sekunden erreichbar (`TcpTestSucceeded : True`), die Version blieb 8.4.11, die Daten waren unverändert da. `db_neustart` haben wir danach wieder gelöscht, die Datenbankliste entspricht dem Ausgangszustand.

| Aktion | Wirkung im Docker-Setup |
| --- | --- |
| `SHUTDOWN;` als root | Server beendet, Container startet über `unless-stopped` automatisch neu |
| `docker stop lf8-mysql` | Server geordnet beendet, Container bleibt aus, Port 3306 antwortet nicht |
| `docker start lf8-mysql` | Server nach ca. 3 Sekunden bereit, Daten unverändert |

Praktische Regel: Zum bewussten Ausschalten `docker stop lf8-mysql`, zum Einschalten `docker start lf8-mysql`. `SHUTDOWN;` taugt hier nur zum Neustart.
