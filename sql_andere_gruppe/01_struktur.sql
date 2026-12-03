CREATE DATABASE dbverkauf
    COLLATE Latin1_General_100_CI_AS_SC;
GO

USE dbverkauf;
GO

CREATE TABLE ort (
    ort_id    INT IDENTITY(1,1) NOT NULL,
    plz       NVARCHAR(10)      NOT NULL,

    ortsname  NVARCHAR(60)      NOT NULL,
    land      NVARCHAR(40)      NOT NULL,
    CONSTRAINT pk_ort PRIMARY KEY (ort_id),

    CONSTRAINT uq_ort_plz_land UNIQUE (plz, land)
);
GO

CREATE TABLE hersteller (
    hersteller_id  INT IDENTITY(1,1) NOT NULL,
    name           NVARCHAR(60)      NOT NULL,
    land           NVARCHAR(40)      NOT NULL,
    CONSTRAINT pk_hersteller PRIMARY KEY (hersteller_id),
    CONSTRAINT uq_hersteller_name UNIQUE (name)
);
GO

CREATE TABLE verkaeufer (
    verkaeufer_id  INT IDENTITY(1,1) NOT NULL,
    vorname        NVARCHAR(50)      NOT NULL,
    nachname       NVARCHAR(50)      NOT NULL,
    abteilung      NVARCHAR(40)      NOT NULL,
    CONSTRAINT pk_verkaeufer PRIMARY KEY (verkaeufer_id)

);
GO

CREATE TABLE kunde (
    kunden_id     INT IDENTITY(1,1) NOT NULL,
    vorname       NVARCHAR(50)      NOT NULL,
    nachname      NVARCHAR(50)      NOT NULL,
    geburtsdatum  DATE              NOT NULL,
    strasse       NVARCHAR(80)      NOT NULL,
    hausnr        NVARCHAR(10)      NOT NULL,
    ort_id        INT               NOT NULL,
    CONSTRAINT pk_kunde PRIMARY KEY (kunden_id)
);
GO

CREATE TABLE artikel (
    artikel_id     INT IDENTITY(1,1) NOT NULL,
    bezeichnung    NVARCHAR(100)     NOT NULL,
    einzelpreis    DECIMAL(10,2)     NOT NULL,
    hersteller_id  INT               NOT NULL,
    CONSTRAINT pk_artikel PRIMARY KEY (artikel_id),
    CONSTRAINT ck_artikel_einzelpreis CHECK (einzelpreis >= 0)
);
GO

CREATE TABLE verkauf (
    verkaufs_id    INT IDENTITY(1,1) NOT NULL,
    kunden_id      INT               NOT NULL,
    verkaeufer_id  INT               NOT NULL,
    CONSTRAINT pk_verkauf PRIMARY KEY (verkaufs_id)
);
GO

CREATE TABLE verkaufsposition (
    verkaufs_id  INT  NOT NULL,
    pos_nr       INT  NOT NULL,
    artikel_id   INT  NOT NULL,
    anzahl       INT  NOT NULL
        CONSTRAINT df_verkaufsposition_anzahl DEFAULT 1,
    CONSTRAINT pk_verkaufsposition PRIMARY KEY (verkaufs_id, pos_nr),
    CONSTRAINT ck_verkaufsposition_pos_nr CHECK (pos_nr >= 1),
    CONSTRAINT ck_verkaufsposition_anzahl CHECK (anzahl >= 1)
);
GO
