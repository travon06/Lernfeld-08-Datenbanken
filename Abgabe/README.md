# Lernfeld 8 Abgabe: Datenbank lf8

Gruppe: Marvin, Leander und Tim

Abgabe zu Lernfeld 8, Themenwoche 8.1 "Grundlagen Datenbanken"

Wir haben eine relationale Datenbank für Verkaufsdaten aufgebaut: die Datenbank `lf8` mit sechs Tabellen (`Kunde`, `Verkaeufer`, `Hersteller`, `Artikel`, `Verkauf`, `Position`). Als Server nutzen wir MySQL 8.4 in einem Docker-Container (statt UniServer Zero oder XAMPP), gearbeitet haben wir in der Konsole mit dem Client `mysql`. Die Sitzungen sind mit `tee` protokolliert, SQL und Ergebnisse stehen deshalb als Text in den Kapiteln. Die Aufgabennummern (z. B. A4.1.2) beziehen sich auf die Aufgabenpakete 3 bis 5, Z4.1 ist eine eigene Zusatzaufgabe.

Hinweis zur Version: Die meisten Protokolle stammen vom ersten Aufbau im Oktober (MySQL 8.4.11), den Server haben wir am 02.12.2026 neu aufgesetzt (8.4.13), Z4.1 lief auf diesem neuen Stand. Der Tag `mysql:8.4` zeigt auf die jeweils aktuelle Patch-Version, deshalb unterscheiden sich die beiden Aufbauten in der letzten Stelle. Für die Aussagen der Kapitel macht das keinen Unterschied.

## Datenmodell

![ER-Modell](bilder/er-modell.png)

Das ER-Modell zeigt Kunde, Verkäufer, Verkauf, Verkaufsposition, Artikel und Hersteller mit Attributen, Schlüsseln und (min,max)-Angaben in Chen-Notation.

![EER-Modell](bilder/eer-modell.png)

Das EER-Modell stellt die Verkaufsposition als schwache Entität mit identifizierender Beziehung zum Verkauf dar (Schlüssel: Verkaufs_ID und Positionsnummer). Die Tabellen in den Kapiteln sind das daraus abgeleitete relationale Schema.

## Inhaltsverzeichnis

