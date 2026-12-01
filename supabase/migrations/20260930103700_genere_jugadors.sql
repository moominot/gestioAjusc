-- =============================================================================
-- Gènere dels jugadors: només serveix per posar la categoria en femení
-- (Mestra, Experta, Avançada…). NULL = no indicat, es mostra en masculí.
-- =============================================================================

ALTER TABLE jugadors ADD COLUMN genere CHAR(1) CHECK (genere IN ('f', 'm'));

COMMENT ON COLUMN jugadors.genere IS
    'f = dona, m = home, NULL = no indicat. Només afecta el gènere gramatical de la categoria.';

-- Valor inicial deduït del primer nom. Els gestors el poden corregir a la fitxa.
UPDATE jugadors SET genere = 'f'
WHERE lower(split_part(nom_complet, ' ', 1)) IN (
        'aina', 'alba', 'ana', 'anna', 'antònia', 'apol·lònia', 'arantxa', 'arola',
        'assumpció', 'assumpta', 'avel·lina', 'balbina', 'beatriu', 'bel', 'bibiana', 'bàrbara',
        'carla', 'carme', 'carmina', 'catalina', 'caterina', 'cati', 'clara', 'conxita',
        'cris', 'cristina', 'diana', 'dolors', 'elba', 'elena', 'elisabet', 'elisenda',
        'elvira', 'esperança', 'ester', 'esther', 'eulàlia', 'eva', 'francesca', 'francisca',
        'gemma', 'guida', 'helena', 'imma', 'immaculada', 'irene', 'isa', 'isabel',
        'joana', 'júlia', 'kate', 'laia', 'laura', 'lina', 'llucia', 'lola',
        'lourdes', 'lurdes', 'magda', 'magdalena', 'mar', 'marga', 'margalida', 'mari',
        'maria', 'maribel', 'marina', 'marisa', 'marta', 'mary', 'mei', 'mercè',
        'meritxell', 'miquela', 'mireia', 'montse', 'montserrat', 'muntsa', 'mònica', 'nati',
        'neus', 'nicole', 'nina', 'núria', 'olimpia', 'patri', 'paula', 'paz',
        'pia', 'pilar', 'rosa', 'roser', 'salut', 'sandra', 'sayaka', 'sebastiana',
        'silvia', 'susagna', 'susana', 'susanna', 'teresa', 'tonina', 'victòria', 'vicki',
        'xisca', 'zhaira', 'àngela', 'àngels'
);

/** Números de les jugadores (genere = 'f'), per escriure'n la categoria en femení. */
CREATE OR REPLACE FUNCTION jugadores_femenines()
RETURNS INTEGER[]
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT COALESCE(array_agg(numero ORDER BY numero), '{}') FROM jugadors WHERE genere = 'f';
$$;

GRANT EXECUTE ON FUNCTION jugadores_femenines() TO anon, authenticated;

CREATE OR REPLACE FUNCTION fitxa_jugador_gestio(p_numero INTEGER)
RETURNS JSONB
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT CASE WHEN NOT es_gestor() THEN NULL ELSE (
        SELECT jsonb_build_object(
            'numero', j.numero,
            'nom_complet', j.nom_complet,
            'nom', j.nom,
            'cognoms', j.cognoms,
            'email', j.email,
            'telefon', j.telefon,
            'data_naixement', j.data_naixement,
            'notes', j.notes,
            'genere', j.genere,
            'club', c.nom,
            'fusionat_a', (SELECT b.numero FROM jugadors b WHERE b.id = j.fusionat_a),
            'creat_el', j.creat_el,
            'modificat_el', j.modificat_el,
            'alies', (
                SELECT COALESCE(jsonb_agg(jsonb_build_object(
                    'id', a.id, 'alies', a.alies, 'origen', a.origen
                ) ORDER BY a.alies), '[]'::jsonb)
                FROM jugador_alies a WHERE a.jugador_id = j.id
            )
        )
        FROM jugadors j LEFT JOIN clubs c ON c.id = j.club_id
        WHERE j.numero = p_numero
    ) END;
$$;

CREATE OR REPLACE FUNCTION desa_jugador(p_numero INTEGER, p_dades JSONB)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
    v_email TEXT := NULLIF(btrim(p_dades->>'email'), '');
    v_resultat JSONB;
BEGIN
    IF NOT es_gestor() THEN
        RAISE EXCEPTION 'Només els gestors poden modificar jugadors';
    END IF;
    IF v_email IS NOT NULL AND v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' THEN
        RAISE EXCEPTION 'El correu «%» no és vàlid', v_email;
    END IF;

    v_resultat := edita_jugador(p_numero, p_dades->>'nom_complet', p_dades->>'club');

    UPDATE jugadors SET
        nom = NULLIF(btrim(p_dades->>'nom'), ''),
        cognoms = NULLIF(btrim(p_dades->>'cognoms'), ''),
        email = lower(v_email),
        telefon = NULLIF(btrim(p_dades->>'telefon'), ''),
        data_naixement = NULLIF(p_dades->>'data_naixement', '')::DATE,
        notes = NULLIF(btrim(p_dades->>'notes'), ''),
        genere = CASE WHEN p_dades->>'genere' IN ('f', 'm') THEN p_dades->>'genere' END,
        modificat_el = now()
    WHERE numero = p_numero;

    RETURN v_resultat;
END;
$$;
