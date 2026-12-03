# Lernfeld 8 Abgabe: Datenbank lf8

Gruppe: Marvin, Leander und Tim

Abgabe zu Lernfeld 8, Themenwoche 8.1 "Grundlagen Datenbanken"

Wir haben eine relationale Datenbank für Verkaufsdaten aufgebaut: die Datenbank `lf8` mit sechs Tabellen (`Kunde`, `Verkaeufer`, `Hersteller`, `Artikel`, `Verkauf`, `Position`). Als Server nutzen wir MySQL 8.4 in einem Docker-Container (statt UniServer Zero oder XAMPP), gearbeitet haben wir in der Konsole mit dem Client `mysql`. Die Sitzungen sind mit `tee` protokolliert, SQL und Ergebnisse stehen deshalb als Text in den Kapiteln. Die Aufgaben nennen die Datenbank `dbverkauf`, wir verwenden stattdessen die vom Container bereits angelegte, leere Datenbank `lf8` (siehe [Kapitel 4](04%20Datenbank%20erstellen.md)). Die Aufgabennummern (z. B. A4.1.2) beziehen sich auf die Aufgabenpakete 1 bis 5, Z4.1 ist eine eigene Zusatzaufgabe.

Hinweis zur Version: Alle Protokolle stammen vom Aufbau im Oktober (MySQL 8.4.11). Den Aufbau mit `docker compose up -d` (A3.2) und das Skript `04_alter.sql` (Z4.1) haben wir am 03.12.2026 zusätzlich in frischen Testcontainern mit demselben Image (8.4.11) ausgeführt, ohne den Oktober-Container zu verändern. Der Tag `mysql:8.4` zeigt auf die jeweils aktuelle Patch-Version, ein späterer Aufbau kann sich deshalb in der letzten Stelle unterscheiden.

## Datenmodell

![ER-Modell](bilder/er-modell.png)

Das ER-Modell zeigt Kunde, Verkäufer, Verkauf, Verkaufsposition, Artikel und Hersteller mit Attributen, Schlüsseln und (min,max)-Angaben in Chen-Notation.

![EER-Modell](bilder/eer-modell.png)

Das EER-Modell stellt die Verkaufsposition als schwache Entität mit identifizierender Beziehung zum Verkauf dar (Schlüssel: Verkaufs_ID und Positionsnummer). Die Tabellen in den Kapiteln sind das daraus abgeleitete relationale Schema. Herleitung und Begründung stehen in [Kapitel 1](01%20Normalisierung%20von%20Verkaufsdaten.md) (Normalisierung) und [Kapitel 2](02%20ER-Modell%20und%20EER-Modell.md) (ER- und EER-Modell).

## Inhaltsverzeichnis

