CREATE OR REPLACE FUNCTION chercher_benevoles(p_competence INT, p_formation INT)
RETURNS SETOF bénévoles
LANGUAGE sql AS $$
    SELECT * FROM bénévoles b
    WHERE (p_competence IS NULL OR EXISTS (SELECT 1 FROM possede p
              WHERE p.idbenevole = b.idbenevole AND p.idcompetence = p_competence))
      AND (p_formation IS NULL OR EXISTS (SELECT 1 FROM formé f
              WHERE f.idbenevole = b.idbenevole AND f.idformation = p_formation))
    ORDER BY b.idbenevole;
$$;

CREATE OR REPLACE FUNCTION get_disponibilites_benevole(p_id INT)
RETURNS TABLE(idatelier INT, intitule VARCHAR, date_atelier DATE, disponible BOOLEAN)
LANGUAGE sql AS $$
    SELECT a.idatelier, a.intitule, a.dateatelier, d.disponible
    FROM disponibilite d JOIN atelier a ON a.idatelier = d.idatelier
    WHERE d.idbenevole = p_id ORDER BY a.dateatelier;
$$;

CREATE OR REPLACE FUNCTION get_disponibilites_atelier(p_id INT)
RETURNS TABLE(idbenevole INT, nom VARCHAR, prenom VARCHAR, disponible BOOLEAN)
LANGUAGE sql AS $$
    SELECT b.idbenevole, b.nom, b.prenom, d.disponible
    FROM disponibilite d JOIN bénévoles b ON b.idbenevole = d.idbenevole
    WHERE d.idatelier = p_id ORDER BY b.nom;
$$;

CREATE OR REPLACE FUNCTION declarer_disponibilite(p_idatelier INT, p_email TEXT, p_disponible BOOLEAN)
RETURNS SETOF disponibilite
LANGUAGE sql AS $$
    INSERT INTO disponibilite (idatelier, idbenevole, disponible)
    SELECT p_idatelier, idbenevole, p_disponible FROM bénévoles WHERE email = p_email LIMIT 1
    ON CONFLICT (idatelier, idbenevole) DO UPDATE SET disponible = EXCLUDED.disponible
    RETURNING *;
$$;

CREATE OR REPLACE FUNCTION get_affectations(p_id INT)
RETURNS TABLE(idbenevole INT, nom VARCHAR, prenom VARCHAR, role TEXT)
LANGUAGE sql AS $$
    SELECT b.idbenevole, b.nom, b.prenom, 'animateur'
    FROM animateur an JOIN bénévoles b ON b.idbenevole = an.idbenevole WHERE an.idatelier = p_id
    UNION ALL
    SELECT b.idbenevole, b.nom, b.prenom, 'accueil'
    FROM accueil ac JOIN bénévoles b ON b.idbenevole = ac.idbenevole WHERE ac.idatelier = p_id;
$$;

CREATE OR REPLACE FUNCTION affecter_benevole(p_idatelier INT, p_idbenevole INT, p_role TEXT)
RETURNS TABLE(idatelier INT, idbenevole INT, role TEXT)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_role = 'animateur' THEN
        INSERT INTO animateur VALUES (p_idatelier, p_idbenevole);
    ELSIF p_role = 'accueil' THEN
        INSERT INTO accueil VALUES (p_idatelier, p_idbenevole);
    ELSE
        RAISE EXCEPTION 'role must be animateur or accueil';
    END IF;
    RETURN QUERY SELECT p_idatelier, p_idbenevole, p_role;
END;
$$;

CREATE OR REPLACE FUNCTION modifier_affectation(p_idatelier INT, p_idbenevole INT, p_role TEXT)
RETURNS TABLE(idatelier INT, idbenevole INT, role TEXT)
LANGUAGE plpgsql AS $$
#variable_conflict use_column
BEGIN
    IF NOT EXISTS (SELECT 1 FROM get_affectations(p_idatelier) g WHERE g.idbenevole = p_idbenevole) THEN
        RETURN;
    END IF;
    -- remove the old role first, so your triggers accept the new one
    DELETE FROM animateur WHERE idatelier = p_idatelier AND idbenevole = p_idbenevole;
    DELETE FROM accueil   WHERE idatelier = p_idatelier AND idbenevole = p_idbenevole;
    RETURN QUERY SELECT * FROM affecter_benevole(p_idatelier, p_idbenevole, p_role);
END;
$$;
