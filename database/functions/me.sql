CREATE OR REPLACE FUNCTION get_salles()
RETURNS TABLE(salle TEXT)
LANGUAGE sql AS $$
    SELECT lieu FROM atelier UNION SELECT lieu FROM evenement ORDER BY 1;
$$;

-- The logged-in user is the volunteer whose email is the login email
CREATE OR REPLACE FUNCTION get_moi(p_email TEXT)
RETURNS SETOF bénévoles
LANGUAGE sql AS $$
    SELECT * FROM bénévoles WHERE email = p_email LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION get_mes_activites(p_email TEXT)
RETURNS TABLE(type VARCHAR, id INT, libelle VARCHAR, date_activite DATE, lieu TEXT, role VARCHAR)
LANGUAGE sql AS $$
    SELECT a.* FROM get_moi(p_email) m, get_activites_benevole(m.idbenevole) a;
$$;

CREATE OR REPLACE FUNCTION get_mes_formations(p_email TEXT)
RETURNS TABLE(idformation INT, libelle VARCHAR, date_formation DATE, date_renouvellement DATE, absence BOOLEAN, evaluation DECIMAL, validation VARCHAR)
LANGUAGE sql AS $$
    SELECT f.* FROM get_moi(p_email) m, get_formations_benevole(m.idbenevole) f;
$$;

CREATE OR REPLACE FUNCTION get_mes_renouvellements(p_email TEXT)
RETURNS TABLE(idformation INT, libelle VARCHAR, date_renouvellement DATE)
LANGUAGE sql AS $$
    SELECT r.idformation, r.libelle, r.date_renouvellement
    FROM get_moi(p_email) m JOIN get_formations_a_renouveler() r ON r.idbenevole = m.idbenevole;
$$;

CREATE OR REPLACE FUNCTION get_mes_notifications(p_email TEXT)
RETURNS TABLE(message TEXT)
LANGUAGE sql AS $$
    SELECT 'Formation à renouveler : ' || libelle FROM get_mes_renouvellements(p_email)
    UNION ALL
    SELECT 'Activité à venir : ' || libelle || ' le ' || to_char(date_activite, 'DD/MM/YYYY')
    FROM get_mes_activites(p_email) WHERE date_activite >= CURRENT_DATE;
$$;
