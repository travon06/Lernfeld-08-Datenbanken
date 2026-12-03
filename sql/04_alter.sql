-- 04_alter.sql
-- Lernfeld 8, Thementag 1, Aufgabenpaket 4 (Zusatz Z4.1): Tabellenstruktur mit ALTER TABLE aendern
-- Voraussetzung: 01_struktur.sql, 02_integritaet.sql und 03_testdaten.sql wurden ausgefuehrt.
-- Das Skript zeigt vier typische Strukturaenderungen (Spalte hinzufuegen, Spalte aendern, Regel und Index ergaenzen)
-- und baut danach alles wieder zurueck. Am Ende ist die Struktur identisch mit dem Stand nach 01 und 02,
-- dadurch bleiben die Pruefungen aus den uebrigen Aufgaben gueltig. Das Skript kann beliebig oft laufen.
USE lf8;

-- 1. Spalte hinzufuegen: E-Mail-Adresse beim Kunden, optional (NULL erlaubt), direkt hinter street
ALTER TABLE Kunde ADD COLUMN email VARCHAR(100) NULL AFTER street;
DESCRIBE Kunde;

-- 2. Spalte aendern: Laenge erweitern und Umbenennen in zwei getrennten Schritten
--    MODIFY aendert Datentyp und Eigenschaften einer Spalte, RENAME COLUMN nur den Namen.
ALTER TABLE Kunde MODIFY COLUMN email VARCHAR(150) NULL;
ALTER TABLE Kunde RENAME COLUMN email TO mail;
SHOW COLUMNS FROM Kunde LIKE 'mail';

-- 3. Spalte mit Standardwert: bestehende Zeilen bekommen den Standardwert automatisch
ALTER TABLE Artikel ADD COLUMN stock INT NOT NULL DEFAULT 0;
SELECT article_id, article, stock FROM Artikel WHERE article_id <= 3;

-- 4. Regel ergaenzen: Preise muessen groesser als 0 sein, dazu ein Index auf die Bezeichnung
ALTER TABLE Artikel ADD CONSTRAINT chk_artikel_preis CHECK (unit_price > 0);
ALTER TABLE Artikel ADD INDEX idx_artikel_bezeichnung (article);
SHOW CREATE TABLE Artikel;

-- Test der Regel (liefert ERROR 3819, deshalb im Skript auskommentiert):
-- INSERT INTO Artikel (manufacturer_id, article, unit_price) VALUES (1, 'Fehlpreis', -5.00);

-- 5. Zurueckbauen: Reihenfolge egal, jede Aenderung einzeln rueckgaengig machen.
--    DROP COLUMN loescht die Spalte samt Inhalt, das ist nicht umkehrbar.
ALTER TABLE Artikel DROP CHECK chk_artikel_preis;
ALTER TABLE Artikel DROP INDEX idx_artikel_bezeichnung;
ALTER TABLE Artikel DROP COLUMN stock;
ALTER TABLE Kunde DROP COLUMN mail;
SHOW CREATE TABLE Artikel;
