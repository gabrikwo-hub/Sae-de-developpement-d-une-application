-- Run after create.sql and Login.sql 
-- If you run it again, run all the functions files again right after.
-- Adds what the APIs need and your tables don't have yet.
ALTER TABLE atelier     ADD COLUMN IF NOT EXISTS statut VARCHAR(20) NOT NULL DEFAULT 'Prévu';
ALTER TABLE atelier     ADD COLUMN IF NOT EXISTS nbminbenevoles INT NOT NULL DEFAULT 1;
ALTER TABLE evenement   ADD COLUMN IF NOT EXISTS statut VARCHAR(20) NOT NULL DEFAULT 'Prévu';
ALTER TABLE inscription ADD COLUMN IF NOT EXISTS idinscription SERIAL UNIQUE;

DROP TABLE IF EXISTS disponibilite, inscription_formation, session_formation, possede, competence CASCADE;

CREATE TABLE IF NOT EXISTS disponibilite(
    idatelier  INT REFERENCES atelier(idatelier),
    idbenevole INT REFERENCES bénévoles(idbenevole),
    disponible BOOLEAN NOT NULL,
    PRIMARY KEY(idatelier, idbenevole)
);

CREATE TABLE IF NOT EXISTS session_formation(
    idsession   SERIAL PRIMARY KEY,
    idformation INT NOT NULL REFERENCES formation(idformation),
    datesession DATE NOT NULL,
    lieu        TEXT NOT NULL,
    capacite    INT NOT NULL CHECK (capacite > 0)
);

CREATE TABLE IF NOT EXISTS inscription_formation(
    idsession  INT REFERENCES session_formation(idsession),
    idbenevole INT REFERENCES bénévoles(idbenevole),
    PRIMARY KEY(idsession, idbenevole)
);

CREATE TABLE IF NOT EXISTS competence(
    idcompetence      SERIAL PRIMARY KEY,
    libellecompetence VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS possede(
    idbenevole   INT REFERENCES bénévoles(idbenevole),
    idcompetence INT REFERENCES competence(idcompetence),
    PRIMARY KEY(idbenevole, idcompetence)
);
