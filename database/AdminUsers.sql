DROP TABLE IF EXISTS tresorier CASCADE;
DROP TABLE IF EXISTS investisseur CASCADE;
DROP TABLE IF EXISTS administrateur CASCADE;

CREATE TABLE Tresorier(
                          IdTresorier SERIAL,
                          Nom VARCHAR(50) NOT NULL,
                          Adresse VARCHAR(50) NOT NULL,
                          NumeroTelephone BIGINT NOT NULL,
                          Email VARCHAR(50) NOT NULL,
                          Prenom VARCHAR(50) NOT NULL,
                          DateArrivee DATE NOT NULL,
                          PRIMARY KEY(IdTresorier)
);

CREATE TABLE Investisseur(
                          IdInvestisseur SERIAL,
                          Nom VARCHAR(50) NOT NULL,
                          Adresse VARCHAR(50) NOT NULL,
                          NumeroTelephone BIGINT NOT NULL,
                          Email VARCHAR(50) NOT NULL,
                          Prenom VARCHAR(50) NOT NULL,
                          DateArrivee DATE NOT NULL,
                          PRIMARY KEY(IdInvestisseur)
);

CREATE TABLE Administrateur(
                      IdAdministrateur SERIAL,
                      Nom VARCHAR(50) NOT NULL,
                      Adresse VARCHAR(50) NOT NULL,
                      NumeroTelephone BIGINT NOT NULL,
                      Email VARCHAR(50) NOT NULL,
                      Prenom VARCHAR(50) NOT NULL,
                      DateArrivee DATE NOT NULL,
                      PRIMARY KEY(IdAdministrateur)
);