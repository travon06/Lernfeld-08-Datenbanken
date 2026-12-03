-- 03_testdaten.sql
-- Lernfeld 8, Thementag 1, Aufgabenpaket 4 (A4.2.1): Beispieldaten aus Paket 1 (A1.4) plus fuenf Testartikel
-- Voraussetzung: 01_struktur.sql und 02_integritaet.sql wurden ausgefuehrt, die Tabellen sind leer.
-- Reihenfolge: referenzierte Tabellen zuerst (Kunde, Verkaeufer, Hersteller -> Artikel, Verkauf -> Position).
USE lf8;

INSERT INTO Kunde (customer_id, surname, name, birthdate, plz, city, street, country) VALUES
    (1, 'Blotzek',    'Ulrich', '1960-10-05', '59823', 'Arnsberg',       'Großkopf 4',         'Deutschland'),
    (2, 'Schatter',   'Peter',  '1980-01-01', '89176', 'Augsburg',       'Försterstrasse 56',  'Deutschland'),
    (3, 'Wojack',     'Albert', '1955-06-15', '12234', 'Berlin',         'Westendstrasse 92',  'Deutschland'),
    (4, 'Virtanen',   'Veera',  '1992-12-30', '2150',  'Espoo',          'Oyi Keilasatama 21', 'Finnland'),
    (5, 'Hämäläinen', 'Ahvo',   '1977-04-23', '30100', 'Forssa',         'Tapulikuja 56',      'Finnland'),
    (6, 'Huisman',    'Fenna',  '1971-08-17', '1315',  'Almere',         'Spoordreef 87',      'Niederlande'),
    (7, 'Prins',      'Lieke',  '1987-05-08', '4600',  'Bergen op Zoom', 'Noordgeest 21',      'Niederlande'),
    (8, 'David',      'Paula',  '1970-01-21', '9020',  'Klagenfurt',     'Murielstrasse 47',   'Österreich'),
    (9, 'Hardiff',    'Joseph', '1962-08-09', '9020',  'Klagenfurt',     'Bahnhofstrasse 139', 'Österreich');

INSERT INTO Verkaeufer (salesperson_id, surname, name, country) VALUES
    (1, 'Kramer',   'Lars',   'Deutschland'),
    (2, 'Hellberg', 'Sabine', 'Deutschland'),
    (3, 'Sommer',   'Alwin',  'Finnland'),
    (4, 'Kaufhold', 'Sabine', 'Niederlande'),
    (5, 'Michel',   'Peter',  'Niederlande'),
    (6, 'Pranzner', 'Alois',  'Österreich'),
    (7, 'Lesser',   'Martin', 'Österreich');

INSERT INTO Hersteller (manufacturer_id, name, country) VALUES
    (1, 'Logitech',        'Schweiz'),
    (2, 'Hewlett Packard', 'USA'),
    (3, 'Sony',            'Japan'),
    (4, 'Maxtor',          'USA'),
    (5, 'Medion',          'Deutschland');

-- Artikel 1 bis 6 sind die Artikel aus Paket 1.
-- Artikel 101 bis 105 sind eigene Testartikel (erkennbar an Testbezeichnung und ID ab 101),
-- sie kommen in keinem Verkauf vor und duerfen deshalb in A4.2.3 geaendert und geloescht werden.
INSERT INTO Artikel (article_id, manufacturer_id, article, unit_price) VALUES
    (1,   1, 'Tastatur',      20.00),
    (2,   1, 'Maus',          10.00),
    (3,   2, 'Drucker',      300.00),
    (4,   3, 'Monitor',      500.00),
    (5,   4, 'Festplatte',   400.00),
    (6,   5, 'Notebook',    2500.00),
    (101, 5, 'Testartikel A',  19.90),
    (102, 5, 'Testartikel B',  24.50),
    (103, 1, 'Testartikel C',  49.00),
    (104, 2, 'Testartikel D', 129.99),
    (105, 3, 'Testartikel E',   5.00);

INSERT INTO Verkauf (sale_id, customer_id, salesperson_id, total_price) VALUES
    (1, 1, 1,   20.00),
    (2, 2, 2,   30.00),
    (3, 3, 1,  300.00),
    (4, 4, 3,   20.00),
    (5, 5, 3, 1000.00),
    (6, 6, 4,  820.00),
    (7, 7, 5, 2500.00),
    (8, 8, 6, 2500.00),
    (9, 9, 7,   60.00);

INSERT INTO Position (sale_id, position_no, article_id, qty) VALUES
    (1, 1, 1, 1),
    (2, 1, 2, 3),
    (3, 1, 3, 1),
    (4, 1, 2, 2),
    (5, 1, 4, 2),
    (6, 1, 5, 2),
    (6, 2, 1, 1),
    (7, 1, 6, 1),
    (8, 1, 4, 5),
    (9, 1, 2, 2),
    (9, 2, 1, 2);
