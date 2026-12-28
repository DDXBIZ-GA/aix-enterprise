-- App settings for existing databases.
-- Removes obsolete kBase_* settings and inserts missing settings.
-- Empty values and missing options are filled with the defaults below.
-- Existing non-empty operator values are left unchanged.
-- Safe to run more than once.

-- app_setting: remove obsolete kBase settings
DELETE FROM app_setting
WHERE name IN (
  'kBase_Use_LLM_Heuristic',
  'kBase_RAG_Header_Default',
  'kBase_Image_Model',
  'kBase_Image_Prompt',
  'kBase_Text_Model',
  'kBase_Text_Prompt'
);

-- Remove the accidental trailing-space duplicate of knowledge_base_image_model.
-- Safe to run more than once.
-- If only the trailing-space row exists, rename it to the canonical key.
-- If the canonical key already exists, delete the trailing-space row.

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM app_setting
        WHERE name = 'knowledge_base_image_model '
    ) THEN
        IF EXISTS (
            SELECT 1
            FROM app_setting
            WHERE name = 'knowledge_base_image_model'
        ) THEN
            DELETE FROM app_setting
            WHERE name = 'knowledge_base_image_model ';
            RAISE NOTICE 'deleted trailing-space app_setting knowledge_base_image_model';
        ELSE
            UPDATE app_setting
            SET name = 'knowledge_base_image_model'
            WHERE name = 'knowledge_base_image_model ';
            RAISE NOTICE 'renamed trailing-space app_setting to knowledge_base_image_model';
        END IF;
    ELSE
        RAISE NOTICE 'trailing-space app_setting knowledge_base_image_model not found; skipped';
    END IF;
END $$;

DO $$
DECLARE
    v_user_id UUID;
    v_name TEXT;
    v_value TEXT;
    v_options JSON;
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
        RAISE EXCEPTION 'No user found; cannot insert app_setting rows';
    END IF;

    FOR v_name, v_value, v_options IN
        SELECT seed.name, seed.value, seed.options::json
        FROM (
            VALUES
                ('db_export_record_limit', '2000', NULL),
                ('default_language', 'en', '["en", "zh-Hant", "zh-Hans"]'),
                ('max_sql_generation_retry', '2', NULL),
                ('auth_method', 'db', '["db","google", "azure", "sso"]'),
                ('max_sample_pages', '5', NULL),
                ('max_sample_chars', '10000', NULL),
                ('chat_enumerate_document_limit', '50', NULL),
                ('find_documents_limit', '50', NULL),
                ('knowledge_base_image_model', 'qwen3.8-omni-flash', NULL)
        ) AS seed(name, value, options)
    LOOP
        IF EXISTS (
            SELECT 1
            FROM app_setting
            WHERE name = v_name
        ) THEN
            UPDATE app_setting
            SET value = v_value,
                updated_by = v_user_id,
                updated_at = timezone('UTC', now())
            WHERE name = v_name
              AND btrim(coalesce(value, '')) = '';

            IF FOUND THEN
                RAISE NOTICE 'app_setting % was empty; filled', v_name;
            ELSE
                RAISE NOTICE 'app_setting % already exists; kept', v_name;
            END IF;

            IF v_options IS NOT NULL THEN
                UPDATE app_setting
                SET options = v_options,
                    updated_by = v_user_id,
                    updated_at = timezone('UTC', now())
                WHERE name = v_name
                  AND (options IS NULL OR options::text IN ('null', '[]'));
            END IF;
        ELSE
            INSERT INTO app_setting (name, value, options, created_by, updated_by)
            VALUES (v_name, v_value, v_options, v_user_id, v_user_id);
            RAISE NOTICE 'app_setting % inserted', v_name;
        END IF;
    END LOOP;

    -- Offer sso alongside the existing auth_method options.
    UPDATE app_setting
    SET options = (options::jsonb || '["sso"]'::jsonb)::json,
        updated_by = v_user_id,
        updated_at = timezone('UTC', now())
    WHERE name = 'auth_method'
      AND json_typeof(options) = 'array'
      AND NOT (options::jsonb ? 'sso');
END $$;
