USE dbverkauf;
GO

ALTER TABLE kunde
    ADD CONSTRAINT fk_kunde_ort
    FOREIGN KEY (ort_id)
    REFERENCES ort (ort_id)
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
GO

ALTER TABLE artikel
    ADD CONSTRAINT fk_artikel_hersteller
    FOREIGN KEY (hersteller_id)
    REFERENCES hersteller (hersteller_id)
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
GO

ALTER TABLE verkauf
    ADD CONSTRAINT fk_verkauf_kunde
    FOREIGN KEY (kunden_id)
    REFERENCES kunde (kunden_id)
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
GO

ALTER TABLE verkauf
    ADD CONSTRAINT fk_verkauf_verkaeufer
    FOREIGN KEY (verkaeufer_id)
    REFERENCES verkaeufer (verkaeufer_id)
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
GO

ALTER TABLE verkaufsposition
    ADD CONSTRAINT fk_verkaufsposition_verkauf
    FOREIGN KEY (verkaufs_id)
    REFERENCES verkauf (verkaufs_id)
    ON UPDATE NO ACTION
    ON DELETE CASCADE;
GO

ALTER TABLE verkaufsposition
    ADD CONSTRAINT fk_verkaufsposition_artikel
    FOREIGN KEY (artikel_id)
    REFERENCES artikel (artikel_id)
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
GO

CREATE INDEX ix_kunde_ort_id               ON kunde (ort_id);
CREATE INDEX ix_artikel_hersteller_id      ON artikel (hersteller_id);
CREATE INDEX ix_verkauf_kunden_id          ON verkauf (kunden_id);
CREATE INDEX ix_verkauf_verkaeufer_id      ON verkauf (verkaeufer_id);
CREATE INDEX ix_verkaufsposition_artikel_id ON verkaufsposition (artikel_id);
GO
