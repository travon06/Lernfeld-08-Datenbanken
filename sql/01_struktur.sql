-- 01_struktur.sql
-- Lernfeld 8, Thementag 1, Aufgabenpaket 4 (A4.1.2): Datenbank und Tabellen der Verkaufsdaten
-- Basis: relationales Tabellenschema aus Paket 2 (A2.5), 3NF aus Paket 1 (A1.4)
-- Ausgefuehrt gegen den Container lf8-mysql (MySQL 8.4), Zugang siehe docker-compose.yml
-- Hinweis: Auf Linux sind Tabellennamen case-sensitive (lower_case_table_names = 0).
--          Die Namen unten muessen deshalb exakt so geschrieben werden (Kunde, nicht kunde).

-- Die Datenbank lf8 legt der Container beim ersten Start selbst an (MYSQL_DATABASE).
-- IF NOT EXISTS verhindert einen Fehler, ohne etwas zu ueberschreiben.
-- Die Kollation steht ausdruecklich da, damit sie zur Servervorgabe utf8mb4_unicode_ci passt.
CREATE DATABASE IF NOT EXISTS lf8
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE lf8;

-- Reihenfolge: erst die Tabellen, auf die andere verweisen, dann die abhaengigen.
-- Kunde, Verkaeufer, Hersteller -> Artikel, Verkauf -> Position

-- Kunde: Stammdaten, jeder Kunde genau einmal
CREATE TABLE Kunde (
    customer_id INT          NOT NULL AUTO_INCREMENT,
    surname     VARCHAR(50)  NOT NULL,
    name        VARCHAR(50)  NOT NULL,
    birthdate   DATE         NOT NULL,   -- DATE statt Text, damit Vergleiche und Sortierung stimmen
    plz         VARCHAR(10),             -- Text: fuehrende Nullen bleiben moeglich; NULL erlaubt, weil in den Rohdaten teils unvollstaendig
    city        VARCHAR(80)  NOT NULL,
    street      VARCHAR(100),            -- Strasse mit Hausnummer
    country     VARCHAR(50)  NOT NULL,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Verkaeufer: Stammdaten
CREATE TABLE Verkaeufer (
    salesperson_id INT         NOT NULL AUTO_INCREMENT,
    surname        VARCHAR(50) NOT NULL,
    name           VARCHAR(50) NOT NULL,
    country        VARCHAR(50) NOT NULL,
    PRIMARY KEY (salesperson_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Hersteller: Stammdaten mit Land
CREATE TABLE Hersteller (
    manufacturer_id INT          NOT NULL AUTO_INCREMENT,
    name            VARCHAR(100) NOT NULL,
    country         VARCHAR(50)  NOT NULL,
    PRIMARY KEY (manufacturer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Artikel: spaeterer Fremdschluessel manufacturer_id -> Hersteller (fk_artikel_hersteller in 02_integritaet.sql)
CREATE TABLE Artikel (
    article_id      INT           NOT NULL AUTO_INCREMENT,
    manufacturer_id INT           NOT NULL,
    article         VARCHAR(100)  NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,   -- Geld: DECIMAL ist exakt, FLOAT/DOUBLE wuerden runden
    PRIMARY KEY (article_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Verkauf: spaetere Fremdschluessel customer_id -> Kunde (fk_verkauf_kunde),
--          salesperson_id -> Verkaeufer (fk_verkauf_verkaeufer)
CREATE TABLE Verkauf (
    sale_id        INT           NOT NULL AUTO_INCREMENT,
    customer_id    INT           NOT NULL,
    salesperson_id INT           NOT NULL,
    total_price    DECIMAL(10,2) NOT NULL,    -- bewusste Redundanz aus der 3NF (Summe aus Menge mal Preis)
    PRIMARY KEY (sale_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Position: schwache Entitaet, zusammengesetzter Primaerschluessel (sale_id, position_no).
--           position_no zaehlt pro Verkauf ab 1 und ist deshalb kein AUTO_INCREMENT.
--           spaetere Fremdschluessel: sale_id -> Verkauf (fk_position_verkauf),
--                                     article_id -> Artikel (fk_position_artikel)
CREATE TABLE Position (
    sale_id     INT NOT NULL,
    position_no INT NOT NULL,
    article_id  INT NOT NULL,
    qty         INT NOT NULL,                 -- Menge, ganze Zahl
    PRIMARY KEY (sale_id, position_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
