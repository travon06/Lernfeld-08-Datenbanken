USE dbverkauf;
GO

SET IDENTITY_INSERT ort ON;
INSERT INTO ort (ort_id, plz, ortsname, land)
VALUES (1, N'59823', N'Arnsberg',       N'Deutschland'),
       (2, N'89176', N'Augsburg',       N'Deutschland'),
       (3, N'12234', N'Berlin',         N'Deutschland'),
       (4, N'2150',  N'Espoo',          N'Finnland'),
       (5, N'30100', N'Forssa',         N'Finnland'),
       (6, N'1315',  N'Almere',         N'Niederlande'),
       (7, N'4600',  N'Bergen op Zoom', N'Niederlande'),
       (8, N'9020',  N'Klagenfurt',     N'Österreich');
SET IDENTITY_INSERT ort OFF;
GO

SET IDENTITY_INSERT hersteller ON;
INSERT INTO hersteller (hersteller_id, name, land)
VALUES (1, N'Logitech',        N'Schweiz'),
       (2, N'Hewlett Packard', N'USA'),
       (3, N'Sony',            N'Japan'),
       (4, N'Maxtor',          N'USA'),
       (5, N'Medion',          N'Deutschland');
SET IDENTITY_INSERT hersteller OFF;
GO

SET IDENTITY_INSERT verkaeufer ON;
INSERT INTO verkaeufer (verkaeufer_id, vorname, nachname, abteilung)
VALUES (1, N'Lars',   N'Kramer',   N'Deutschland'),
       (2, N'Sabine', N'Hellberg', N'Deutschland'),
       (3, N'Alwin',  N'Sommer',   N'Finnland'),
       (4, N'Sabine', N'Kaufhold', N'Niederlande'),
       (5, N'Peter',  N'Michel',   N'Niederlande'),
       (6, N'Alois',  N'Pranzner', N'Österreich'),
       (7, N'Martin', N'Lesser',   N'Österreich');
SET IDENTITY_INSERT verkaeufer OFF;
GO

SET IDENTITY_INSERT kunde ON;
INSERT INTO kunde (kunden_id, vorname, nachname, geburtsdatum, strasse, hausnr, ort_id)
VALUES (1, N'Ulrich', N'Blotzek',    '1960-10-05', N'Großkopf',        N'4',   1),
       (2, N'Peter',  N'Schatter',   '1980-01-01', N'Försterstrasse',  N'56',  2),
       (3, N'Albert', N'Wojack',     '1955-06-15', N'Westendstrasse',  N'92',  3),
       (4, N'Veera',  N'Virtanen',   '1992-12-30', N'Oyi Keilasatama', N'21',  4),
       (5, N'Ahvo',   N'Hämäläinen', '1977-04-23', N'Tapulikuja',      N'56',  5),
       (6, N'Fenna',  N'Huisman',    '1971-08-17', N'Spoordreef',      N'87',  6),
       (7, N'Lieke',  N'Prins',      '1987-05-08', N'Noordgeest',      N'21',  7),
       (8, N'Paula',  N'David',      '1970-01-21', N'Murielstrasse',   N'47',  8),
       (9, N'Joseph', N'Hardiff',    '1962-08-09', N'Bahnhofstrasse',  N'139', 8);
SET IDENTITY_INSERT kunde OFF;
GO

SET IDENTITY_INSERT artikel ON;
INSERT INTO artikel (artikel_id, bezeichnung, einzelpreis, hersteller_id)
VALUES (101, N'Tastatur',              20.00, 1),
       (102, N'Maus',                  10.00, 1),
       (103, N'Drucker',              300.00, 2),
       (104, N'Monitor',              500.00, 3),
       (105, N'Festplatte',           400.00, 4),
       (106, N'Notebook',            2500.00, 5),
       (107, N'Testartikel USB-Stick',  15.90, 1),
       (108, N'Testartikel Webcam',     49.90, 1);
SET IDENTITY_INSERT artikel OFF;
GO

SET IDENTITY_INSERT verkauf ON;
INSERT INTO verkauf (verkaufs_id, kunden_id, verkaeufer_id)
VALUES (1, 1, 1),
       (2, 2, 2),
       (3, 3, 1),
       (4, 4, 3),
       (5, 5, 3),
       (6, 6, 4),
       (7, 7, 5),
       (8, 8, 6),
       (9, 9, 7);
SET IDENTITY_INSERT verkauf OFF;
GO

INSERT INTO verkaufsposition (verkaufs_id, pos_nr, artikel_id, anzahl)
VALUES (1, 1, 101, 1),
       (2, 1, 102, 3),
       (3, 1, 103, 1),
       (4, 1, 102, 2),
       (5, 1, 104, 2),
       (6, 1, 105, 2),
       (6, 2, 101, 1),
       (7, 1, 106, 1),
       (8, 1, 104, 5),
       (9, 1, 102, 2),
       (9, 2, 101, 2);
GO
