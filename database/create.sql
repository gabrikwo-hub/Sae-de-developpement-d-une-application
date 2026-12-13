DROP TABLE IF EXISTS necessite CASCADE;
DROP TABLE IF EXISTS neccesite CASCADE;
DROP TABLE IF EXISTS a_besoin_de CASCADE;
DROP TABLE IF EXISTS inscription CASCADE;
DROP TABLE IF EXISTS necessité CASCADE;
DROP TABLE IF EXISTS est_interessé CASCADE;
DROP TABLE IF EXISTS formé CASCADE;
DROP TABLE IF EXISTS animateur CASCADE;
DROP TABLE IF EXISTS participe CASCADE;
DROP TABLE IF EXISTS accueil CASCADE;
DROP TABLE IF EXISTS atelier CASCADE;
DROP TABLE IF EXISTS Materiel CASCADE;
DROP TABLE IF EXISTS participant CASCADE;
DROP TABLE IF EXISTS Evenement CASCADE;
DROP TABLE IF EXISTS Sujet CASCADE;
DROP TABLE IF EXISTS "Centres_d_interêt" CASCADE;
DROP TABLE IF EXISTS Formation CASCADE;
DROP TABLE IF EXISTS "Bénévoles" CASCADE;

CREATE TABLE Bénévoles(
                          IdBenevole SERIAL,
                          Nom VARCHAR(50) NOT NULL,
                          Adresse VARCHAR(50) NOT NULL,
                          NumeroTelephone BIGINT NOT NULL,
                          Email VARCHAR(50) NOT NULL,
                          Prenom VARCHAR(50) NOT NULL,
                          DateArrivee DATE NOT NULL,
                          PRIMARY KEY(IdBenevole)
);

CREATE TABLE Formation(
                          IdFormation SERIAL,
                          LibelleFormation VARCHAR(50) NOT NULL,
                          PRIMARY KEY(IdFormation)
);

CREATE TABLE Centres_d_interêt(
                                  IdInteret SERIAL,
                                  LibelleInterêt VARCHAR(50) NOT NULL,
                                  PRIMARY KEY(IdInteret)
);

CREATE TABLE Sujet(
                      IdSujet SERIAL,
                      LibelleSujet VARCHAR(50) NOT NULL,
                      PRIMARY KEY(IdSujet)
);

CREATE TABLE Evenement(
                          IdEvenement SERIAL,
                          LibelleEvenement VARCHAR(50) NOT NULL,
                          DateEvenement DATE NOT NULL,
                          lieu TEXT NOT NULL,
                          Capacite INT NOT NULL,
                          NbMinBenevoles INT NOT NULL,
                          PRIMARY KEY(IdEvenement)
);

CREATE TABLE participant(
                            IdParticipant SERIAL,
                            NomParticipant VARCHAR(50) NOT NULL,
                            PrenomParticiapant VARCHAR(50) NOT NULL,
                            EmailParticipant VARCHAR(50) NOT NULL,
                            PRIMARY KEY(IdParticipant)
);

CREATE TABLE Materiel(
                         IdMat SERIAL,
                         LibelleMat VARCHAR(50) NOT NULL,
                         PRIMARY KEY(IdMat)
);

CREATE TABLE atelier(
                        IdAtelier SERIAL,
                        Intitule VARCHAR(50) NOT NULL,
                        DateAtelier DATE NOT NULL,
                        Horaire TIME NOT NULL,
                        Description VARCHAR(50) NOT NULL,
                        Capacite INT NOT NULL,
                        lieu TEXT NOT NULL,
                        IdSujet INT NOT NULL,
                        PRIMARY KEY(IdAtelier),
                        FOREIGN KEY(IdSujet) REFERENCES Sujet(IdSujet)
);

CREATE TABLE accueil(
                        IdAtelier INT,
                        IdBenevole INT,
                        PRIMARY KEY(IdAtelier, IdBenevole),
                        FOREIGN KEY(IdAtelier) REFERENCES atelier(IdAtelier),
                        FOREIGN KEY(IdBenevole) REFERENCES Bénévoles(IdBenevole)
);

CREATE TABLE participe(
                          IdBenevole INT,
                          IdEvenement INT,
                          PRIMARY KEY(IdBenevole, IdEvenement),
                          FOREIGN KEY(IdBenevole) REFERENCES Bénévoles(IdBenevole),
                          FOREIGN KEY(IdEvenement) REFERENCES Evenement(IdEvenement)
);

CREATE TABLE animateur(
                          IdAtelier INT,
                          IdBenevole INT,
                          PRIMARY KEY(IdAtelier, IdBenevole),
                          FOREIGN KEY(IdAtelier) REFERENCES atelier(IdAtelier),
                          FOREIGN KEY(IdBenevole) REFERENCES Bénévoles(IdBenevole)
);

CREATE TABLE formé(
                      IdBenevole INT,
                      IdFormation INT,
                      dateFormation DATE,
                      DateRenouvellement DATE,
                      abscence boolean,
                      évaluation DECIMAL(4,2),
                      validation VARCHAR(50),
                      PRIMARY KEY(IdBenevole, IdFormation),
                      FOREIGN KEY(IdBenevole) REFERENCES Bénévoles(IdBenevole),
                      FOREIGN KEY(IdFormation) REFERENCES Formation(IdFormation)
);

CREATE TABLE est_interessé(
                              IdBenevole INT,
                              IdInteret INT,
                              PRIMARY KEY(IdBenevole, IdInteret),
                              FOREIGN KEY(IdBenevole) REFERENCES Bénévoles(IdBenevole),
                              FOREIGN KEY(IdInteret) REFERENCES Centres_d_interêt(IdInteret)
);

CREATE TABLE necessité(
                          IdAtelier INT,
                          IdMat INT,
                          PRIMARY KEY(IdAtelier, IdMat),
                          FOREIGN KEY(IdAtelier) REFERENCES atelier(IdAtelier),
                          FOREIGN KEY(IdMat) REFERENCES Materiel(IdMat)
);

CREATE TABLE inscription(
                            IdAtelier INT,
                            IdParticipant INT,
                            statusIns VARCHAR(50),
                            DateIns VARCHAR(50),
                            PRIMARY KEY(IdAtelier, IdParticipant),
                            FOREIGN KEY(IdAtelier) REFERENCES atelier(IdAtelier),
                            FOREIGN KEY(IdParticipant) REFERENCES participant(IdParticipant)
);

CREATE TABLE a_besoin_de(
                            IdAtelier INT,
                            IdFormation INT,
                            PRIMARY KEY(IdAtelier, IdFormation),
                            FOREIGN KEY(IdAtelier) REFERENCES atelier(IdAtelier),
                            FOREIGN KEY(IdFormation) REFERENCES Formation(IdFormation)
);

CREATE TABLE neccesite(
                          IdFormation INT,
                          IdEvenement INT,
                          PRIMARY KEY(IdFormation, IdEvenement),
                          FOREIGN KEY(IdFormation) REFERENCES Formation(IdFormation),
                          FOREIGN KEY(IdEvenement) REFERENCES Evenement(IdEvenement)
);
