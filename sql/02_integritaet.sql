-- 02_integritaet.sql
-- Lernfeld 8, Thementag 1, Aufgabenpaket 4 (A4.1.4): Fremdschluessel und Integritaetsregeln
-- Voraussetzung: 01_struktur.sql wurde ausgefuehrt.
USE lf8;

-- Hersteller 1:n Artikel
-- ON UPDATE CASCADE: Aendert sich eine manufacturer_id, ziehen die Artikel mit.
-- ON DELETE RESTRICT: Ein Hersteller mit Artikeln darf nicht geloescht werden (Artikel bleiben erhalten).
ALTER TABLE Artikel
    ADD CONSTRAINT fk_artikel_hersteller
    FOREIGN KEY (manufacturer_id)
    REFERENCES Hersteller (manufacturer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

-- Kunde 1:n Verkauf
-- RESTRICT beim Loeschen: Ein Kunde mit Verkaeufen darf nicht verschwinden, die Verkaeufe sind Belege.
ALTER TABLE Verkauf
    ADD CONSTRAINT fk_verkauf_kunde
    FOREIGN KEY (customer_id)
    REFERENCES Kunde (customer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

-- Verkaeufer 1:n Verkauf
-- RESTRICT beim Loeschen: Ein Verkaeufer mit Verkaeufen bleibt erhalten.
ALTER TABLE Verkauf
    ADD CONSTRAINT fk_verkauf_verkaeufer
    FOREIGN KEY (salesperson_id)
    REFERENCES Verkaeufer (salesperson_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

-- Verkauf 1:n Position (identifizierende Beziehung der schwachen Entitaet)
-- ON DELETE CASCADE: Eine Position gibt es nur als Teil ihres Verkaufs. Wird der Verkauf geloescht,
-- gehen seine Positionen mit (Existenzabhaengigkeit aus dem EER-Modell).
ALTER TABLE Position
    ADD CONSTRAINT fk_position_verkauf
    FOREIGN KEY (sale_id)
    REFERENCES Verkauf (sale_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE;

-- Artikel 1:n Position
-- RESTRICT beim Loeschen: Ein Artikel, der in Verkaeufen vorkommt, darf nicht geloescht werden,
-- sonst wuerden Positionen ins Leere zeigen (und CASCADE wuerde Verkaufsdaten vernichten).
ALTER TABLE Position
    ADD CONSTRAINT fk_position_artikel
    FOREIGN KEY (article_id)
    REFERENCES Artikel (article_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;
