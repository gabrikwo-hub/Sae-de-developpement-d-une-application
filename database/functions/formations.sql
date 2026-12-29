CREATE OR REPLACE FUNCTION get_formations_benevole(p_id INT)
RETURNS TABLE(idformation INT, libelle VARCHAR, date_formation DATE, date_renouvellement DATE, absence BOOLEAN, evaluation DECIMAL, validation VARCHAR)
LANGUAGE sql AS $$
    SELECT fo.idformation, fo.libelleformation, f.dateformation, f.daterenouvellement,
           f.abscence, f.évaluation, f.validation
    FROM formé f JOIN formation fo ON fo.idformation = f.idformation
    WHERE f.idbenevole = p_id ORDER BY f.dateformation;
$$;

CREATE OR REPLACE FUNCTION get_formations_a_faire(p_id INT)
RETURNS SETOF formation
LANGUAGE sql AS $$
    SELECT * FROM formation fo
    WHERE NOT EXISTS (SELECT 1 FROM formé f WHERE f.idformation = fo.idformation AND f.idbenevole = p_id
                      AND f.abscence IS NOT TRUE
                      AND (f.daterenouvellement IS NULL OR f.daterenouvellement >= CURRENT_DATE))
    ORDER BY fo.idformation;
$$;

CREATE OR REPLACE FUNCTION get_formations_a_renouveler()
RETURNS TABLE(idbenevole INT, nom VARCHAR, prenom VARCHAR, idformation INT, libelle VARCHAR, date_renouvellement DATE)
LANGUAGE sql AS $$
    -- already expired, or expiring in the next 3 months
    SELECT b.idbenevole, b.nom, b.prenom, fo.idformation, fo.libelleformation, f.daterenouvellement
    FROM formé f
    JOIN bénévoles b ON b.idbenevole = f.idbenevole
    JOIN formation fo ON fo.idformation = f.idformation
    WHERE f.daterenouvellement <= CURRENT_DATE + INTERVAL '3 months'
    ORDER BY f.daterenouvellement;
$$;

CREATE OR REPLACE FUNCTION get_habilitations(p_type TEXT)
RETURNS TABLE(type_activite TEXT, id_activite INT, idformation INT, libelle VARCHAR)
LANGUAGE sql AS $$
    SELECT * FROM (
        SELECT 'atelier' AS t, x.idatelier, f.idformation, f.libelleformation
        FROM a_besoin_de x JOIN formation f ON f.idformation = x.idformation
        UNION ALL
        SELECT 'evenement', n.idevenement, f.idformation, f.libelleformation
        FROM neccesite n JOIN formation f ON f.idformation = n.idformation
    ) h
    WHERE p_type IS NULL OR h.t = p_type;
$$;

CREATE OR REPLACE FUNCTION creer_formation(p_libelle TEXT)
RETURNS SETOF formation
LANGUAGE sql AS $$
    INSERT INTO formation (libelleformation) VALUES (p_libelle) RETURNING *;
$$;

CREATE OR REPLACE FUNCTION get_sessions(p_id INT)
RETURNS SETOF session_formation
LANGUAGE sql AS $$
    SELECT * FROM session_formation WHERE idformation = p_id ORDER BY datesession;
$$;

CREATE OR REPLACE FUNCTION creer_session(p_id INT, p_date DATE, p_lieu TEXT, p_capacite INT)
RETURNS SETOF session_formation
LANGUAGE sql AS $$
    INSERT INTO session_formation (idformation, datesession, lieu, capacite)
    VALUES (p_id, p_date, p_lieu, p_capacite) RETURNING *;
$$;

CREATE OR REPLACE FUNCTION inscrire_session(p_idsession INT, p_idbenevole INT)
RETURNS SETOF inscription_formation
LANGUAGE plpgsql AS $$
DECLARE
    v session_formation%ROWTYPE;
BEGIN
    SELECT * INTO v FROM session_formation WHERE idsession = p_idsession FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Session not found';
    END IF;
    IF (SELECT COUNT(*) FROM inscription_formation WHERE idsession = p_idsession) >= v.capacite THEN
        RAISE EXCEPTION 'Session is full';
    END IF;

    -- create the follow-up line, to be completed with PATCH /suivis-formation
    INSERT INTO formé (idbenevole, idformation, dateformation)
    VALUES (p_idbenevole, v.idformation, v.datesession)
    ON CONFLICT (idbenevole, idformation) DO NOTHING;

    RETURN QUERY INSERT INTO inscription_formation VALUES (p_idsession, p_idbenevole) RETURNING *;
END;
$$;

CREATE OR REPLACE FUNCTION modifier_suivi(p_idbenevole INT, p_idformation INT, p_date DATE, p_renouv DATE,
    p_absence BOOLEAN, p_eval DECIMAL, p_validation TEXT)
RETURNS SETOF formé
LANGUAGE sql AS $$
    UPDATE formé SET
        dateformation = COALESCE(p_date, dateformation),
        daterenouvellement = COALESCE(p_renouv, daterenouvellement),
        abscence = COALESCE(p_absence, abscence),
        évaluation = COALESCE(p_eval, évaluation),
        validation = COALESCE(p_validation, validation)
    WHERE idbenevole = p_idbenevole AND idformation = p_idformation
    RETURNING *;
$$;

CREATE OR REPLACE FUNCTION get_benevoles_formation(p_id INT)
RETURNS TABLE(idbenevole INT, nom VARCHAR, prenom VARCHAR, date_formation DATE, validation VARCHAR)
LANGUAGE sql AS $$
    SELECT b.idbenevole, b.nom, b.prenom, f.dateformation, f.validation
    FROM formé f JOIN bénévoles b ON b.idbenevole = f.idbenevole
    WHERE f.idformation = p_id ORDER BY b.nom;
$$;