1. [Normalisierung von Verkaufsdaten](01%20Normalisierung%20von%20Verkaufsdaten.md)
    - [A1.1 Rohdaten sichern und Datenprobleme markieren](01%20Normalisierung%20von%20Verkaufsdaten.md#a11-rohdaten-sichern-und-datenprobleme-markieren)
    - [A1.2 Erste Normalform herstellen](01%20Normalisierung%20von%20Verkaufsdaten.md#a12-erste-normalform-herstellen)
    - [A1.3 Zweite Normalform entwickeln](01%20Normalisierung%20von%20Verkaufsdaten.md#a13-zweite-normalform-entwickeln)
    - [A1.4 Dritte Normalform entwickeln](01%20Normalisierung%20von%20Verkaufsdaten.md#a14-dritte-normalform-entwickeln)
    - [A1.5 Normalformen prüfen und vergleichen](01%20Normalisierung%20von%20Verkaufsdaten.md#a15-normalformen-prüfen-und-vergleichen)
2. [ER-Modell und EER-Modell](02%20ER-Modell%20und%20EER-Modell.md)
    - [A2.1 Entitäten, Attribute und Schlüssel ableiten](02%20ER-Modell%20und%20EER-Modell.md#a21-entitäten-attribute-und-schlüssel-ableiten)
    - [A2.2 Beziehungen und Kardinalitäten bestimmen](02%20ER-Modell%20und%20EER-Modell.md#a22-beziehungen-und-kardinalitäten-bestimmen)
    - [A2.3 ER-Modell in Chen-Notation zeichnen](02%20ER-Modell%20und%20EER-Modell.md#a23-er-modell-in-chen-notation-zeichnen)
    - [A2.4 EER-Modell erstellen und erläutern](02%20ER-Modell%20und%20EER-Modell.md#a24-eer-modell-erstellen-und-erläutern)
    - [A2.5 Relationales Modell ableiten und vergleichen](02%20ER-Modell%20und%20EER-Modell.md#a25-relationales-modell-ableiten-und-vergleichen)
3. [Server aufsetzen](03%20Server%20aufsetzen.md)
    - [A3.1 Werkzeugentscheidung](03%20Server%20aufsetzen.md#a31-werkzeugentscheidung)
    - [A3.2 Server aufsetzen mit Docker Compose](03%20Server%20aufsetzen.md#a32-server-aufsetzen-mit-docker-compose)
    - [A3.3 Verbindung und Version prüfen](03%20Server%20aufsetzen.md#a33-verbindung-und-version-prüfen)
    - [A3.4 Start und Stopp testen](03%20Server%20aufsetzen.md#a34-start-und-stopp-testen)
4. [Datenbank erstellen](04%20Datenbank%20erstellen.md)
    - [A4.1.1 Befehlsgruppen und Anweisungsaufbau](04%20Datenbank%20erstellen.md#a411-befehlsgruppen-und-anweisungsaufbau)
    - [A4.1.2 Datenbank im SQL-Skript definieren](04%20Datenbank%20erstellen.md#a412-datenbank-im-sql-skript-definieren)
    - [A4.1.3 Datenbank anlegen und prüfen](04%20Datenbank%20erstellen.md#a413-datenbank-anlegen-und-prüfen)
5. [Tabellen erstellen](05%20Tabellen%20erstellen.md)
    - [A4.1.2 Tabellen im SQL-Skript definieren](05%20Tabellen%20erstellen.md#a412-tabellen-im-sql-skript-definieren)
    - [A4.1.3 Tabellen anlegen und Struktur prüfen](05%20Tabellen%20erstellen.md#a413-tabellen-anlegen-und-struktur-prüfen)
6. [Tabellen verknüpfen](06%20Tabellen%20verknüpfen.md)
    - [A4.1.4 Beziehungen und Regeln festlegen](06%20Tabellen%20verknüpfen.md#a414-beziehungen-und-regeln-festlegen)
    - [A4.1.4 Fremdschlüssel anlegen und prüfen](06%20Tabellen%20verknüpfen.md#a414-fremdschlüssel-anlegen-und-prüfen)
7. [Tabellen mit Daten füllen](07%20Tabellen%20mit%20Daten%20füllen.md)
    - [A4.2.1 Testdaten planen und einfügen](07%20Tabellen%20mit%20Daten%20füllen.md#a421-testdaten-planen-und-einfügen)
    - [A4.2.1 Ergebnis kontrollieren](07%20Tabellen%20mit%20Daten%20füllen.md#a421-ergebnis-kontrollieren)
8. [Daten abfragen, ändern und Fehler analysieren](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md)
    - [A4.2.2 Daten mit SELECT gezielt auswählen](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md#a422-daten-mit-select-gezielt-auswählen)
    - [A4.2.3 Daten kontrolliert ändern und löschen](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md#a423-daten-kontrolliert-ändern-und-löschen)
    - [A4.2.4 Fehler analysieren und SQL verbessern](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md#a424-fehler-analysieren-und-sql-verbessern)
9. [Strukturen mit ALTER TABLE verändern](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md)
    - [A4.1.4 Fremdschlüssel nachträglich mit ALTER TABLE](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#a414-fremdschlüssel-nachträglich-mit-alter-table)
    - [Z4.1 Spalte hinzufügen](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-hinzufügen)
    - [Z4.1 Spalte ändern und umbenennen](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-ändern-und-umbenennen)
    - [Z4.1 Spalte mit Standardwert](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-spalte-mit-standardwert)
    - [Z4.1 Regel und Index ergänzen](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-regel-und-index-ergänzen)
    - [Z4.1 Änderungen zurückbauen](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md#z41-änderungen-zurückbauen)
10. [Nutzer anlegen und berechtigen](10%20Nutzer%20anlegen%20und%20berechtigen.md)
    - [A5.1 Rechte planen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a51-rechte-planen)
    - [A5.2 Benutzerkonten anlegen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a52-benutzerkonten-anlegen)
    - [A5.3 Rechte vergeben und anzeigen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a53-rechte-vergeben-und-anzeigen)
    - [A5.4 Berechtigungen praktisch testen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a54-berechtigungen-praktisch-testen)
    - [A5.5 Speicherorte der Rechte untersuchen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a55-speicherorte-der-rechte-untersuchen)
    - [A5.6 Rechte entziehen und Umgebung aufräumen](10%20Nutzer%20anlegen%20und%20berechtigen.md#a56-rechte-entziehen-und-umgebung-aufräumen)
11. [Herausforderungen und Reflexion](11%20Herausforderungen%20und%20Reflexion.md)
    - [Herausforderungen und Lösungen](11%20Herausforderungen%20und%20Reflexion.md#herausforderungen-und-lösungen)
    - [Was wir gelernt haben](11%20Herausforderungen%20und%20Reflexion.md#was-wir-gelernt-haben)
12. [SQL-Dateien einer anderen Gruppe prüfen](12%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md)
    - [A4.2.5 Prüfprotokoll zu den Skripten der Gruppe von Nils](12%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md#a425-prüfprotokoll-zu-den-skripten-der-gruppe-von-nils)

## Dateien

Die vollständigen Skripte (mit allen Kommentaren) liegen im Ordner `sql/`:

| Datei | Inhalt | Kapitel |
| --- | --- | --- |
| [docker-compose.yml](sql/docker-compose.yml) | Server mit Image, Zeichensatz, Port und Volume | [3](03%20Server%20aufsetzen.md) |
| [01_struktur.sql](sql/01_struktur.sql) | Datenbank und sechs Tabellen | [4](04%20Datenbank%20erstellen.md), [5](05%20Tabellen%20erstellen.md) |
| [02_integritaet.sql](sql/02_integritaet.sql) | fünf Fremdschlüssel mit ON UPDATE und ON DELETE | [6](06%20Tabellen%20verknüpfen.md), [9](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md) |
| [03_testdaten.sql](sql/03_testdaten.sql) | Stammdaten, Beispieldaten und fünf Testartikel | [7](07%20Tabellen%20mit%20Daten%20füllen.md), [8](08%20Daten%20abfragen,%20ändern%20und%20Fehler%20analysieren.md) |
| [04_alter.sql](sql/04_alter.sql) | Zusatzaufgabe Z4.1 mit Zurückbauen | [9](09%20Strukturen%20mit%20ALTER%20TABLE%20verändern.md) |
| [05_variante_3nf.sql](sql/05_variante_3nf.sql) | Strenge 3NF-Variante mit Tabelle Ort (eigene Testdatenbank, nicht Teil von `lf8`) | [1](01%20Normalisierung%20von%20Verkaufsdaten.md) |

Die geprüften Skripte der Gruppe von Nils (T-SQL für Microsoft SQL Server) liegen unverändert in [sql_andere_gruppe/](sql_andere_gruppe/), das Prüfprotokoll steht in [Kapitel 12](12%20SQL-Dateien%20einer%20anderen%20Gruppe%20prüfen.md).

