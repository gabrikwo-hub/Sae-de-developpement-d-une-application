-- Insert volunteers with correct table name
INSERT INTO bénévoles (Nom, Prenom, Email, NumeroTelephone, Adresse, DateArrivee) 
VALUES ('Dupont', 'Marie', 'marie.dupont@adepa.fr', 601020304, '12 Rue de la Republique, Lyon', '2023-01-15');

INSERT INTO bénévoles (Nom, Prenom, Email, NumeroTelephone, Adresse, DateArrivee) 
VALUES ('Martin', 'Luc', 'luc.martin@adepa.fr', 605060708, '45 Avenue des Champs, Paris', '2023-03-20');

-- Insert interests
INSERT INTO centres_d_interêt (LibelleInterêt) VALUES
('Aide juridique'),
('Soutien psychologique'),
('Pair-aidance');

-- Check the IDs
SELECT IdBenevole, Nom, Prenom FROM bénévoles;