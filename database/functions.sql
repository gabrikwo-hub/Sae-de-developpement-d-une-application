CREATE OR REPLACE FUNCTION get_activites_benevole(p_id_benevole INTEGER)
RETURNS TABLE (
    type    VARCHAR,
    id      INTEGER,
    libelle VARCHAR,
    date    DATE,
    lieu    TEXT,
    role    VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Return an empty set if the ID is invalid (defensive programming)
    IF p_id_benevole IS NULL OR p_id_benevole <= 0 THEN
        RETURN;
    END IF;

    RETURN QUERY
    -- 1. Workshops where the volunteer is a teacher
    SELECT 
        'atelier'::VARCHAR AS type,
        a."idatelier" AS id,
        a."intitule" AS libelle,
        a."dateatelier" AS date,
        a."lieu",
        'animateur'::VARCHAR AS role
    FROM "atelier" a
    JOIN "animateur" an ON a."idatelier" = an."idatelier"
    WHERE an."idbenevole" = p_id_benevole

    UNION ALL

    -- 2. Workshops where the volunteer is a welcomer
    SELECT 
        'atelier'::VARCHAR AS type,
        a."idatelier" AS id,
        a."intitule" AS libelle,
        a."dateatelier" AS date,
        a."lieu",
        'accueil'::VARCHAR AS role
    FROM "atelier" a
    JOIN "accueil" ac ON a."idatelier" = ac."idatelier"
    WHERE ac."idbenevole" = p_id_benevole

    UNION ALL

    -- 3. Events where the volunteer is a participant
    SELECT 
        'evenement'::VARCHAR AS type,
        e."idevenement" AS id,
        e."libelleevenement" AS libelle,
        e."dateevenement" AS date,
        e."lieu",
        'participant'::VARCHAR AS role
    FROM "evenement" e
    JOIN "participe" p ON e."idevenement" = p."idevenement"
    WHERE p."idbenevole" = p_id_benevole

    ORDER BY date ASC;
END;
$$;