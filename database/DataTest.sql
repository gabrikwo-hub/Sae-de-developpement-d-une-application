
-- ==========================================
-- 1. BENEVOLES
-- ==========================================

INSERT INTO Bénévoles
(Nom, Prenom, Adresse, NumeroTelephone, Email, DateArrivee)
VALUES
('Dupont', 'Thomas', '12 rue de Paris', 0612345678, 'thomas.dupont@test.fr', '2024-01-15'),
('Martin', 'Julie', '8 avenue Victor Hugo', 0623456789, 'julie.martin@test.fr', '2023-06-10'),
('Bernard', 'Lucas', '5 rue des Lilas', 0634567890, 'lucas.bernard@test.fr', '2024-03-20'),
('Petit', 'Emma', '3 place Centrale', 0645678901, 'emma.petit@test.fr', '2022-09-01'),
('Robert', 'Hugo', '15 rue du Moulin', 0656789012, 'hugo.robert@test.fr', '2025-02-12');

-- ==========================================
-- 2. FORMATIONS
-- ==========================================

INSERT INTO Formation (LibelleFormation)
VALUES
('Premiers secours'),
('Gestion de groupe'),
('Animation'),
('Sécurité événementielle');

-- ==========================================
-- 3. CENTRES D INTERET
-- ==========================================

INSERT INTO Centres_d_interêt (LibelleInterêt)
VALUES
('Sport'),
('Informatique'),
('Musique'),
('Environnement'),
('Arts créatifs');

-- ==========================================
-- 4. SUJETS
-- ==========================================

INSERT INTO Sujet (LibelleSujet)
VALUES
('Informatique'),
('Arts plastiques'),
('Sport'),
('Musique');

-- ==========================================
-- 5. EVENEMENTS
-- ==========================================

INSERT INTO Evenement
(LibelleEvenement, DateEvenement, lieu, Capacite, NbMinBenevoles, statut)
VALUES
('Festival associatif', '2027-05-15', 'Parc municipal', 200, 5, 'Prévu'),
('Journée sportive', '2027-06-10', 'Gymnase municipal', 100, 3, 'Prévu'),
('Concert solidaire', '2027-07-20', 'Salle des fêtes', 150, 4, 'Prévu');

-- ==========================================
-- 6. PARTICIPANTS
-- ==========================================

INSERT INTO participant
(NomParticipant, PrenomParticiapant, EmailParticipant)
VALUES
('Leroy', 'Alice', 'alice.leroy@test.fr'),
('Moreau', 'Paul', 'paul.moreau@test.fr'),
('Simon', 'Chloe', 'chloe.simon@test.fr'),
('Laurent', 'Nathan', 'nathan.laurent@test.fr');

-- ==========================================
-- 7. MATERIEL
-- ==========================================

INSERT INTO Materiel (LibelleMat)
VALUES
('Ordinateur portable'),
('Vidéoprojecteur'),
('Ballons'),
('Enceintes'),
('Tables pliantes');

-- ==========================================
-- 8. ATELIERS
-- ==========================================

INSERT INTO atelier
(Intitule, DateAtelier, Horaire, Description, Capacite, lieu, IdSujet, statut, nbminbenevoles)
VALUES
('Initiation au numérique', '2027-02-10', '14:00', 'Découverte informatique', 15, 'Salle A', 1, 'Prévu', 2),
('Peinture créative', '2027-02-12', '10:00', 'Atelier peinture', 12, 'Salle B', 2, 'Prévu', 2),
('Découverte du sport', '2027-02-15', '15:00', 'Activités sportives', 20, 'Gymnase', 3, 'Prévu', 3),
('Initiation musicale', '2027-02-18', '16:00', 'Découverte musique', 10, 'Salle C', 4, 'Prévu', 1);

-- ==========================================
-- 9. RELATIONS ATELIER / BENEVOLES
-- ==========================================

INSERT INTO animateur (IdAtelier, IdBenevole)
VALUES
(1, 1),
(1, 2),
(2, 4),
(3, 3),
(4, 5);

INSERT INTO accueil (IdAtelier, IdBenevole)
VALUES
(1, 3),
(2, 2),
(3, 4),
(4, 1);

