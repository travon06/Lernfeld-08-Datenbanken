-- Lernfeld 8, Zusatz zu A1.4: strenge 3NF-Variante mit eigener Tabelle Ort
-- Nicht Teil unserer Datenbank lf8, eigene Testdatenbank lf8_3nf.
-- Getestet am 03.12.2026 in einem Wegwerf-Container mit MySQL 8.4.11.
-- Die letzte Anweisung ist ein Gegentest und muss mit ERROR 1062 scheitern.

CREATE DATABASE lf8_3nf CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE lf8_3nf;
CREATE TABLE Ort (
    ort_id  INT         NOT NULL AUTO_INCREMENT,
    plz     VARCHAR(10) NOT NULL,
    city    VARCHAR(80) NOT NULL,
    country VARCHAR(50) NOT NULL,
    PRIMARY KEY (ort_id),
    CONSTRAINT uq_ort_plz_land UNIQUE (plz, country)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE Kunde (
    customer_id INT          NOT NULL AUTO_INCREMENT,
    surname     VARCHAR(50)  NOT NULL,
    name        VARCHAR(50)  NOT NULL,
    birthdate   DATE         NOT NULL,
    street      VARCHAR(100),
    ort_id      INT          NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_kunde_ort FOREIGN KEY (ort_id) REFERENCES Ort (ort_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO Ort (ort_id, plz, city, country) VALUES
 (1,'59823','Arnsberg','Deutschland'),(2,'89176','Augsburg','Deutschland'),(3,'12234','Berlin','Deutschland'),
 (4,'2150','Espoo','Finnland'),(5,'30100','Forssa','Finnland'),(6,'1315','Almere','Niederlande'),
 (7,'4600','Bergen op Zoom','Niederlande'),(8,'9020','Klagenfurt','Österreich');
INSERT INTO Kunde (customer_id, surname, name, birthdate, street, ort_id) VALUES
 (1,'Blotzek','Ulrich','1960-10-05','Großkopf 4',1),(2,'Schatter','Peter','1980-01-01','Försterstrasse 56',2),
 (3,'Wojack','Albert','1955-06-15','Westendstrasse 92',3),(4,'Virtanen','Veera','1992-12-30','Oyi Keilasatama 21',4),
 (5,'Hämäläinen','Ahvo','1977-04-23','Tapulikuja 56',5),(6,'Huisman','Fenna','1971-08-17','Spoordreef 87',6),
 (7,'Prins','Lieke','1987-05-08','Noordgeest 21',7),(8,'David','Paula','1970-01-21','Murielstrasse 47',8),
 (9,'Hardiff','Joseph','1962-08-09','Bahnhofstrasse 139',8);
SELECT k.customer_id, k.surname, o.plz, o.city, o.country FROM Kunde k JOIN Ort o ON o.ort_id = k.ort_id ORDER BY k.customer_id;
INSERT INTO Ort (plz, city, country) VALUES ('9020','Klagenfurt am Wörthersee','Österreich');