1. [Server aufsetzen](01%20Server%20aufsetzen.md)
   - [A3.1 Werkzeugentscheidung](01%20Server%20aufsetzen.md#a31-werkzeugentscheidung)
   - [A3.2 Server aufsetzen mit Docker Compose](01%20Server%20aufsetzen.md#a32-server-aufsetzen-mit-docker-compose)
   - [A3.3 Verbindung und Version prüfen](01%20Server%20aufsetzen.md#a33-verbindung-und-version-prüfen)
   - [A3.4 Start und Stopp testen](01%20Server%20aufsetzen.md#a34-start-und-stopp-testen)
2. [Datenbank erstellen](02%20Datenbank%20erstellen.md)
   - [A4.1.2 Datenbank im SQL-Skript definieren](02%20Datenbank%20erstellen.md#a412-datenbank-im-sql-skript-definieren)
   - [A4.1.3 Datenbank anlegen und prüfen](02%20Datenbank%20erstellen.md#a413-datenbank-anlegen-und-prüfen)
3. [Tabellen erstellen](03%20Tabellen%20erstellen.md)
   - [A4.1.2 Tabellen im SQL-Skript definieren](03%20Tabellen%20erstellen.md#a412-tabellen-im-sql-skript-definieren)
   - [A4.1.3 Tabellen anlegen und Struktur prüfen](03%20Tabellen%20erstellen.md#a413-tabellen-anlegen-und-struktur-prüfen)
4. [Tabellen verknüpfen](04%20Tabellen%20verknüpfen.md)
   - [A4.1.4 Beziehungen und Regeln festlegen](04%20Tabellen%20verknüpfen.md#a414-beziehungen-und-regeln-festlegen)
   - [A4.1.4 Fremdschlüssel anlegen und prüfen](04%20Tabellen%20verknüpfen.md#a414-fremdschlüssel-anlegen-und-prüfen)
5. [Tabellen mit Daten füllen](05%20Tabellen%20mit%20Daten%20füllen.md)
   - [A4.2.1 Testdaten planen und einfügen](05%20Tabellen%20mit%20Daten%20füllen.md#a421-testdaten-planen-und-einfügen)
   - [A4.2.1 Ergebnis kontrollieren](05%20Tabellen%20mit%20Daten%20füllen.md#a421-ergebnis-kontrollieren)
6. [Strukturen mit ALTER TABLE verändern](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md)
   - [A4.1.4 Fremdschlüssel nachträglich mit ALTER TABLE](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#a414-fremdschlüssel-nachträglich-mit-alter-table)
   - [Z4.1 Spalte hinzufügen](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-hinzufügen)
   - [Z4.1 Spalte ändern und umbenennen](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-ändern-und-umbenennen)
   - [Z4.1 Spalte mit Standardwert](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-mit-standardwert)
   - [Z4.1 Regel und Index ergänzen](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-regel-und-index-ergänzen)
   - [Z4.1 Änderungen zurückbauen](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-änderungen-zurückbauen)
7. [Nutzer anlegen und berechtigen](07%20Nutzer%20anlegen%20und%20berechtigen.md)
   - [A5.1 Rechte planen](07%20Nutzer%20anlegen%20und%20berechtigen.md#a51-rechte-planen)
   - [A5.2 Benutzerkonten anlegen](07%20Nutzer%20anlegen%20und%20berechtigen.md#a52-benutzerkonten-anlegen)
   - [A5.3 Rechte vergeben und anzeigen](07%20Nutzer%20anlegen%20und%20berechtigen.md#a53-rechte-vergeben-und-anzeigen)
8. [Herausforderungen und Reflexion](08%20Herausforderungen%20und%20Reflexion.md)
   - [Herausforderungen und Lösungen](08%20Herausforderungen%20und%20Reflexion.md#herausforderungen-und-lösungen)
   - [Was wir gelernt haben](08%20Herausforderungen%20und%20Reflexion.md#was-wir-gelernt-haben)
9. [SQL-Dateien einer anderen Gruppe prüfen](09%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md)
   - [A4.2.5 Prüfprotokoll zu den Skripten der Gruppe von Nils](09%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md#a425-prüfprotokoll-zu-den-skripten-der-gruppe-von-nils)

## Dateien

Die vollständigen Skripte (mit allen Kommentaren) liegen im Ordner `sql/`:

| Datei | Inhalt | Kapitel |
| --- | --- | --- |
| [docker-compose.yml](sql/docker-compose.yml) | Server mit Image, Zeichensatz, Port und Volume | [1](01%20Server%20aufsetzen.md) |
| [01_struktur.sql](sql/01_struktur.sql) | Datenbank und sechs Tabellen | [2](02%20Datenbank%20erstellen.md), [3](03%20Tabellen%20erstellen.md) |
| [02_integritaet.sql](sql/02_integritaet.sql) | fünf Fremdschlüssel mit ON UPDATE und ON DELETE | [4](04%20Tabellen%20verknüpfen.md), [6](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md) |
| [03_testdaten.sql](sql/03_testdaten.sql) | Stammdaten, Beispieldaten und fünf Testartikel | [5](05%20Tabellen%20mit%20Daten%20füllen.md) |
| [04_alter.sql](sql/04_alter.sql) | Zusatzaufgabe Z4.1 mit Zurückbauen | [6](06%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md) |

Die geprüften Skripte der Gruppe von Nils (T-SQL für Microsoft SQL Server) liegen unverändert in [sql_andere_gruppe/](sql_andere_gruppe/), das Prüfprotokoll steht in [Kapitel 9](09%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md).