INSERT INTO disponibilite (idatelier, idbenevole, disponible)
VALUES
(1, 1, TRUE),
(1, 2, TRUE),
(1, 3, FALSE),
(2, 2, TRUE),
(2, 4, TRUE),
(3, 3, TRUE),
(3, 4, FALSE),
(4, 1, TRUE),
(4, 5, TRUE);

-- ==========================================
-- 10. PARTICIPATION AUX EVENEMENTS
-- ==========================================

INSERT INTO participe (IdBenevole, IdEvenement)
VALUES
(1, 1),
(2, 1),
(3, 1),
(4, 2),
(5, 2),
(1, 3);

-- ==========================================
-- 11. FORMATIONS DES BENEVOLES
-- ==========================================

INSERT INTO formé
(IdBenevole, IdFormation, dateFormation, DateRenouvellement, abscence, évaluation, validation)
VALUES
(1, 1, '2025-01-10', '2027-01-10', FALSE, 18.5, 'Validée'),
(2, 2, '2025-02-15', '2027-02-15', FALSE, 16.0, 'Validée'),
(3, 3, '2025-03-20', NULL, FALSE, 15.5, 'Validée'),
(4, 1, '2025-04-10', '2027-04-10', FALSE, 19.0, 'Validée'),
(5, 4, '2025-05-12', NULL, TRUE, NULL, 'En attente');

-- ==========================================
-- 12. INTERETS DES BENEVOLES
-- ==========================================

INSERT INTO est_interessé (IdBenevole, IdInteret)
VALUES
(1, 2),
(1, 4),
(2, 3),
(3, 1),
(4, 5),
(5, 3);

-- ==========================================
-- 13. MATERIEL EMPRUNTE
-- ==========================================

INSERT INTO emprunte (IdAtelier, IdMat)
VALUES
(1, 1),
(1, 2),
(2, 5),
(3, 3),
(4, 4);

-- ==========================================
-- 14. INSCRIPTIONS AUX ATELIERS
-- ==========================================

INSERT INTO inscription
(IdAtelier, IdParticipant, statusIns, DateIns)
VALUES
(1, 1, 'Confirmée', '2026-12-01'),
(1, 2, 'Confirmée', '2026-12-02'),
(2, 3, 'En attente', '2026-12-03'),
(3, 4, 'Confirmée', '2026-12-04'),
(4, 1, 'Confirmée', '2026-12-05');

-- ==========================================
-- 15. FORMATIONS NECESSAIRES AUX ATELIERS
-- ==========================================

INSERT INTO a_besoin_de (IdAtelier, IdFormation)
VALUES
(1, 2),
(2, 3),
(3, 1),
(4, 3);

-- ==========================================
-- 16. FORMATIONS NECESSAIRES AUX EVENEMENTS
-- ==========================================

INSERT INTO neccesite (IdFormation, IdEvenement)
VALUES
(1, 1),
(2, 1),
(4, 1),
(1, 2),
(3, 3);

-- ==========================================
-- 17. SESSIONS DE FORMATION
-- ==========================================

INSERT INTO session_formation
(idformation, datesession, lieu, capacite)
VALUES
(1, '2027-01-15', 'Salle de formation A', 10),
(2, '2027-01-20', 'Salle de formation B', 15),
(3, '2027-02-01', 'Salle de formation C', 12),
(4, '2027-02-10', 'Salle polyvalente', 8);

-- ==========================================
-- 18. INSCRIPTIONS AUX FORMATIONS
-- ==========================================

INSERT INTO inscription_formation (idsession, idbenevole)
VALUES
(1, 1),
(1, 2),
(2, 3),
(2, 4),
(3, 5),
(4, 1);

-- ==========================================
-- 19. COMPETENCES
-- ==========================================

INSERT INTO competence (libellecompetence)
VALUES
('Informatique'),
('Communication'),
('Organisation'),
('Photographie'),
('Animation sportive');

-- ==========================================
-- 20. COMPETENCES DES BENEVOLES
-- ==========================================

INSERT INTO possede (idbenevole, idcompetence)
VALUES
(1, 1),
(1, 3),
(2, 2),
(2, 4),
(3, 5),
(4, 3),
(4, 2),
(5, 4);