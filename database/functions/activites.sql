CREATE OR REPLACE FUNCTION get_activites()
RETURNS TABLE(type TEXT, id INT, libelle VARCHAR, date_activite DATE, lieu TEXT, capacite INT, statut VARCHAR)
LANGUAGE sql AS $$
    SELECT 'atelier', idatelier, intitule, dateatelier, lieu, capacite, statut FROM atelier
    UNION ALL
    SELECT 'evenement', idevenement, libelleevenement, dateevenement, lieu, capacite, statut FROM evenement
    ORDER BY 4;
$$;

CREATE OR REPLACE FUNCTION get_activite(p_type TEXT, p_id INT)
RETURNS TABLE(type TEXT, id INT, libelle VARCHAR, date_activite DATE, lieu TEXT, capacite INT, statut VARCHAR)
LANGUAGE sql AS $$
    SELECT * FROM get_activites() a WHERE a.type = p_type AND a.id = p_id;
$$;

CREATE OR REPLACE FUNCTION creer_activite(p_type TEXT, p_libelle TEXT, p_date DATE, p_lieu TEXT, p_capacite INT,
    p_min INT, p_horaire TIME, p_description TEXT, p_idsujet INT)
RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE
    new_id INT;
BEGIN
    IF p_type = 'atelier' THEN
        -- a workshop also needs horaire, description and idsujet
        INSERT INTO atelier (intitule, dateatelier, horaire, description, capacite, lieu, idsujet, nbminbenevoles)
        VALUES (p_libelle, p_date, p_horaire, p_description, p_capacite, p_lieu, p_idsujet, COALESCE(p_min, 1))
        RETURNING idatelier INTO new_id;
    ELSIF p_type = 'evenement' THEN
        INSERT INTO evenement (libelleevenement, dateevenement, lieu, capacite, nbminbenevoles)
        VALUES (p_libelle, p_date, p_lieu, p_capacite, COALESCE(p_min, 1))
        RETURNING idevenement INTO new_id;
    ELSE
        RAISE EXCEPTION 'type must be atelier or evenement';
    END IF;
    RETURN new_id;
END;
$$;

CREATE OR REPLACE FUNCTION modifier_activite(p_type TEXT, p_id INT, p_libelle TEXT, p_date DATE, p_lieu TEXT, p_capacite INT, p_min INT)
RETURNS TABLE(type TEXT, id INT, libelle VARCHAR, date_activite DATE, lieu TEXT, capacite INT, statut VARCHAR)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
BEGIN
    -- COALESCE keeps the old value when the field was not sent
    IF p_type = 'atelier' THEN
        UPDATE atelier SET
            intitule = COALESCE(p_libelle, intitule), dateatelier = COALESCE(p_date, dateatelier),
            lieu = COALESCE(p_lieu, lieu), capacite = COALESCE(p_capacite, capacite),
            nbminbenevoles = COALESCE(p_min, nbminbenevoles)
        WHERE idatelier = p_id;
    ELSE
        UPDATE evenement SET
            libelleevenement = COALESCE(p_libelle, libelleevenement), dateevenement = COALESCE(p_date, dateevenement),
            lieu = COALESCE(p_lieu, lieu), capacite = COALESCE(p_capacite, capacite),
            nbminbenevoles = COALESCE(p_min, nbminbenevoles)
        WHERE idevenement = p_id;
    END IF;
    RETURN QUERY SELECT * FROM get_activite(p_type, p_id);
END;
$$;

CREATE OR REPLACE FUNCTION annuler_activite(p_type TEXT, p_id INT)
RETURNS TABLE(type TEXT, id INT, libelle VARCHAR, date_activite DATE, lieu TEXT, capacite INT, statut VARCHAR)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
BEGIN
    IF p_type = 'atelier' THEN
        UPDATE atelier SET statut = 'Annulé' WHERE idatelier = p_id;
    ELSE
        UPDATE evenement SET statut = 'Annulé' WHERE idevenement = p_id;
    END IF;
    RETURN QUERY SELECT * FROM get_activite(p_type, p_id);
END;
$$;

CREATE OR REPLACE FUNCTION get_synthese_atelier(p_id INT)
RETURNS TABLE(idatelier INT, intitule VARCHAR, statut VARCHAR, capacite INT, confirmes BIGINT,
    en_attente BIGINT, annules BIGINT, places_restantes BIGINT, benevoles BIGINT)
LANGUAGE sql AS $$
    SELECT a.idatelier, a.intitule, a.statut, a.capacite,
        COUNT(*) FILTER (WHERE i.statusins = 'Confirmé'),
        COUNT(*) FILTER (WHERE i.statusins = 'Attente'),
        COUNT(*) FILTER (WHERE i.statusins = 'Annulé'),
        GREATEST(a.capacite - COUNT(*) FILTER (WHERE i.statusins = 'Confirmé'), 0),
        (SELECT COUNT(*) FROM animateur WHERE idatelier = p_id) +
        (SELECT COUNT(*) FROM accueil WHERE idatelier = p_id)
    FROM atelier a
    LEFT JOIN inscription i ON i.idatelier = a.idatelier
    WHERE a.idatelier = p_id
    GROUP BY a.idatelier;
$$;

CREATE OR REPLACE FUNCTION get_alertes_atelier(p_id INT)
RETURNS TABLE(alerte TEXT)
LANGUAGE sql AS $$
    SELECT 'Pas assez de bénévoles' FROM get_synthese_atelier(p_id) s
        JOIN atelier a ON a.idatelier = s.idatelier WHERE s.benevoles < a.nbminbenevoles
    UNION ALL
    SELECT 'Aucun animateur' FROM atelier a WHERE a.idatelier = p_id
        AND NOT EXISTS (SELECT 1 FROM animateur WHERE idatelier = p_id)
    UNION ALL
    SELECT 'Personnes en liste d''attente' FROM get_synthese_atelier(p_id) s WHERE s.en_attente > 0;
$$;
