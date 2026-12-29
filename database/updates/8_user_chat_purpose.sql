-- Move My Prompts from prompt_purpose type=user purpose=chat
-- to type=system purpose=user_chat.
-- Chat runtime loads /prompts?purpose=chat, so user_chat stays out of that catalog.
-- Safe to run more than once.

DO $$
DECLARE
    v_user_id UUID;
    v_new_id UUID;
BEGIN
    SELECT id INTO v_user_id
    FROM public.user
    WHERE username = 'ddxeda'
    LIMIT 1;

    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id
        FROM public.user
        ORDER BY created_at NULLS LAST, id
        LIMIT 1;
    END IF;

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'No user found; cannot migrate user chat prompt purpose';
    END IF;

    SELECT id INTO v_new_id
    FROM prompt_purpose
    WHERE type = 'system' AND purpose = 'user_chat'
    LIMIT 1;

    IF v_new_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (TRUE, 'system', 'user_chat', v_user_id, v_user_id)
        RETURNING id INTO v_new_id;
    END IF;

    UPDATE prompt_template
    SET purpose_id = v_new_id,
        updated_by = v_user_id,
        updated_at = timezone('UTC', now())
    WHERE purpose_id IN (
        SELECT id
        FROM prompt_purpose
        WHERE type = 'user' AND purpose = 'chat'
    );

    DELETE FROM prompt_purpose
    WHERE type = 'user' AND purpose = 'chat';
END $$;
