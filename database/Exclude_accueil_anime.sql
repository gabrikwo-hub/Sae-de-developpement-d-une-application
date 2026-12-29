-- un benevole qui anime ne peux pas accueillir

CREATE OR REPLACE FUNCTION verifier_accueil()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM animateur a
        WHERE a.IdBenevole = NEW.IdBenevole
          AND a.IdAtelier = NEW.IdAtelier
    ) THEN
        RAISE EXCEPTION
        'Ce bénévole est déjà animateur de cet atelier et ne peut pas être accueillant.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trigger_verifier_accueil
BEFORE INSERT OR UPDATE ON accueil
FOR EACH ROW
EXECUTE FUNCTION verifier_accueil();

-- un benevole qui accueille ne peut pas animer

CREATE OR REPLACE FUNCTION verifier_animateur()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM accueil a
        WHERE a.IdBenevole = NEW.IdBenevole
          AND a.IdAtelier = NEW.IdAtelier
    ) THEN
        RAISE EXCEPTION
        'Ce bénévole est déjà accueillant de cet atelier et ne peut pas être animateur.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trigger_verifier_animateur
BEFORE INSERT OR UPDATE ON animateur
FOR EACH ROW
EXECUTE FUNCTION verifier_animateur();
