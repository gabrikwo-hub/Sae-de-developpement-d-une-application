CREATE OR REPLACE FUNCTION get_inscriptions(p_id INT)
RETURNS TABLE(idinscription INT, idatelier INT, idparticipant INT, nom VARCHAR, prenom VARCHAR, email VARCHAR, statut VARCHAR, date_inscription VARCHAR)
LANGUAGE sql AS $$
    SELECT i.idinscription, i.idatelier, p.idparticipant, p.nomparticipant, p.prenomparticiapant,
           p.emailparticipant, i.statusins, i.dateins
    FROM inscription i
    JOIN participant p ON p.idparticipant = i.idparticipant
    WHERE i.idatelier = p_id
    ORDER BY i.dateins, i.idinscription;
$$;

CREATE OR REPLACE FUNCTION get_liste_attente(p_id INT)
RETURNS TABLE(idinscription INT, idatelier INT, idparticipant INT, nom VARCHAR, prenom VARCHAR, email VARCHAR, statut VARCHAR, date_inscription VARCHAR)
LANGUAGE sql AS $$
    SELECT * FROM get_inscriptions(p_id) g WHERE g.statut = 'Attente';
$$;

CREATE OR REPLACE FUNCTION inscrire_participant(p_idatelier INT, p_nom TEXT, p_prenom TEXT, p_email TEXT)
RETURNS SETOF inscription
LANGUAGE plpgsql AS $$
DECLARE
    v_capacite INT;
    v_participant INT;
    v_statut TEXT := 'Confirmé';
BEGIN
    -- FOR UPDATE: two people cannot take the last place at the same time
    SELECT capacite INTO v_capacite FROM atelier
    WHERE idatelier = p_idatelier AND statut <> 'Annulé' FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Workshop not found or cancelled';
    END IF;

    SELECT idparticipant INTO v_participant FROM participant WHERE emailparticipant = p_email LIMIT 1;
    IF v_participant IS NULL THEN
        INSERT INTO participant (nomparticipant, prenomparticiapant, emailparticipant)
        VALUES (p_nom, p_prenom, p_email) RETURNING idparticipant INTO v_participant;
    END IF;

    IF (SELECT COUNT(*) FROM inscription WHERE idatelier = p_idatelier AND statusins = 'Confirmé') >= v_capacite THEN
        v_statut := 'Attente';
    END IF;

    RETURN QUERY
    INSERT INTO inscription (idatelier, idparticipant, statusins, dateins)
    VALUES (p_idatelier, v_participant, v_statut, to_char(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS'))
    RETURNING *;
END;
$$;

CREATE OR REPLACE FUNCTION modifier_inscription(p_id INT, p_statut TEXT)
RETURNS SETOF inscription
LANGUAGE plpgsql AS $$
DECLARE
    v inscription%ROWTYPE;
    v_capacite INT;
BEGIN
    IF p_statut NOT IN ('Confirmé', 'Attente', 'Annulé') THEN
        RAISE EXCEPTION 'Unknown status';
    END IF;

    SELECT * INTO v FROM inscription WHERE idinscription = p_id;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT capacite INTO v_capacite FROM atelier WHERE idatelier = v.idatelier FOR UPDATE;
    IF p_statut = 'Confirmé' AND v.statusins <> 'Confirmé' AND
       (SELECT COUNT(*) FROM inscription WHERE idatelier = v.idatelier AND statusins = 'Confirmé') >= v_capacite THEN
        RAISE EXCEPTION 'Workshop is full';
    END IF;

    RETURN QUERY UPDATE inscription SET statusins = p_statut WHERE idinscription = p_id RETURNING *;
END;
$$;

CREATE OR REPLACE FUNCTION promouvoir_inscription(p_id INT)
RETURNS SETOF inscription
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM inscription WHERE idinscription = p_id AND statusins <> 'Attente') THEN
        RAISE EXCEPTION 'This person is not on the waiting list';
    END IF;
    RETURN QUERY SELECT * FROM modifier_inscription(p_id, 'Confirmé');
END;
$$;
