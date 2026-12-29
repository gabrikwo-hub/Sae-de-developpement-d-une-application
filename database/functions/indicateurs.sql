CREATE OR REPLACE FUNCTION indicateurs_synthese()
RETURNS TABLE(benevoles BIGINT, ateliers BIGINT, evenements BIGINT, participants BIGINT,
    formations BIGINT, annulations BIGINT, taux_remplissage NUMERIC)
LANGUAGE sql AS $$
    SELECT
        (SELECT COUNT(*) FROM bénévoles),
        (SELECT COUNT(*) FROM atelier WHERE statut <> 'Annulé'),
        (SELECT COUNT(*) FROM evenement WHERE statut <> 'Annulé'),
        (SELECT COUNT(DISTINCT idparticipant) FROM inscription WHERE statusins = 'Confirmé'),
        (SELECT COUNT(*) FROM formation),
        (SELECT COUNT(*) FROM inscription WHERE statusins = 'Annulé'),
        -- percentage of places taken
        (SELECT ROUND(100.0 * (SELECT COUNT(*) FROM inscription i JOIN atelier a USING (idatelier)
                               WHERE i.statusins = 'Confirmé' AND a.statut <> 'Annulé')
                      / NULLIF(SUM(capacite), 0), 1)
         FROM atelier WHERE statut <> 'Annulé');
$$;

CREATE OR REPLACE FUNCTION indicateurs_benevoles()
RETURNS TABLE(total BIGINT, actifs BIGINT, nouveaux BIGINT, formes BIGINT)
LANGUAGE sql AS $$
    -- actif = assigned to at least one activity, nouveau = arrived in the last 12 months
    SELECT
        COUNT(*),
        COUNT(*) FILTER (WHERE idbenevole IN (SELECT idbenevole FROM animateur
                         UNION SELECT idbenevole FROM accueil UNION SELECT idbenevole FROM participe)),
        COUNT(*) FILTER (WHERE datearrivee >= CURRENT_DATE - INTERVAL '12 months'),
        COUNT(*) FILTER (WHERE idbenevole IN (SELECT idbenevole FROM formé WHERE abscence IS FALSE))
    FROM bénévoles;
$$;

CREATE OR REPLACE FUNCTION evolution_benevoles()
RETURNS TABLE(annee INT, arrivees BIGINT)
LANGUAGE sql AS $$
    SELECT EXTRACT(YEAR FROM datearrivee)::INT, COUNT(*) FROM bénévoles GROUP BY 1 ORDER BY 1;
$$;

CREATE OR REPLACE FUNCTION ateliers_frequentes()
RETURNS TABLE(idatelier INT, intitule VARCHAR, inscrits BIGINT, demandes BIGINT)
LANGUAGE sql AS $$
    SELECT a.idatelier, a.intitule,
           COUNT(*) FILTER (WHERE i.statusins = 'Confirmé'),
           COUNT(*) FILTER (WHERE i.statusins IN ('Confirmé', 'Attente'))
    FROM atelier a LEFT JOIN inscription i ON i.idatelier = a.idatelier
    WHERE a.statut <> 'Annulé'
    GROUP BY a.idatelier ORDER BY 4 DESC LIMIT 10;
$$;

CREATE OR REPLACE FUNCTION periodes_actives()
RETURNS TABLE(mois TEXT, activites BIGINT)
LANGUAGE sql AS $$
    SELECT to_char(date_activite, 'YYYY-MM'), COUNT(*) FROM get_activites()
    WHERE statut <> 'Annulé' GROUP BY 1 ORDER BY 2 DESC;
$$;

CREATE OR REPLACE FUNCTION indicateurs_participation()
RETURNS TABLE(participants BIGINT, confirmees BIGINT, attente BIGINT, annulees BIGINT)
LANGUAGE sql AS $$
    SELECT COUNT(DISTINCT idparticipant) FILTER (WHERE statusins = 'Confirmé'),
           COUNT(*) FILTER (WHERE statusins = 'Confirmé'),
           COUNT(*) FILTER (WHERE statusins = 'Attente'),
           COUNT(*) FILTER (WHERE statusins = 'Annulé')
    FROM inscription;
$$;

CREATE OR REPLACE FUNCTION evolution_participation()
RETURNS TABLE(mois TEXT, participations BIGINT)
LANGUAGE sql AS $$
    SELECT to_char(a.dateatelier, 'YYYY-MM'), COUNT(*)
    FROM inscription i JOIN atelier a ON a.idatelier = i.idatelier
    WHERE i.statusins = 'Confirmé' AND a.statut <> 'Annulé' GROUP BY 1 ORDER BY 1;
$$;

CREATE OR REPLACE FUNCTION indicateurs_formations()
RETURNS TABLE(idformation INT, libelle VARCHAR, sessions BIGINT, benevoles BIGINT)
LANGUAGE sql AS $$
    SELECT f.idformation, f.libelleformation,
           (SELECT COUNT(*) FROM session_formation s WHERE s.idformation = f.idformation),
           (SELECT COUNT(*) FROM formé x WHERE x.idformation = f.idformation)
    FROM formation f ORDER BY 4 DESC;
$$;
