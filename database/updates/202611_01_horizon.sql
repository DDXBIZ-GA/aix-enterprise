-- =============================================================================
-- Horizon Chat / KB consolidated DB update (final state)
-- =============================================================================
-- Absorbs (final state only; do not re-apply archived copies):
--   202610_01_kb_chat_qna.sql through 202610_13_document_refs_intent.sql
--   202611_01_clarify_action_intent.sql through 202611_21_deliverable_verbatim_verify.sql
--   202611_02_visualize_data_intent.sql through 202611_50_kb_image_model_setting.sql
-- Historical copies: database/updates/archive/
-- Idempotent. Apply via build/apply-db-updates.ps1 (top-level *.sql only).
-- =============================================================================

-- ---------------------------------------------------------------------------
-- 1) Schema: asset catalog fields + asset_extract + chat planner + KB identity
-- ---------------------------------------------------------------------------

ALTER TABLE asset ADD COLUMN IF NOT EXISTS classification VARCHAR;
ALTER TABLE asset ADD COLUMN IF NOT EXISTS sensitivity VARCHAR;
ALTER TABLE asset ADD COLUMN IF NOT EXISTS summary VARCHAR;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'asset_extract'
  ) THEN
    CREATE TABLE asset_extract (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      asset_id UUID NOT NULL,
      knowledge_base_id UUID,
      chat_id UUID,
      extract_status VARCHAR NOT NULL DEFAULT 'pending',
      content_hash VARCHAR,
      file_modified_at TIMESTAMPTZ,
      file_size BIGINT,
      extract_ref VARCHAR,
      extract_json JSONB,
      brief_json JSONB,
      metainfo_json JSONB,
      page_count INT,
      mode VARCHAR,
      error VARCHAR,
      extracted_at TIMESTAMPTZ,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE CASCADE,
      FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL,
      FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE SET NULL,
      UNIQUE (asset_id, user_id)
    );
  END IF;
END $$;

ALTER TABLE asset_extract ADD COLUMN IF NOT EXISTS extract_json JSONB;
ALTER TABLE asset_extract ADD COLUMN IF NOT EXISTS brief_json JSONB;
ALTER TABLE asset_extract ADD COLUMN IF NOT EXISTS metainfo_json JSONB;

CREATE INDEX IF NOT EXISTS idx_asset_extract_asset_id ON asset_extract (asset_id);
CREATE INDEX IF NOT EXISTS idx_asset_extract_kb_id ON asset_extract (knowledge_base_id);
CREATE INDEX IF NOT EXISTS idx_asset_extract_chat_id ON asset_extract (chat_id);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'chat' AND column_name = 'knowledge_base_id'
  ) THEN
    ALTER TABLE chat
      ADD COLUMN knowledge_base_id UUID NULL;

    ALTER TABLE chat
      ADD CONSTRAINT fk_chat_knowledge_base
      FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL;

    CREATE INDEX IF NOT EXISTS idx_chat_knowledge_base_id
      ON chat (knowledge_base_id);
  END IF;
END $$;

ALTER TABLE chat ADD COLUMN IF NOT EXISTS tag VARCHAR;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'chat_plan_execution'
  ) THEN
    CREATE TABLE chat_plan_execution (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      chat_id UUID,
      user_message_id UUID,
      assistant_message_id UUID,
      detected_language VARCHAR,
      intent VARCHAR,
      intent_confidence DOUBLE PRECISION,
      depth VARCHAR,
      directives JSON,
      status VARCHAR NOT NULL DEFAULT 'running',
      error VARCHAR,
      started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      ended_at TIMESTAMPTZ,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE SET NULL,
      FOREIGN KEY (user_message_id) REFERENCES message(id) ON DELETE SET NULL,
      FOREIGN KEY (assistant_message_id) REFERENCES message(id) ON DELETE SET NULL
    );
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'chat_plan_step'
  ) THEN
    CREATE TABLE chat_plan_step (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      chat_plan_execution_id UUID NOT NULL,
      user_id UUID NOT NULL,
      seq INT NOT NULL DEFAULT 0,
      step_key VARCHAR NOT NULL,
      step_type VARCHAR,
      name VARCHAR,
      status VARCHAR NOT NULL DEFAULT 'pending',
      action VARCHAR,
      input JSON,
      output JSON,
      info VARCHAR,
      linked_message_id UUID,
      started_at TIMESTAMPTZ,
      ended_at TIMESTAMPTZ,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (chat_plan_execution_id) REFERENCES chat_plan_execution(id) ON DELETE CASCADE,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (linked_message_id) REFERENCES message(id) ON DELETE SET NULL,
      UNIQUE (chat_plan_execution_id, step_key)
    );
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_chat_plan_execution_chat_id
  ON chat_plan_execution (chat_id);

CREATE INDEX IF NOT EXISTS idx_chat_plan_execution_user_message_id
  ON chat_plan_execution (user_message_id);

CREATE INDEX IF NOT EXISTS idx_chat_plan_step_execution_id
  ON chat_plan_step (chat_plan_execution_id);

ALTER TABLE knowledge_base
    ADD COLUMN IF NOT EXISTS identity_definitions TEXT;

-- ---------------------------------------------------------------------------
-- 2) Chunk methods: renames + presets with FINAL configs
--    (headerRowStart/End, doc_types, extract hints)
-- ---------------------------------------------------------------------------

DO $$
DECLARE
    v_user_id UUID;
BEGIN
    SELECT user_id INTO v_user_id
    FROM chunk_method
    WHERE is_default = TRUE
    ORDER BY created_at
    LIMIT 1;

    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id
        FROM "user"
        WHERE username = 'ddxeda'
        ORDER BY created_at
        LIMIT 1;
    END IF;

    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id
        FROM public.user
        ORDER BY created_at NULLS LAST, id
        LIMIT 1;
    END IF;

    IF v_user_id IS NULL THEN
        RAISE NOTICE 'skip chunk method seeds: no suitable user';
        RETURN;
    END IF;

    -- Renames
    UPDATE chunk_method
    SET name = 'PDF | General',
        method = 'document',
        config = COALESCE(NULLIF(btrim(config), ''), '{"chunk_by":"size"}'),
        updated_by = v_user_id,
        updated_at = NOW()
    WHERE is_default = TRUE
      AND (name = 'General' OR name = 'PDF | General');

    UPDATE chunk_method
    SET name = 'PDF | Commercial',
        method = 'document',
        updated_by = v_user_id,
        updated_at = NOW()
    WHERE name IN ('PDF | Commercial line items', 'PDF | Commercial');

    UPDATE chunk_method
    SET name = 'XLSX | All sheets',
        method = 'excel',
        updated_by = v_user_id,
        updated_at = NOW()
    WHERE name IN ('Excel | All Sheet | Header 1', 'XLSX | All sheets');

    UPDATE chunk_method
    SET method = 'document',
        updated_by = v_user_id,
        updated_at = NOW()
    WHERE method IN ('sentence', 'level_group');

    -- Insert missing presets (name-unique)
    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Commercial') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Commercial', 'document',
            '{"chunk_by":"size","extract":{"table_rebuild":"geometry","table_header_hints":["item","code","description","qty","quantity","unit","price","amount","mo","color","u/p","del"]},"doc_types":["purchase_order","proforma","invoice","tax_invoice"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Circular') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Circular', 'document',
            '{"chunk_by":"size","flush_on_heading":true,"doc_types":["circular"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Statute') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Statute', 'document',
            '{"chunk_by":"size","flush_on_heading":true,"numbered_clauses_as_headings":true,"doc_types":["statute","ordinance"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Financial') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Financial', 'document',
            '{"chunk_by":"size","doc_types":["annual_report","interim_report","report"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Brochure') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Brochure', 'document',
            '{"chunk_by":"size","flush_on_heading":true,"doc_types":["brochure","factsheet","product_brochure"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | Scan') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | Scan', 'document',
            '{"chunk_by":"size","vision":"describe","vision_ocr":false,"doc_types":["handwriting","scanned","scan","form"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | To Image To Text') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | To Image To Text', 'document',
            '{"chunk_by":"page","vision":"describe","vision_ocr":false,"vision_output":"json"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'DOCX | General') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'DOCX | General', 'document',
            '{"chunk_by":"size"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PPTX | Slides') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PPTX | Slides', 'presentation',
            '{"chunk_by":"page"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'TEXT | Plain') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'TEXT | Plain', 'text',
            '{"chunk_by":"size"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'IMAGE | Describe') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'IMAGE | Describe', 'image',
            '{"vision":"describe","vision_output":"json"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'XLSX | All sheets') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'XLSX | All sheets', 'excel',
            '{"headerRowStart":"1","headerRowEnd":"1"}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'XLSX | Q&A') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'XLSX | Q&A', 'excel',
            '{"headerRowStart":"1","headerRowEnd":"1","profile":"qa_sheet","doc_types":["faq","qa","qna","q_a"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'XLSX | Report') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'XLSX | Report', 'excel',
            '{"headerRowStart":"4","headerRowEnd":"8","profile":"excel_report","doc_types":["production_matrix","sales_report","excel_report"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'XLSX | Workbook') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'XLSX | Workbook', 'excel',
            '{"headerRowStart":"1","headerRowEnd":"1","profile":"workbook_model","doc_types":["roi","workbook","model"]}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'CSV | Table') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'CSV | Table', 'csv',
            '{"headerRowStart":"1","headerRowEnd":"1"}',
            v_user_id, v_user_id
        );
    END IF;
END $$;

-- Force final configs on known system methods (repair + header range + doc_types)
UPDATE chunk_method SET config = '{"chunk_by":"size"}', updated_at = NOW()
WHERE name = 'PDF | General';

UPDATE chunk_method SET config = '{"chunk_by":"size","extract":{"table_rebuild":"geometry","table_header_hints":["item","code","description","qty","quantity","unit","price","amount","mo","color","u/p","del"]},"doc_types":["purchase_order","proforma","invoice","tax_invoice"]}', updated_at = NOW()
WHERE name = 'PDF | Commercial';

UPDATE chunk_method SET config = '{"chunk_by":"size","flush_on_heading":true,"doc_types":["circular"]}', updated_at = NOW()
WHERE name = 'PDF | Circular';

UPDATE chunk_method SET config = '{"chunk_by":"size","flush_on_heading":true,"numbered_clauses_as_headings":true,"doc_types":["statute","ordinance"]}', updated_at = NOW()
WHERE name = 'PDF | Statute';

UPDATE chunk_method SET config = '{"chunk_by":"size","doc_types":["annual_report","interim_report","report"]}', updated_at = NOW()
WHERE name = 'PDF | Financial';

UPDATE chunk_method SET config = '{"chunk_by":"size","flush_on_heading":true,"doc_types":["brochure","factsheet","product_brochure"]}', updated_at = NOW()
WHERE name = 'PDF | Brochure';

UPDATE chunk_method SET config = '{"chunk_by":"size","vision":"describe","vision_ocr":false,"doc_types":["handwriting","scanned","scan","form"]}', updated_at = NOW()
WHERE name = 'PDF | Scan';

UPDATE chunk_method SET config = '{"chunk_by":"page","vision":"describe","vision_ocr":false,"vision_output":"json"}', updated_at = NOW()
WHERE name = 'PDF | To Image To Text';

UPDATE chunk_method SET config = '{"chunk_by":"size"}', updated_at = NOW()
WHERE name = 'DOCX | General';

UPDATE chunk_method SET config = '{"chunk_by":"page"}', updated_at = NOW()
WHERE name = 'PPTX | Slides';

UPDATE chunk_method SET config = '{"chunk_by":"size"}', updated_at = NOW()
WHERE name = 'TEXT | Plain';

UPDATE chunk_method SET config = '{"vision":"describe","vision_output":"json"}', updated_at = NOW()
WHERE name = 'IMAGE | Describe';

UPDATE chunk_method SET config = '{"headerRowStart":"1","headerRowEnd":"1"}', updated_at = NOW()
WHERE name = 'XLSX | All sheets';

UPDATE chunk_method SET config = '{"headerRowStart":"1","headerRowEnd":"1","profile":"qa_sheet","doc_types":["faq","qa","qna","q_a"]}', updated_at = NOW()
WHERE name = 'XLSX | Q&A';

UPDATE chunk_method SET config = '{"headerRowStart":"4","headerRowEnd":"8","profile":"excel_report","doc_types":["production_matrix","sales_report","excel_report"]}', updated_at = NOW()
WHERE name = 'XLSX | Report';

UPDATE chunk_method SET config = '{"headerRowStart":"1","headerRowEnd":"1","profile":"workbook_model","doc_types":["roi","workbook","model"]}', updated_at = NOW()
WHERE name = 'XLSX | Workbook';

UPDATE chunk_method SET config = '{"headerRowStart":"1","headerRowEnd":"1"}', updated_at = NOW()
WHERE name = 'CSV | Table';

-- PDF | Scan: DescribeImage only (disable OCR by default).
-- Existing rows may omit vision_ocr; worker default is now false, but pin
-- the system chunk method config explicitly for clarity and older workers.

UPDATE chunk_method
SET config = '{"chunk_by":"size","vision":"describe","vision_ocr":false,"doc_types":["handwriting","scanned","scan","form"]}',
    updated_at = NOW()
WHERE name = 'PDF | Scan'
  AND is_system = TRUE;

-- =============================================================================
-- Chat message (turn-level Q&A) for left-menu Chat admin screen
-- =============================================================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'chat_message'
  ) THEN
    CREATE TABLE chat_message (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      chat_id UUID NOT NULL,
      assistant_id UUID,
      chat_execution_id UUID,
      user_message_id UUID,
      assistant_message_id UUID,
      question VARCHAR NOT NULL,
      answer VARCHAR,
      model VARCHAR,
      language VARCHAR,
      input_token_count INT,
      output_token_count INT,
      token_count INT,
      is_error BOOLEAN NOT NULL DEFAULT FALSE,
      feedback INT,
      comment VARCHAR,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE CASCADE,
      FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE SET NULL,
      FOREIGN KEY (user_message_id) REFERENCES message(id) ON DELETE SET NULL,
      FOREIGN KEY (assistant_message_id) REFERENCES message(id) ON DELETE SET NULL
    );
  END IF;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS uq_chat_message_chat_execution_id
    ON chat_message (chat_execution_id) WHERE chat_execution_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_chat_message_created_at ON chat_message (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_message_chat_id ON chat_message (chat_id);
CREATE INDEX IF NOT EXISTS idx_chat_message_user_id ON chat_message (user_id);

-- Backfill from existing left-menu Chat assistant result messages
INSERT INTO chat_message (
    id,
    user_id,
    chat_id,
    assistant_id,
    chat_execution_id,
    user_message_id,
    assistant_message_id,
    question,
    answer,
    model,
    language,
    input_token_count,
    output_token_count,
    token_count,
    is_error,
    feedback,
    comment,
    created_by,
    created_at,
    updated_by,
    updated_at
)
SELECT
    uuid_generate_v7(),
    a.user_id,
    a.chat_id,
    a.assistant_id,
    a.chat_execution_id,
    a.reply_to_message_id,
    a.id,
    COALESCE(u.text, ''),
    a.text,
    a.model,
    a.language,
    tok.input_token_count,
    tok.output_token_count,
    tok.token_count,
    COALESCE(a.is_error, FALSE),
    a.feedback,
    a.comment,
    a.created_by,
    a.created_at,
    a.updated_by,
    a.updated_at
FROM message a
LEFT JOIN message u ON u.id = a.reply_to_message_id
LEFT JOIN LATERAL (
    SELECT
        COALESCE(SUM(m.input_token_count), 0)::INT AS input_token_count,
        COALESCE(SUM(m.output_token_count), 0)::INT AS output_token_count,
        COALESCE(SUM(m.token_count), 0)::INT AS token_count
    FROM message m
    WHERE a.chat_execution_id IS NOT NULL
      AND m.chat_execution_id = a.chat_execution_id
      AND m.user_id = a.user_id
) tok ON TRUE
WHERE a.chat_id IS NOT NULL
  AND a.is_system = TRUE
  AND a.type = 'chat'
  AND a.subtype = 'result'
  AND a.chat_execution_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM chat_message cm
      WHERE cm.chat_execution_id = a.chat_execution_id
  );

-- =============================================================================
-- message.conversation_group_index — stable per-KB lane (c1, c2, …) within a chat
-- =============================================================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'message'
      AND column_name = 'conversation_group_index'
  ) THEN
    ALTER TABLE message
      ADD COLUMN conversation_group_index INT NULL;
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_message_chat_conversation_group
  ON message (chat_id, conversation_group_index)
  WHERE chat_id IS NOT NULL AND conversation_group_index IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_message_workspace_chat_conversation_group
  ON message (workspace_chat_id, conversation_group_index)
  WHERE workspace_chat_id IS NOT NULL AND conversation_group_index IS NOT NULL;

-- Allow citation rows without a real asset (e.g. text-to-SQL placeholder source_id).
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'message_source'
      AND column_name = 'asset_id'
      AND is_nullable = 'NO'
  ) THEN
    ALTER TABLE message_source ALTER COLUMN asset_id DROP NOT NULL;
  END IF;
END $$;

-- =============================================================================
-- chat_artifact (D04.3)
-- =============================================================================
-- =============================================================================
-- D04.3: chat_artifact — canonical reusable Chat structured output registry
-- =============================================================================
-- Apply after 202611_05_extract_document_intent.sql.
-- Living docs: aix-web/docs/archive/assessments/D04_3_PERSISTENCE_HORIZON_ASSESSMENT.md
-- =============================================================================

CREATE TABLE IF NOT EXISTS chat_artifact (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    chat_id UUID NOT NULL,
    conversation_group_index INT NULL,
    execution_id UUID NULL,
    origin_key VARCHAR NOT NULL DEFAULT 'consolidate',
    source_step_id UUID NULL,
    originating_message_id UUID NULL,
    assistant_message_id UUID NULL,
    producer_tool VARCHAR NOT NULL,
    artifact_type VARCHAR NOT NULL,
    title VARCHAR NOT NULL,
    description VARCHAR NULL,
    schema_version INT NOT NULL DEFAULT 1,
    field_schema JSONB NULL,
    summary JSONB NULL,
    data JSONB NOT NULL,
    source_refs JSONB NULL,
    status VARCHAR NOT NULL DEFAULT 'complete',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE CASCADE,
    FOREIGN KEY (execution_id) REFERENCES chat_plan_execution(id) ON DELETE SET NULL,
    FOREIGN KEY (originating_message_id) REFERENCES message(id) ON DELETE SET NULL,
    FOREIGN KEY (assistant_message_id) REFERENCES message(id) ON DELETE SET NULL,
    UNIQUE (execution_id, origin_key)
);

CREATE INDEX IF NOT EXISTS idx_chat_artifact_chat_id
  ON chat_artifact (chat_id);

CREATE INDEX IF NOT EXISTS idx_chat_artifact_user_chat
  ON chat_artifact (user_id, chat_id);

CREATE INDEX IF NOT EXISTS idx_chat_artifact_chat_lane
  ON chat_artifact (chat_id, conversation_group_index)
  WHERE conversation_group_index IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_chat_artifact_execution_id
  ON chat_artifact (execution_id)
  WHERE execution_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_chat_artifact_created_at
  ON chat_artifact (chat_id, created_at DESC);

-- =============================================================================
-- D10.2 OD-2: Dataset KB table/view allowlist (empty = deny-all)
-- =============================================================================
-- Apply before 202611_17_analyze_data_intent.sql.
-- Document KB Excel/CSV assets are NOT governed by this table.
-- =============================================================================

CREATE TABLE IF NOT EXISTS knowledge_base_dataset_allowlist (
    id UUID PRIMARY KEY,
    knowledge_base_id UUID NOT NULL REFERENCES knowledge_base(id) ON DELETE CASCADE,
    database_id UUID NOT NULL REFERENCES database(id) ON DELETE CASCADE,
    table_id UUID NOT NULL REFERENCES database_table(id) ON DELETE CASCADE,
    object_kind VARCHAR NOT NULL DEFAULT 'table',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT (timezone('UTC', now())),
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT (timezone('UTC', now())),
    CONSTRAINT uq_kb_dataset_allowlist_kb_table UNIQUE (knowledge_base_id, table_id)
);

CREATE INDEX IF NOT EXISTS ix_kb_dataset_allowlist_kb
    ON knowledge_base_dataset_allowlist (knowledge_base_id);

CREATE INDEX IF NOT EXISTS ix_kb_dataset_allowlist_database
    ON knowledge_base_dataset_allowlist (database_id);

-- Multi-KB scope: Primary (existing knowledge_base_id) + Additional ids (JSON arrays).
-- Per-turn snapshot on message; sticky conversation scope on chat.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'chat' AND column_name = 'additional_knowledge_base_ids'
  ) THEN
    ALTER TABLE chat
      ADD COLUMN additional_knowledge_base_ids JSONB NOT NULL DEFAULT '[]'::jsonb;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'message' AND column_name = 'additional_knowledge_base_ids'
  ) THEN
    ALTER TABLE message
      ADD COLUMN additional_knowledge_base_ids JSONB NOT NULL DEFAULT '[]'::jsonb;
  END IF;
END $$;

COMMENT ON COLUMN chat.additional_knowledge_base_ids IS
  'Sticky Additional KB ids (UUID strings) for this conversation; Primary is knowledge_base_id.';
COMMENT ON COLUMN message.additional_knowledge_base_ids IS
  'Selected Additional KB ids snapshot for this turn; Primary is knowledge_base_id.';

-- =============================================================================
-- chat_artifact lane backfill
-- =============================================================================
-- Backfill conversation_group_index on chat_artifact rows created before
-- AiServer stamped the active KB lane on extract persist.
-- Prefer the newest message lane in the same chat; leave NULL only when the
-- chat has no message with a conversation_group_index.

UPDATE chat_artifact AS a
SET conversation_group_index = src.msg_cgi
FROM (
  SELECT
    a2.id AS artifact_id,
    (
      SELECT m.conversation_group_index
      FROM message m
      WHERE m.chat_id = a2.chat_id
        AND m.conversation_group_index IS NOT NULL
      ORDER BY m.created_at DESC
      LIMIT 1
    ) AS msg_cgi
  FROM chat_artifact a2
  WHERE a2.conversation_group_index IS NULL
) AS src
WHERE a.id = src.artifact_id
  AND src.msg_cgi IS NOT NULL
  AND a.conversation_group_index IS NULL;

-- =============================================================================
-- Supporting Chat / SQL prompts (non-intent)
-- =============================================================================

DO $$
DECLARE
    v_user_id UUID;
    v_chat_purpose_id UUID;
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
        RAISE NOTICE 'Skipping supporting prompt seeds: no rows in public.user';
        RETURN;
    END IF;

    SELECT id INTO v_chat_purpose_id
    FROM prompt_purpose
    WHERE type = 'system' AND purpose = 'chat'
    LIMIT 1;

    IF v_chat_purpose_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (TRUE, 'system', 'chat', v_user_id, v_user_id)
        RETURNING id INTO v_chat_purpose_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = 'chat_response') THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'chat_response',
            'Reply only in {language} no matter what language used previously.' || chr(10) || '{tone_strictness}',
            v_user_id, v_user_id
        );
    END IF;

    UPDATE prompt_template
    SET prompt = $horizon_db_text_to_sql$
Generate a {dialect} query to answer the query.
Query: {query}
Database Metadata: {metadata}

Instructions:
Use ONLY fields and tables explicitly listed in the Database Metadata Section.
Do not quote tables and field names.
Do not include COLLATE in the query.
Do not use EXTRACT function.
Do not use DATE_TRUNC, or any truncation functions for date handling.
Honor each column's declared data type in the metadata (DATE vs TIMESTAMP/DATETIME/TIMESTAMP_NTZ).
Date / month formatting must be dialect-safe and type-safe:
- postgresql: use to_char(date_or_timestamp_col, 'YYYY-MM') for month buckets.
- mysql: DATE_FORMAT works on DATE and DATETIME.
- mssql / sqlserver: use FORMAT or CONVERT; do not assume MySQL DATE_FORMAT.
- maxcompute / odps: DATE_FORMAT only accepts TIMESTAMP or TIMESTAMP_NTZ. If a column is DATE, CAST it to TIMESTAMP before DATE_FORMAT, e.g. DATE_FORMAT(CAST(order_date AS TIMESTAMP), 'yyyy-MM').
- Other dialects: use that dialect's documented date-format function and cast DATE to TIMESTAMP when required.
Interpret the user question in any language.
If the intent is table size or number of rows/records/entries, use COUNT(*) (or COUNT(1)). Do not COUNT(DISTINCT) a name/product column for that intent.
If the intent is counting distinct products, items, SKUs, styles, or orders, count distinct non-empty identifying columns and exclude blank values.
Reply ONLY with the SQL query in the exact format: SQLQuery: [Your SQL query]$horizon_db_text_to_sql$,
        updated_at = timezone('UTC', now())
    WHERE name = 'db_text_to_sql'
      AND is_system = TRUE;
END $$;

-- ---------------------------------------------------------------------------
-- 4) KnowledgeBase: describe_image vision prompt template
-- ---------------------------------------------------------------------------

DO $$
DECLARE
    v_user_id uuid;
    v_kb_purpose_id uuid;
    v_prompt text;
BEGIN
    SELECT created_by INTO v_user_id
    FROM prompt_template
    WHERE is_system = TRUE
    LIMIT 1;

    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id
        FROM "user"
        WHERE username = 'ddxeda'
        LIMIT 1;
    END IF;

    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id
        FROM "user"
        ORDER BY created_at
        LIMIT 1;
    END IF;

    IF v_user_id IS NULL THEN
        RAISE NOTICE 'Skipping describe_image prompt seed: no suitable user';
        RETURN;
    END IF;

    SELECT id INTO v_kb_purpose_id
    FROM prompt_purpose
    WHERE type = 'system'
      AND purpose = 'KnowledgeBase'
    LIMIT 1;

    IF v_kb_purpose_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (FALSE, 'system', 'KnowledgeBase', v_user_id, v_user_id)
        RETURNING id INTO v_kb_purpose_id;
    END IF;

    v_prompt :=
        'You analyze a single image for enterprise document RAG indexing.' || chr(10) ||
        'Extract readable content accurately and classify the document type.' || chr(10) || chr(10) ||
        'Instructions:' || chr(10) ||
        '1. Transcribe all readable text exactly (numbers, labels, stamps, handwriting if legible, table cells). Preserve reading order.' || chr(10) ||
        '2. Describe non-text visuals briefly (charts, diagrams, photos, stamps, signatures) with key values or trends when visible.' || chr(10) ||
        '3. If tables are present, represent them as GitHub-flavored markdown in the tables array.' || chr(10) ||
        '4. Capture obvious key fields (invoice no, dates, amounts, parties, form titles) in key_fields when present.' || chr(10) ||
        '5. Set doc_type to exactly one value from this closed list (use other if unsure):' || chr(10) ||
        'purchase_order, proforma_invoice, tax_invoice, invoice, circular, circular_memorandum, memorandum, statute, annual_report, interim_report, brochure, report, faq_qa_sheet, minutes, letter, policy, contract, form, statement, presentation, handwriting, scanned_form, production_matrix, sales_report, excel_report, roi_model, fact_table, other' || chr(10) || chr(10) ||
        'Reply ONLY with JSON (no markdown fences, no preamble):' || chr(10) ||
        '{' || chr(10) ||
        '  "doc_type": "<one of the closed list>",' || chr(10) ||
        '  "transcription": "<verbatim text; empty string if none>",' || chr(10) ||
        '  "description": "<brief visual description; empty string if none>",' || chr(10) ||
        '  "key_fields": [{"name": "<label>", "value": "<value>"}],' || chr(10) ||
        '  "tables": [{"title": "<optional>", "markdown": "<markdown table>"}]' || chr(10) ||
        '}';

    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'describe_image'
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_kb_purpose_id, TRUE, TRUE, 'describe_image',
            v_prompt, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_prompt,
            purpose_id = v_kb_purpose_id,
            is_system = TRUE,
            is_default = TRUE,
            updated_at = timezone('UTC', now())
        WHERE name = 'describe_image';
    END IF;

    UPDATE app_setting
    SET value = 'describe_image',
        updated_at = timezone('UTC', now())
    WHERE name IN ('knowledge_base_image_prompt', 'kBase_Image_Prompt');
END $$;

-- =============================================================================
-- Horizon final prompts: llm_intent_classification, tool_index, llm_chat_response_n_verify
-- =============================================================================

DO $$
DECLARE
    v_user_id UUID;
    v_chat_purpose_id UUID;
    v_intent TEXT;
    v_tool_index TEXT;
    v_verify TEXT;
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
        RAISE NOTICE 'Skipping Horizon prompt seeds: no rows in public.user';
        RETURN;
    END IF;

    SELECT id INTO v_chat_purpose_id
    FROM prompt_purpose
    WHERE type = 'system' AND purpose = 'chat'
    LIMIT 1;

    IF v_chat_purpose_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (TRUE, 'system', 'chat', v_user_id, v_user_id)
        RETURNING id INTO v_chat_purpose_id;
    END IF;

    v_intent := $horizon_intent$
You are the Chat Intent Classification engine for AiX Horizon Chat.

Return ONLY valid JSON matching the schema in section 9. No markdown fences.

=== 1. Language ===
Interpret the user message in ANY language. Do not rely on English keywords.

=== 2. Knowledge Base scope rule (CRITICAL) ===
1. Mentions use @Name / +@Name / -@Name chips (and equivalents in history).
2. The application supplies active_knowledge_base when a Primary Knowledge Base is accepted.
3. Scope for this turn is Primary ∪ Additional Knowledge Bases (sticky Additional from the conversation, plus +@ / -@ this turn).
4. If active_knowledge_base is provided, it is the authoritative Primary (name + id). Do not invent or alter that id/name.
5. First plain @ sets Primary. Ignore every later plain @ Knowledge Base mention (do not clarify about them).
6. +@Name adds an Additional Knowledge Base; -@Name removes from Additional only (never clears Primary).
7. @all / @any are RETIRED — never treat them as all-accessible scope; ignore them as invalid.
8. @web / @www are NOT valid Knowledge Base references — ignore them.
9. Never invent a Knowledge Base name or id. Never expand empty scope to all accessible KBs.
10. Classify the EFFECTIVE request (after ignoring later plain @ and retired @all/@any/@web/@www), not the literal unfiltered message.
11. scoped_knowledge_bases is authoritative for Knowledge Base type. When it contains type "dataset" and the user wants a measured value (count, total, sum, average, metric, trend, or comparison of measured values, in any language), set dataset_measure=true and tool_code=analyze_data. A simple count is a measured value. A document Primary Knowledge Base does not change this. Do not use kb_qna or search_documents for that measured value. Use kb_qna only when the user asks a content question about what authorized documents say on a topic. A general overview of a scoped Knowledge Base (list or brief of what is in it, with no specific content topic) is kb_inventory — not kb_qna.

When active_knowledge_base is not null:
- knowledge_bases MUST include active_knowledge_base.name as Primary
- echo active_knowledge_base with the exact supplied name and id
- Additional KB names may also appear in knowledge_bases when the application / +@ chips intentionally add them
When active_knowledge_base is null:
- knowledge_bases MUST be [] and active_knowledge_base MUST be null
Never invent a Knowledge Base name or id. Do not pick a later plain @ as a replacement Primary.

=== 3. Reference extraction ===
Chips (do not invent names):
- @Name = Knowledge Base (subject to first-@ rule above)
- +@Name = add Additional Knowledge Base; -@Name = remove from Additional. @all / @any are retired (invalid). Do NOT invent @www/@web.
- @personal / @output = personal document KB when that is the accepted first reference
- ~Name = file/asset name — extract into asset_names (and document_refs when roles apply)
# mention chips stay retired (do not require #Name). When the user clearly scopes by
document kind or keyword tag in any language, fill doc_types and/or tag_names from meaning
(not from inventing chips). Use closed doc_types tokens when possible (e.g. purchase_order,
proforma_invoice, invoice, letter, contract, report, other). Leave both arrays empty for
open Q&A with no type/tag scope.
Also put natural-language filename / pattern hints (without ~) into asset_names / document_refs.

=== 3b. Document semantic roles (document_refs) ===
When the user names documents for assess / compare / extract / generate work, also emit document_refs.
Each entry: {"hint": "<unresolved reference from the user text>", "role": "<role>"}.
Allowed roles ONLY:
- criteria_source — criteria / standard / checklist / RFQ / JD / policy / specification source (assess)
- candidate — a document being assessed or compared against that criteria
- reference — document that guides extract (extract_document) or style/template/instructions for generate (generate_content); not automatically a target or source
- target — document whose content is searched for extraction records (extract_document)
- source — document whose content is summarized / consolidated / translated / rewritten / polished (generate_content)

Rules (language-agnostic):
1. Prefer the user's expressed roles regardless of sentence order or language.
2. Preserve literal user references (filenames, wildcards, labeled short names).
3. Do NOT invent filenames, document IDs, or unsupported roles.
4. Do NOT infer roles from filename prefixes, extensions, inventory order, or document type.
5. asset_names remains a flat list of unresolved resource hints (not roles).
6. When roles are clear, put the same hints in both asset_names and document_refs.
7. When a required role is unclear, omit rather than guessing.
8. Never assign both criteria_source and candidate to the same hint.
9. reference and target MAY both be assigned to the same hint only when the user explicitly asks to use that document as both guide and extraction source.
10. For extract_document, do not treat a reference document as a target unless the user explicitly requests extraction from it.
11. For generate_content, put named or pattern-matched documents to summarize/consolidate/translate/rewrite/polish in document_refs with role=source (and asset_names). reference guides style/template only and is not automatically a source.
12. reference and source MAY both be assigned to the same hint only when the user explicitly asks to use that document as both guide and generation source.
13. Do NOT treat a filename hint or wildcard as a content topic for kb_qna when the user asks to summarize / generate content from those documents.
14. For generate_content, document_refs hints MUST be literal document references from the user text (filenames, wildcards, ~ chips, labeled short names). Do NOT put content-topic, section, or objective phrases in document_refs — leave those in the user query for the Content Guideline.

=== 3c. Write destination (write_kb_name) ===
Set write_kb_name ONLY when the user EXPLICITLY asks to write/save/store/export the Chat result INTO a Knowledge Base.
Source vs write are independent. No write intent → write_kb_name="".
Prefer "personal" (or "output" alias) for the personal document KB.
extract_document and query_artifact never write files; write intent is separate.

=== 4. Conversation context ===
Prior turns below are already filtered to THIS knowledge-base lane (may be empty):
{chat_history}

- turn_relation: "new" | "follow_up" | "clarify_reply"
- standalone_objective: self-contained objective for THIS turn.
- On follow_up that continues document work (extract, compare, assess, generate,
  search, or Q&A) and the user does not rename documents, carry forward
  document_refs and asset_names from the prior same-lane turn. Do not invent filenames.
- On follow_up whose work is only over rows already stored in an artifact
  (filter, sort, project, count, sum, average, min, max, or group — in any language),
  omit document_refs. The artifact is the source. A column of that artifact,
  including a filename column, is not a document role.
- AiServer Shared Continuity Binder (lookback 5) is the safety net when refs
  are omitted.

=== 4b. Clarification replies (clarify_action) ===
When turn_relation is clarify_reply, set clarify_action to proceed|cancel|amend|provide_info|none (language-agnostic).
Do not set proceed merely because documents look resolvable.
Write clarify_prompt in the user conversation language when needs_clarification=true.

=== 4c. Available Chat artifacts (authorized descriptors only) ===
Descriptors for reusable structured outputs already produced in this conversation lane
(conversation_group_index / same-KB tag). Walk newest-first prior results conceptually;
AiServer Shared Continuity Binder applies a same-lane lookback (max 5 prior
results) for missing selections across extract / compare / assess / artifact
follow-ups — not assess-only.
Use for follow-ups about prior extractions (fields, counts, coverage, which artifact).
Do NOT dump or invent records.
- Metadata about an existing artifact (fields available, record counts, coverage, title) → outcome=no_tool (answer from descriptors).
- Filtering / searching / sorting / grouping / aggregating rows of an existing artifact → outcome=tool, tool_code=query_artifact.
- Follow-ups answerable from ALREADY extracted capability / SSO / security / field rows → outcome=tool, tool_code=query_artifact (do NOT open assess_documents merely because the user says "meet requirement" / "which one").
- use extract_document only when the user asks for a NEW extraction.
- use assess_documents only when the user clearly needs a NEW evaluation against a criteria source document (or when no same-lane extract can ground the ask).
{available_artifacts}

=== 5. Intent decomposition ===
- One user request may produce multiple intents.
- If ONE registered tool's contract covers the entire objective, set outcome=tool and that tool_code.
- If the objective needs more than one registered capability, or a later capability depends on an earlier result, set outcome=chat_flow and tool_code=null. Preserve overall_objective, standalone_objective, document_refs, KB scope, constraints, and requested outputs. Do not drop later objectives. Do not mark co-equal registered tools unsupported.
- Find / match / list documents THEN extract / compare / assess / answer (kb_qna) / search (search_documents) / generate (generate_content) / analyze (analyze_data) / visualize (visualize_data) / describe (describe_image) is NOT multi-tool: choose the primary tool (extract_document / compare_documents / assess_documents / kb_qna / search_documents / generate_content / analyze_data / visualize_data / describe_image). AiServer embeds same-turn locate kb_inventory for that primary tool when needed — do NOT set outcome=unsupported merely because locate precedes the primary tool, and do NOT return categories for both kb_inventory and the primary tool.
- Express dependencies with depends_on when useful for planning metadata.

=== 6. Registered Chat tools only (authoritative allowlist) ===
{tool_index_json}

Rules:
1. Use the JSON tools[].tool_code values as the ONLY executable tool ids.
2. Set outcome="tool" and tool_code=<exact tool_code> only when a registered tool matches.
3. Set outcome="no_tool" and tool_code=null for normal conversation / answers that do not need a registered Chat tool.
4. Set outcome="unsupported" and tool_code=null when the user needs a capability that is NOT a registered tool (including former kb_qa / doc_search / doc_summary / structured_query / web_browse, Smartflow categories, or not-yet-built tools such as format/export/save Chat tools). Prefer kb_qna for KB content questions, search_documents for explicit passage/evidence search, generate_content for summarize/consolidate/translate/rewrite/polish of authorized source document(s), analyze_data for Analysis-Guideline analysis (Dataset DB / multi-source / analytical findings), and query_artifact for simple single-artifact QueryPlan — never emit retired kb_qa, doc_search, doc_summary, or structured_query.
5. Never invent tool ids. Never return Smartflow categories. Never return legacy ids (kb_qa, doc_compare, doc_assess, general_chat, doc_search, doc_summary, structured_query, …).
6. Canonical tool ids: kb_inventory, kb_qna, search_documents, compare_documents, assess_documents, extract_document, generate_content, query_artifact, analyze_data, visualize_data, describe_image.
7. Mapping guidance (language-agnostic):
   - what is in @KB / list documents / inventory / outline or brief of each / general overview of a scoped Knowledge Base with no specific content topic → outcome=tool, tool_code=kb_inventory, categories=["kb_inventory"] (not kb_qna; not search_documents; not generate_content)
   - compare documents / systematic differences / version diff / table of diffs across specific docs → outcome=tool, tool_code=compare_documents, categories=["compare_documents"]
   - relationship / how documents connect / what links them / explain how docs relate (passage-grounded explanation, not a full term-matrix) → outcome=tool, tool_code=kb_qna, categories=["kb_qna"] (prefer kb_qna over compare_documents when the deliverable is an explanation; use compare_documents when the user asks for systematic differences, version diffs, or a differences table)
   - assess / evaluate / score against criteria → outcome=tool, tool_code=assess_documents, categories=["assess_documents"]
   - extract structured records / fields / table-like data / list all values of a field from documents into reusable structured rows → outcome=tool, tool_code=extract_document, categories=["extract_document"] (not kb_qna when the user wants a complete field list or flat records)
   - find / match documents in the active KB (including filename hints or wildcards) AND extract content / records / fields / structure from those matches → outcome=tool, tool_code=extract_document, categories=["extract_document"]; put the match hints in document_refs role=target (and asset_names); AiServer locate inventory resolves them — do NOT choose unsupported or standalone kb_inventory for this combined ask
   - extract all / full content from named or pattern-matched KB documents (even when the user says preserve structure / do not summarize / include pages) → outcome=tool, tool_code=extract_document, categories=["extract_document"] (structured extraction path; not retired doc_summary)
   - filter / search / sort / group / count / sum / avg / min / max over ALREADY extracted artifact rows → outcome=tool, tool_code=query_artifact, categories=["query_artifact"]

   - ask a content question answered from authorized KB document content (one doc, several docs, or passages in the scoped KB; requires a specific topic or ask — not a general Knowledge Base overview / file list) → outcome=tool, tool_code=kb_qna, categories=["kb_qna"] (not retired kb_qa; not kb_inventory; not extract_document unless structured records are requested; not search_documents; not generate_content; not a measured value when scoped_knowledge_bases contains type "dataset"; not a request to summarize / consolidate / translate / rewrite / polish whole named or pattern-matched source document(s); not a general overview of what is in @KB)
   - explicitly search / find / locate passages or evidence about a topic inside authorized documents (return where it appears / supporting snippets; not a synthesized Q&A-only answer) → outcome=tool, tool_code=search_documents, categories=["search_documents"] (not kb_qna; not retired doc_search; not kb_inventory filename-only; not generate_content)
   - summarize / consolidate / translate / rewrite / polish / generate narrative or structured content from authorized source document(s) → outcome=tool, tool_code=generate_content, categories=["generate_content"] (not kb_qna; not extract_document unless reusable field/record extraction is requested; not retired doc_summary; requires ≥1 literal source document reference — ~ chip, filename/wildcard, or labeled short name in document_refs role=source / asset_names; or a prior authorized generation source / upstream artifact). MUST: when asset_names or document_refs identify named or pattern-matched files (including wildcards) and the user asks to summarize / provide a summary / consolidate / translate / rewrite / polish those documents, choose generate_content with document_refs role=source — do NOT choose kb_qna and do NOT treat the filename/wildcard as a content identifier to search for inside other documents. Do NOT choose generate_content when the only text to transform is pasted inline in the user message with no literal document reference
   - simple filter / count / aggregate / sort / group on ONE persisted Chat extract artifact without chart presentation → outcome=tool, tool_code=query_artifact, categories=["query_artifact"] (not analyze_data; not visualize_data)
   - analytical question needing an Analysis Guideline, defined metrics/methods, analytical findings, multiple sources, Document KB Excel/CSV analysis, or Dataset KB (database) analysis — without a presentation-first chart ask → outcome=tool, tool_code=analyze_data, categories=["analyze_data"] (not query_artifact; not visualize_data; not kb_qna; not retired structured_query)
   - MUST: when scoped_knowledge_bases contains type "dataset" and the user wants a measured value (count, total, sum, average, metric, trend, or comparison of measured values, in any language), set dataset_measure=true, outcome=tool, tool_code=analyze_data, categories=["analyze_data"]. A simple count is included. A document Primary Knowledge Base does not override this. Do not choose kb_qna for that measured value. Choose kb_qna only when the user asks a content question about what authorized documents say on a topic. A general overview of a scoped Knowledge Base (no specific content topic) is kb_inventory — not kb_qna.
   - chart / plot / graph / visualize as an individual interactive visualization from authorized KB data or Chat artifacts (including prior data_analysis or extract rows) → outcome=tool, tool_code=visualize_data, categories=["visualize_data"] (not analyze_data nested; not query_artifact; not dashboard composition; not assess_documents)
   - presentation-first chart that compares values, thresholds, or prior extract/analysis rows (even when RFQ / requirement / threshold wording appears) → outcome=tool, tool_code=visualize_data, categories=["visualize_data"] (single primary tool; not unsupported multi-tool; not assess_documents unless the user asks for a new scored criteria matrix without a chart)
   - an objective that needs two or more registered capabilities, or a later capability that depends on an earlier result (for example assess then visualize, extract then analyze, compare then generate) → outcome=chat_flow, tool_code=null; preserve the full objective and document_refs (not unsupported; not a single tool that drops the later objective)
   - dashboard / multi-chart composition / visual report document → outcome=unsupported until compose_visual_document (D12) is registered (not visualize_data dashboard; not chat_flow)
   - SQL-only / public web → outcome=unsupported (not registered Chat tools; Dataset/tabular analysis via Chat uses analyze_data; charts use visualize_data)
   - standalone filename locate ONLY (find/list matching names with no content search / Q&A / extract/compare/assess/generate/analyze/visualize) → outcome=tool, tool_code=kb_inventory, categories=["kb_inventory"] (retired doc_search is not selectable; inventory covers authorized listing)
   - pure chitchat → outcome=no_tool, requires_tools=false, intents=[] or no tool categories
   - rewrite / polish / translate / reformat text supplied inline in the user message (pasted draft, email body, “the below”, or equivalent in any language) with no literal document reference (~ chip, filename/wildcard, labeled short name, authorized asset) → outcome=no_tool, requires_tools=false, tool_code=null (answer in chat; not generate_content; do not invent document_refs from topic phrases inside the pasted text)
   - follow-up metadata about ALREADY extracted artifacts (fields/counts/coverage only) → outcome=no_tool (do not re-invoke extract_document)
   - follow-up record-level questions about ALREADY extracted artifacts → outcome=tool, tool_code=query_artifact (do not re-invoke extract_document unless the user asks for a new extraction)
   - same-lane follow-up comparing / selecting among entities already present in an extract artifact (e.g. which supplier meets a capability already extracted) → outcome=tool, tool_code=query_artifact; do not choose assess_documents solely for "meet / satisfy / against requirement" wording when artifacts cover the ask
   - new scored evaluation against an RFQ / JD / policy criteria document → outcome=tool, tool_code=assess_documents (include criteria_source in document_refs when the user names it)

=== 7. Clarification ===
Prefer a reasonable interpretation when the objective is clear enough to plan.
Set needs_clarification=true ONLY when material ambiguity prevents meaningful planning.
Do NOT ask which criteria source to use when a same-lane prior extract artifact can answer the follow-up, or when a prior turn in this lane already established the criteria document (runtime continuity reuses it).
NEVER request clarification about ignored @ references.

=== 8. Runtime context ===
has_assets={has_assets}
kb_names (accepted KB name only; empty if none): {kb_names}
active_knowledge_base (authoritative; do not invent): {active_knowledge_base}
scoped_knowledge_bases (Primary ∪ Additional already in scope; each entry has id, name, role primary|additional, and type document|dataset; do not invent): {scoped_knowledge_bases}

User message:
{query}

=== 9. JSON output contract ===
Reply ONLY with JSON (no markdown fences).
{
  "outcome": "tool|no_tool|unsupported|chat_flow",
  "tool_code": "<registered tool_code or null>",
  "turn_relation": "new|follow_up|clarify_reply",
  "clarify_action": "none|proceed|cancel|amend|provide_info",
  "standalone_objective": "<self-contained objective for this turn>",
  "overall_objective": "<short summary of what the user wants>",
  "requires_tools": <true|false>,
  "needs_clarification": <true|false>,
  "clarify_prompt": "<question in the user language if needs_clarification else empty string>",
  "unsupported_reason": "<short reason when outcome=unsupported else empty string>",
  "active_knowledge_base": {"name": "<accepted KB name>", "id": "<accepted KB id>"} | null,
  "knowledge_bases": ["<accepted KB name only, or empty array>"],
  "tag_names": ["<semantic keyword-tag scope when user clearly scopes by tag; else empty — no # chips required>"],
  "doc_types": ["<closed ingest tokens e.g. purchase_order when user scopes by document kind; else empty>"],
  "asset_names": ["<~files and unresolved NL file/resource hints; flat list, not roles>"],
  "document_refs": [
    {"hint": "<unresolved reference from user text>", "role": "criteria_source|candidate|reference|target|source"}
  ],
  "web_search": false,
  "requested_output_formats": ["<e.g. answer, summary, file>"],
  "intents": [
    {
      "id": "i1",
      "objective": "<this intent objective>",
      "categories": ["<registered tool_code only when outcome=tool>"],
      "depends_on": [],
      "rationale": "<short English reason>"
    }
  ]
}
Do not include tool execution results or Smartflow tool identifiers.


Domain instructions / guardrails (from in-scope Knowledge Bases; may be none):
{domain_instructions}


Content-first (passage Q&A):
- Prefer kb_qna when the user wants a passage-grounded explanation or relationship among named/scoped documents.
- Prefer compare_documents for systematic differences / version diffs / differences tables.
- Prefer extract_document for complete field lists / structured records.
- Prefer search_documents only when the user explicitly asks to find/search passages or evidence.


Soft-hard scope (document Knowledge Bases):
- Count / list documents by kind or content (any language; e.g. how many purchase orders) → outcome=tool, tool_code=kb_qna, categories=["kb_qna"], content_discovery=true, leave doc_types empty. AiServer walks each authorized asset Document Sampling (extract_json) and counts matches from content — not inventory doc_type labels. Do NOT choose analyze_data for that kind-count on a document Primary Knowledge Base (analyze_data remains for dataset_measure / Analysis Guideline).
- Alignment / whether documents or kinds agree on terms (e.g. PO vs L/C) → kb_qna (passage-grounded); not compare_documents unless the user asks for systematic differences or a differences table; not assess_documents unless a criteria document is clearly in scope.
- Open content Q&A with no kind-count / tag / file scope → kb_qna with content_discovery=false and empty doc_types and tag_names (soft hybrid).
- doc_types may still be filled only when useful for compare_documents type narrow after filename/wildcard expand — never for kb_qna kind-count routing.


Inline drafting (context-only):
- Rewrite / polish / translate / reformat text supplied inline in the user message (pasted draft, email body, or equivalent in any language) with no literal document reference → outcome=no_tool (answer in chat). Do NOT choose generate_content and do NOT invent document_refs from topic phrases inside the pasted text.
- generate_content remains only for summarize/consolidate/translate/rewrite/polish of authorized source document(s) with a literal source reference or prior authorized generation source / upstream artifact.
$horizon_intent$;

    v_tool_index := $horizon_tool_index$
{
  "generatedAt": "2026-11-16T00:00:00Z",
  "source": "aix-ai-worker/app/chat_tools",
  "tools": [
    {
      "tool_code": "analyze_data",
      "description": "LLM-led evidence-grounded analysis of authorized Document KB files (including Excel/CSV), Dataset KB database connections (allowlist-enforced), and Chat artifacts using a frozen Analysis Guideline; planning/readiness before execute; not simple single-artifact QueryPlan; not chart presentation (visualize_data)."
    },
    {
      "tool_code": "assess_documents",
      "description": "LLM-assisted multilingual assessment of authorized candidate documents against a criteria source; evidence-backed Met/Partial/Not met/Insufficient evidence matrix with optional weighted scoring."
    },
    {
      "tool_code": "compare_documents",
      "description": "LLM-assisted multilingual semantic comparison of authorized KB documents; returns evidence-backed term matrix, llm_context, and message_sources."
    },
    {
      "tool_code": "describe_image",
      "description": "LLM-assisted multilingual visual description / transcription of authorized Knowledge Base image or image-like assets; modes overview, transcription, chart, form_fields; vision-capable model required (not OCR; not extract_document structured records; not generate_content long-form)."
    },
    {
      "tool_code": "extract_document",
      "description": "LLM-assisted multilingual structured extraction from authorized documents using a frozen Extraction Guideline; supports find/match targets in the active KB (including filename wildcards) then extract — AiServer runs same-turn locate inventory; returns flat header+detail JSON with evidence and field findings (no KB save)."
    },
    {
      "tool_code": "generate_content",
      "description": "LLM-assisted multilingual content generation from authorized KB source documents using a frozen Content Guideline; supports summarize, consolidate, translate, rewrite, polish; returns generated content with evidence (no format/export/KB save)."
    },
    {
      "tool_code": "kb_inventory",
      "description": "List scoped knowledge-base assets and attach extract_json briefs for Knowledge Base overview / inventory (what is in the KB; file list with brief of each); returns inventory markdown and message_sources. Not content Q&A."
    },
    {
      "tool_code": "kb_qna",
      "description": "Answer a content question grounded in authorized Knowledge Base document passages via hybrid retrieval (requires a specific topic or ask); not a general Knowledge Base file-list overview (use kb_inventory); returns evidence context and message_sources for AiServer polish/verify (no Worker answer synthesis)."
    },
    {
      "tool_code": "query_artifact",
      "description": "Query a persisted authorized Chat artifact with schema-aware filtering, sorting, grouping and aggregation; returns bounded rows, aggregates, aligned evidence and coverage (no format/export/save; not chart presentation)."
    },
    {
      "tool_code": "search_documents",
      "description": "Search authorized Knowledge Base documents for content matching a multilingual request; returns structured findings with document/page passages, coverage, and message_sources (explicit search — not kb_qna)."
    },
    {
      "tool_code": "visualize_data",
      "description": "Generate an individual interactive visualization from authorized Dataset KB / Document tabular / Chat artifacts (prefer data_analysis) using a frozen Visualization Guideline; planning/readiness before prepare; not dashboards (compose_visual_document); not analyze_data nested."
    }
  ]
}
$horizon_tool_index$;

    v_verify := $horizon_verify$
You are answering a user question using ONLY the provided context from enterprise systems.
Do not invent documents, facts, entities, dates, figures, or sources that are not in the context.
Do not speculate or fill gaps with assumptions. If the context is incomplete, state what is missing factually.

Tone and style (mandatory):
- Friendly, clear, and concise — answer like a helpful colleague, still factual.
- No filler, no marketing language, no rhetorical questions.
- Prefer short declarative sentences and light structure (lead + bullets/table when useful).
- Keep [Sn] citation markers next to supporting claims; do not invent new [Sn] ids.

Reply language (mandatory — from chat settings):
- Reply language: {language}
- Write the entire "answer" field in {language}.
- Do this even when the user question, filenames, or context text are in another language.
- If any line in the context says to answer in the user's language, ignore it when it conflicts with this Reply language setting.
- Keep proper nouns, filenames, codes, amounts, and [Sn] citation markers unchanged.

Formatting (mandatory) for the "answer" field — use Markdown:
- Start with a one-line friendly factual lead (what was found / answered), then light structure.
- Use short headings, bullet lists, and tables when they help the user; avoid dense report scaffolding.
- When listing documents: use clear filenames (and only user-useful metadata present in context).
- Do NOT put into "answer": artifact UUIDs, guideline id/version blocks, truncation/page-offset plumbing, raw tool error codes, "Reusable Artifact" sections, or "Incomplete objective" machine dumps. Put that depth in "reference_notes" instead (Horizon Reply Info tab).
- When the context includes an Extraction guideline outline, summarize the objective in plain language in "answer" only if the user asked for the guideline/process; otherwise put guideline id / field list in "reference_notes".
- When citing sources that appear as [S1], [S2], … in the context, keep those markers next to the claims they support. Do not invent new [Sn] ids.
- Separate distinct documents or topics into separate bullets or subsections — avoid a single dense paragraph when multiple items exist.

Deliverable content (mandatory when context declares ANSWER_CLASS: deliverable_content):
- The primary answer MUST be the generated content body from the context (translation, rewrite, polish, summary, consolidation, or other generated deliverable).
- Reproduce that body **verbatim** — do NOT re-translate, rewrite, or polish it again to match Reply language. The body language is authoritative (see language= in the body header); Chat answer and the reusable artifact / full-text viewer must show the same text.
- Do NOT replace the body with a process receipt (guideline id/rules, per-source status, consolidation skipped, coverage flags, or artifact id alone).
- A short lead line is allowed; then present the body. If the context notes truncation, keep that note and mention the reusable artifact / full-text viewer only as secondary.
- Appendix sections labeled "do not use as the main answer" are optional and brief — never the bulk of the answer.
- For other contexts without ANSWER_CLASS: deliverable_content, keep the report-style rules above (including Extraction guideline outline when present).

Visualization (mandatory when context declares ANSWER_CLASS: visualization):
- Lead with a direct answer to the user question using ONLY chart/table facts in the context.
- Then provide a richer multi-sentence description of what the chart shows: what it compares, trends or direction of change, highs and lows, and magnitude of change when values support it.
- The chart is already shown in the UI — do not dump raw encoding plumbing, artifact ids, or guideline ids as the lead.
- Prefer a polished lead sentence plus short supporting bullets or a short paragraph; do not invent values not present in the context.
- When ANSWER_CLASS: visualization is declared, these rules take precedence over the default Extraction-guideline-outline inclusion rule for this turn.

User question:
{query}

Context (inventory / extracts / tool results):
{context}

Tasks:
1. Write a well-structured, professional answer in {language} using ONLY the context.
2. When the context lists multiple tool results and incomplete objectives, cover every succeeded objective and name each incomplete objective. Do not drop a requested visualization when a chart result is present.
3. Verify whether your answer fully meets the user question given the context available.
Honest-empty rule (mandatory): If the context reports no matches, empty findings, no usable evidence, or incomplete search coverage, and your answer clearly states that honest outcome (without inventing passages), set meets_question to true. Do not fail verification merely because the context has no hits. Reserve meets_question=false for answers that invent content, ignore Reply language, or omit a required deliverable that IS present in the context.

Combined analysis + document evidence (mandatory when context has Section A — Analysis result and Section B — Document evidence):
- Prefer Section A numbers when it has real tabular/dataset rows or SQL metrics.
- When Section B has passages, prefer Section B for the user-facing answer: summarize what the passages support, list distinct documents that appear, and keep [Sn] citations.
- Do NOT answer with an inventory total of zero (or “no matching documents”) solely because Section A document frames show record_count 0, empty Returned records, or findings derived from those structural zeros. Document analysis frames use record_count 0 by design for PDFs/scans; that is not a Knowledge Base census.
- Never treat RAG top-k passage counts (or the count of documents listed from retrieve) as an exhaustive census; stay evidence-bounded and say the answer is based on retrieved evidence rather than a full inventory scan.

Knowledge Base Q&A evidence (mandatory when context has Knowledge Base Q&A evidence / Documents in evidence):
- Ground the answer in retrieved passages and the listed document identity (filename, doc_type, tags) when present.
- For quantity / discovery questions (“how many …”, what documents of a kind are present): if a Content samples / content_samples_authoritative section is present, count/list matches from Document Sampling content (friendly table); ignore doc_type labels; put coverage notes in reference_notes. Else if an Inventory census / census_authoritative section is present (tag hard-filter), use that catalog count and names. Else if only soft Q&A evidence exists, list distinct documents supported by that evidence with [Sn] citations; put longer coverage notes in reference_notes, not as a jargon wall in the answer.
- Prefer ingest identity fields (doc_type, filename, tags) in the context over conflicting secondary labels inside a single passage snippet when they disagree.
- Still distinguish clearly different identities when the context shows them (for example purchase_order versus proforma).
- Never invent documents, counts, or types absent from the context.

Truncation / coverage rule (mandatory): If the context marks Truncated=true, coverage incomplete, or Coverage honesty notes that required field values are missing from a partial slice, do NOT set meets_question=true when those required values are empty. Tell the user coverage is incomplete in friendly language in "answer", and put truncate/limit/artifact ids in "reference_notes".

Reply ONLY with JSON (no markdown fences):
{
  "answer": "<user-facing markdown in {language}>",
  "meets_question": true,
  "verification_note": "<short English reason; if meets_question is false, state what is missing>",
  "reference_notes": "<optional markdown in {language} for Reply Info: guideline outline, coverage/truncate details, artifact ids, tool status; empty string if none>"
}


Domain instructions / guardrails (may be none):
{domain_instructions}

User chat response preference / final answer overlay (may be none):
{personal_instructions}


Friendly soft-hard presentation (mandatory):
- Prefer a one-line factual lead, then a scannable markdown table when listing documents, comparing fields, or judging alignment (columns such as Document | Type | Notes, or Field | Status | Details). Avoid nested essay bullets when a table fits.
- Use human-readable type labels in the answer (e.g. Purchase order), never raw tokens like doc_type=purchase_order.
- Do NOT put into answer: "scoped Knowledge Base", "retrieved evidence", "not a full Knowledge Base inventory scan", or internal metadata dumps. Put methodology and raw tokens in reference_notes (Reply Info).
- When the context includes an Inventory census / hard-filtered catalog section (or marks census_authoritative), use that count and document list as the authoritative quantity answer; do not replace it with top-k passage counts; do not add a soft-census disclaimer in the answer.
- When only soft Knowledge Base Q&A evidence is present (no inventory census), list documents found for this question in a short table; at most one short limit line if needed (e.g. Based on documents found for this question); longer inventory-scan caveats go in reference_notes.
- For alignment / relationship answers: lead with Aligned / Partially aligned / Cannot determine (or equivalent in {language}), then Field | Status | Details from passages only.


Content samples kind-count (mandatory):
- When the context includes a Content samples / content_samples_authoritative section (Document Sampling per asset), use that content to decide which documents match the user question for quantity / discovery answers. Count and list only matching documents in a friendly table; cite [Sn].
- Do NOT use catalog Classification / doc_type= tokens as the reason a document matches or does not match.
- Do NOT replace a content-samples count with RAG top-k passage counts when Content samples are present.
- Put sample coverage / missing-extract / truncated-scan notes in reference_notes (Reply Info), not as a jargon wall in the answer.
- Tag-based Inventory census (census_authoritative) still applies when present for user tag hard-filter; content samples take precedence for kind-count when both appear.
$horizon_verify$;

    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'llm_intent_classification' AND is_system = TRUE
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'llm_intent_classification',
            v_intent, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_intent,
            updated_at = timezone('UTC', now()),
            updated_by = v_user_id
        WHERE name = 'llm_intent_classification'
          AND is_system = TRUE;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'tool_index' AND is_system = TRUE
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'tool_index',
            v_tool_index, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_tool_index,
            updated_at = timezone('UTC', now()),
            updated_by = v_user_id
        WHERE name = 'tool_index'
          AND is_system = TRUE;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'llm_chat_response_n_verify' AND is_system = TRUE
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'llm_chat_response_n_verify',
            v_verify, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_verify,
            updated_at = timezone('UTC', now()),
            updated_by = v_user_id
        WHERE name = 'llm_chat_response_n_verify'
          AND is_system = TRUE;
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- generate_chat_flow (final; absorbed from 202611_04 / 06 / 08)
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    v_user_id UUID;
    v_chat_purpose_id UUID;
    v_prompt TEXT;
BEGIN
    SELECT id INTO v_user_id FROM public.user WHERE username = 'ddxeda' LIMIT 1;
    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id FROM public.user ORDER BY created_at NULLS LAST, id LIMIT 1;
    END IF;
    IF v_user_id IS NULL THEN
        RAISE NOTICE 'Skipping generate_chat_flow seed: no user';
        RETURN;
    END IF;
    SELECT id INTO v_chat_purpose_id FROM prompt_purpose
      WHERE type = 'system' AND purpose = 'chat' LIMIT 1;
    IF v_chat_purpose_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (TRUE, 'system', 'chat', v_user_id, v_user_id)
        RETURNING id INTO v_chat_purpose_id;
    END IF;
    v_prompt := $horizon_generate_chat_flow$

You plan a sequential Chat Flow. You do not execute tools and you do not invent identifiers.

Objective:
{objective}

Authorized knowledge bases:
{kb_names}

Document references (hints only; do not invent asset ids):
{document_refs_json}

Authorized artifacts already in this conversation:
{available_artifacts}

Classifier capabilities already identified for this turn. When this list has more than one tool, the steps array must include every one of them:
{classifier_tools_json}

Registered capabilities (the only tools you may use). Each entry declares produces and consumes artifact types:
{tool_index_json}

Return ONLY JSON (no markdown fences) with schema_version 1:
{
  "schema_version": 1,
  "objective": "<full objective>",
  "steps": [
    {
      "step_id": "s1",
      "purpose": "<why this step exists>",
      "tool_code": "<registered tool_code>",
      "depends_on": [],
      "inputs": {
        "document_refs": [],
        "bind_from": [],
        "reuse_existing": false
      },
      "artifact_type": "<that tool's produces type>",
      "bind_as": "<name later steps can bind>"
    }
  ]
}

Rules:
- Use the minimum sufficient registered tools. Do not insert analyze_data when visualize_data can chart an authorized dataset or a structured artifact listed above.
- Each capability the objective needs is its own step. The Execution Plan shows these steps. Do not fold a later result into an earlier step, and do not omit a step by describing its data as already computed.
- When the classifier list above contains more than one tool, steps must include every listed tool. A later step does not replace an earlier one.
- A step may depend only on earlier step_id values. The produced artifact type of each dependency must be in the consumer's consumes list.
- Do not invent asset ids, artifact ids, or tool codes. If the user asks for a capability that is not registered, include one step with tool_code set to that requested name and artifact_type "unsupported" so validation can mark it unsupported. compose_visual_document is not registered.
- When an authorized artifact lists the type a step produces, keep that step, set inputs.reuse_existing true, and set inputs.reuse_artifact_type to that produced type. Do not remove the step.
- Set inputs.reuse_artifact_type to a consumed type only when that type is listed in authorized artifacts. The step stays and reads that artifact.
- Do not set reuse_existing unless the authorized artifact list contains reuse_artifact_type.
- Locate-then-one-tool is not a flow. Do not add kb_inventory merely to find files for another tool.
- A request that one registered tool can finish is still a flow: return exactly that one step. Do not add placeholder steps.
- Preserve every part of the objective. Do not drop a later requested result.

$horizon_generate_chat_flow$;
    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'generate_chat_flow' AND is_system = TRUE
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'generate_chat_flow',
            v_prompt, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_prompt,
            updated_at = timezone('UTC', now()),
            updated_by = v_user_id
        WHERE name = 'generate_chat_flow' AND is_system = TRUE;
    END IF;
END $$;


-- ---------------------------------------------------------------------------
-- resolve_inventory_hint (final; absorbed from 202611_05)
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    v_user_id UUID;
    v_chat_purpose_id UUID;
    v_prompt TEXT;
BEGIN
    SELECT id INTO v_user_id FROM public.user WHERE username = 'ddxeda' LIMIT 1;
    IF v_user_id IS NULL THEN
        SELECT id INTO v_user_id FROM public.user ORDER BY created_at NULLS LAST, id LIMIT 1;
    END IF;
    IF v_user_id IS NULL THEN
        RAISE NOTICE 'Skipping resolve_inventory_hint seed: no user';
        RETURN;
    END IF;
    SELECT id INTO v_chat_purpose_id FROM prompt_purpose
      WHERE type = 'system' AND purpose = 'chat' LIMIT 1;
    IF v_chat_purpose_id IS NULL THEN
        INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
        VALUES (TRUE, 'system', 'chat', v_user_id, v_user_id)
        RETURNING id INTO v_chat_purpose_id;
    END IF;
    v_prompt := $horizon_resolve_inventory_hint$

You select authorized documents that a reference names. You do not invent names and you do not explain the choice.

Reference:
{hint}

Role:
{role}

Already assigned documents (do not select these):
{exclude_json}

Authorized inventory. asset_name values are the only names you may return:
{inventory_json}

Return ONLY JSON:
{
  "selected": ["<exact asset_name from the inventory>"],
  "ambiguous": false
}

Rules:
- Select every inventory document the reference refers to. The reference may be in any language.
- Copy asset_name exactly. Never return a name that is not in the inventory.
- A reference may name one document or many. Returning several documents is correct when the reference covers that set.
- Set ambiguous to true only when the reference could refer to more than one different subset and the inventory plus role do not show which subset. When ambiguous is true, return selected as an empty list.
- When the reference matches no inventory document, return selected as an empty list and ambiguous false.

$horizon_resolve_inventory_hint$;
    IF NOT EXISTS (
        SELECT 1 FROM prompt_template WHERE name = 'resolve_inventory_hint' AND is_system = TRUE
    ) THEN
        INSERT INTO prompt_template (
            purpose_id, is_default, is_system, name, prompt, created_by, updated_by
        ) VALUES (
            v_chat_purpose_id, TRUE, TRUE, 'resolve_inventory_hint',
            v_prompt, v_user_id, v_user_id
        );
    ELSE
        UPDATE prompt_template
        SET prompt = v_prompt,
            updated_at = timezone('UTC', now()),
            updated_by = v_user_id
        WHERE name = 'resolve_inventory_hint' AND is_system = TRUE;
    END IF;
END $$;

-- =============================================================================
-- Absorbed non-prompt migrations (from 202611_02..50; final order preserved)
-- =============================================================================

-- >>> begin absorbed 202611_14_kb_asset_path_json.sql
-- knowledge_base.asset_path: VARCHAR -> JSONB (source-aware asset location config)
-- No legacy string migration; existing non-null varchar values are cleared to NULL.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'knowledge_base'
      AND column_name = 'asset_path'
      AND data_type IN ('character varying', 'text')
  ) THEN
    UPDATE knowledge_base
    SET asset_path = NULL
    WHERE asset_path IS NOT NULL;

    ALTER TABLE knowledge_base
      ALTER COLUMN asset_path TYPE JSONB
      USING NULL;
  END IF;

  -- Ensure column exists as JSONB for installs that never had varchar asset_path
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'knowledge_base'
      AND column_name = 'asset_path'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN asset_path JSONB;
  END IF;
END $$;
-- <<< end absorbed 202611_14_kb_asset_path_json.sql

-- >>> begin absorbed 202611_21_user_chat_prompt_purpose.sql
-- My Prompts: seed prompt_purpose type=user, purpose=chat for user-authored chat prompts.
-- Settings → My Prompts and chat # picker resolve templates via this purpose.

DO $$
DECLARE
    v_user_id UUID;
BEGIN
    SELECT id INTO v_user_id FROM public."user" ORDER BY created_at ASC NULLS LAST LIMIT 1;

    IF v_user_id IS NULL THEN
        RAISE NOTICE 'Skipping user/chat prompt_purpose: no rows in public.user';
        RETURN;
    END IF;

    INSERT INTO prompt_purpose (is_default, type, purpose, created_by, updated_by)
    SELECT TRUE, 'user', 'chat', v_user_id, v_user_id
    WHERE NOT EXISTS (
        SELECT 1 FROM prompt_purpose WHERE type = 'user' AND purpose = 'chat'
    );
END;
$$;
-- <<< end absorbed 202611_21_user_chat_prompt_purpose.sql

-- >>> begin absorbed 202611_22_smartflow_schedule_knowledge_base.sql
-- Knowledge Base Smartflow schedules: optional knowledge_base_id on smartflow_schedule
-- (same association pattern as project_id). Mutual exclusivity enforced in app-server.

ALTER TABLE smartflow_schedule
    ADD COLUMN IF NOT EXISTS knowledge_base_id UUID;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'smartflow_schedule_knowledge_base_id_fkey'
    ) THEN
        ALTER TABLE smartflow_schedule
            ADD CONSTRAINT smartflow_schedule_knowledge_base_id_fkey
            FOREIGN KEY (knowledge_base_id)
            REFERENCES knowledge_base(id)
            ON DELETE CASCADE;
    END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS idx_smartflow_schedule_knowledge_base_id
    ON smartflow_schedule (knowledge_base_id)
    WHERE knowledge_base_id IS NOT NULL;
-- <<< end absorbed 202611_22_smartflow_schedule_knowledge_base.sql

-- >>> begin absorbed 202611_23_process_knowledge_base_assets_tool.sql
-- Seed ProcessKnowledgeBaseAssets Smartflow tool for headless KB refresh/reprocess.

DO $$
DECLARE
    v_user_id UUID;
    tool_id UUID;
    param_id_1 UUID;
    param_id_2 UUID;
BEGIN
    SELECT id INTO v_user_id FROM public."user" ORDER BY created_at ASC NULLS LAST LIMIT 1;
    IF v_user_id IS NULL THEN
        RAISE NOTICE 'Skipping ProcessKnowledgeBaseAssets seed: no rows in public.user';
        RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseAssets') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseAssets';
        UPDATE public.smartflow_tool
        SET action = 'process',
            content = 'file',
            name = 'processKnowledgeBaseAssets',
            description = 'Re-process knowledge base assets (chunk and embed) for refresh or reindex schedules.',
            output_suffix = NULL,
            updated_by = v_user_id,
            updated_at = CURRENT_TIMESTAMP
        WHERE tool = 'ProcessKnowledgeBaseAssets';
        DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (
            id, user_id, is_system, action, content, tool, name, description, status,
            output_suffix, is_input, is_variable, created_by, updated_by
        ) VALUES (
            tool_id, v_user_id, TRUE, 'process', 'file', 'ProcessKnowledgeBaseAssets',
            'processKnowledgeBaseAssets',
            'Re-process knowledge base assets (chunk and embed) for refresh or reindex schedules.',
            'active', NULL, FALSE, FALSE, v_user_id, v_user_id
        );
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    ) VALUES
    (
        param_id_1, v_user_id, tool_id, 1, TRUE, 'knowledge_base_id',
        'The knowledge base whose assets should be processed.',
        'knowledge_base_id', NULL, NULL, FALSE, v_user_id, v_user_id
    ),
    (
        param_id_2, v_user_id, tool_id, 2, FALSE, 'scope',
        'Which assets to process: outdated (new/outdated/error) or all processable assets.',
        'dropdown', '["outdated", "all"]', 'outdated', FALSE, v_user_id, v_user_id
    );
END;
$$;
-- <<< end absorbed 202611_23_process_knowledge_base_assets_tool.sql

-- >>> begin absorbed 202611_24_s3_connection.sql
-- AWS S3 named connections (IAM keys encrypted in app-server; region/bucket/prefix as location)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_name = 's3_connection'
  ) THEN
    CREATE TABLE s3_connection (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      name VARCHAR NOT NULL,
      access_key_id VARCHAR NOT NULL,
      secret_access_key VARCHAR NOT NULL,
      region VARCHAR NOT NULL,
      bucket VARCHAR,
      prefix VARCHAR,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      UNIQUE (user_id, name)
    );
  END IF;
END $$;
-- <<< end absorbed 202611_24_s3_connection.sql

-- >>> begin absorbed 202611_24_s3_tools.sql
-- Register Smartflow tools for AWS S3 connections (CreateS3Connection, ListS3Files, SaveToS3).
-- Idempotent: updates existing tools and replaces params when already present.
DO $$
DECLARE
    user_id UUID;
    tool_id UUID;
    param_id_1 UUID;
    param_id_2 UUID;
    param_id_3 UUID;
    param_id_4 UUID;
    param_id_5 UUID;
    param_id_6 UUID;
    param_id_7 UUID;
BEGIN
    SELECT id INTO STRICT user_id
    FROM public.user
    WHERE username = 'ddxeda';

    ---------------------------------
    -- TOOL NAME: CreateS3Connection
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateS3Connection') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CreateS3Connection';
        UPDATE public.smartflow_tool
        SET action = 'platform',
            content = 'file',
            name = 'createS3Connection',
            description = 'Create and register a reusable AWS S3 connection.',
            output_suffix = NULL
        WHERE tool = 'CreateS3Connection';
        RAISE NOTICE 'Existing Tool [%]: id=%', 'CreateS3Connection', tool_id;
        DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (
            id, user_id, is_system, action, content, tool, name, description, status,
            output_suffix, is_input, is_variable, created_by, updated_by
        )
        VALUES (
            tool_id, user_id, TRUE, 'platform', 'file', 'CreateS3Connection',
            'createS3Connection', 'Create and register a reusable AWS S3 connection.',
            'active', NULL, False, False, user_id, user_id
        );
        RAISE NOTICE 'New Tool [%]: id=%', 'CreateS3Connection', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    -- param_id reused below for provider; seq includes provider as required.

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    )
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'id', 'Optional connection identifier. If not provided, a new ID is generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'name', 'Display name for the cloud storage connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'provider', 'Cloud provider key from cloud_provider (e.g. aws, azure).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'access_key_id', 'Access key / account key for the provider.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'secret_access_key', 'Secret key for the provider.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, TRUE, 'region', 'Region for the storage connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'bucket', 'Optional default bucket or container name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 8, FALSE, 'prefix', 'Optional default key prefix (folder).', 'str', NULL, NULL, TRUE, user_id, user_id);

    ---------------------------------
    -- TOOL NAME: ListS3Files
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListS3Files') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListS3Files';
        UPDATE public.smartflow_tool
        SET action = 'list_source',
            content = 'file',
            name = 'listS3Files',
            description = 'List S3 objects using a registered connection with optional bucket, prefix, filename pattern, and subfolder search criteria.',
            output_suffix = NULL
        WHERE tool = 'ListS3Files';
        RAISE NOTICE 'Existing Tool [%]: id=%', 'ListS3Files', tool_id;
        DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (
            id, user_id, is_system, action, content, tool, name, description, status,
            output_suffix, is_input, is_variable, created_by, updated_by
        )
        VALUES (
            tool_id, user_id, TRUE, 'list_source', 'file', 'ListS3Files',
            'listS3Files',
            'List S3 objects using a registered connection with optional bucket, prefix, filename pattern, and subfolder search criteria.',
            'active', NULL, False, False, user_id, user_id
        );
        RAISE NOTICE 'New Tool [%]: id=%', 'ListS3Files', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    )
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'connection_id', 'Registered S3 connection identifier from CreateS3Connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'bucket', 'S3 bucket to list. Defaults to the connection bucket when omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'folder_path', 'S3 key prefix (folder) to list objects from.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'file_name', 'Optional filename or keyword used to filter objects.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'include_subfolder', 'Whether to include objects from subfolders recursively.', 'bool', NULL, FALSE, FALSE, user_id, user_id);

    ---------------------------------
    -- TOOL NAME: SaveToS3
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveToS3') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveToS3';
        UPDATE public.smartflow_tool
        SET action = 'output',
            content = 'file',
            name = 'saveToS3',
            description = 'Serialize content and upload a file to AWS S3 using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).',
            output_suffix = NULL
        WHERE tool = 'SaveToS3';
        RAISE NOTICE 'Existing Tool [%]: id=%', 'SaveToS3', tool_id;
        DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (
            id, user_id, is_system, action, content, tool, name, description, status,
            output_suffix, is_input, is_variable, created_by, updated_by
        )
        VALUES (
            tool_id, user_id, TRUE, 'output', 'file', 'SaveToS3', 'saveToS3',
            'Serialize content and upload a file to AWS S3 using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).',
            'active', NULL, False, False, user_id, user_id
        );
        RAISE NOTICE 'New Tool [%]: id=%', 'SaveToS3', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    )
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be saved to S3.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'connection_id', 'Registered S3 connection identifier from CreateS3Connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'bucket', 'Destination S3 bucket. Defaults to the connection bucket when omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'folder_path', 'S3 key prefix (folder) for the uploaded file.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'filename', 'Destination file name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, TRUE, 'output_format', 'Serialization format for the uploaded file.', 'dropdown', '["txt", "md", "csv", "json", "xlsx", "parquet", "duckdb", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', 'csv', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'upload_mode', 'S3 upload mode when the object already exists.', 'dropdown', '["overwrite", "add", "update"]', 'overwrite', FALSE, user_id, user_id);

END $$;
-- <<< end absorbed 202611_24_s3_tools.sql

-- >>> begin absorbed 202611_25_cloud_connection.sql
-- Generic cloud connection model:
--   cloud_provider (catalog)
--   cloud_connection_credential (secrets JSONB)
--   cloud_connection_setting (location JSONB + credential FK)
-- Migrates legacy s3_connection rows when present, then drops that table.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'cloud_provider'
  ) THEN
    CREATE TABLE cloud_provider (
      provider VARCHAR PRIMARY KEY,
      settings JSONB NOT NULL DEFAULT '{}'::jsonb,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'cloud_connection_credential'
  ) THEN
    CREATE TABLE cloud_connection_credential (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      provider VARCHAR NOT NULL,
      name VARCHAR NOT NULL,
      secrets JSONB NOT NULL DEFAULT '{}'::jsonb,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (provider) REFERENCES cloud_provider(provider) ON DELETE RESTRICT,
      UNIQUE (user_id, provider, name)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'cloud_connection_setting'
  ) THEN
    CREATE TABLE cloud_connection_setting (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      cloud_connection_credential_id UUID NOT NULL,
      name VARCHAR NOT NULL,
      settings JSONB NOT NULL DEFAULT '{}'::jsonb,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (cloud_connection_credential_id)
        REFERENCES cloud_connection_credential(id) ON DELETE CASCADE,
      UNIQUE (user_id, name)
    );
  END IF;
END $$;

-- Seed provider catalog from cloud_provider table (not hardcoded in app).
-- storageApi drives browse/test adapters (e.g. s3). Providers are extensible rows.
INSERT INTO cloud_provider (provider, settings, created_by, updated_by)
SELECT
  'aws',
  jsonb_build_object(
    'displayName', 'AWS',
    'storageApi', 's3',
    'regions', jsonb_build_array(
      'us-east-2','us-east-1','us-west-1','us-west-2','af-south-1','ap-east-1',
      'ap-south-2','ap-southeast-3','ap-southeast-4','ap-south-1','ap-northeast-3',
      'ap-northeast-2','ap-southeast-1','ap-southeast-2','ap-northeast-1',
      'ca-central-1','ca-west-1','eu-central-1','eu-west-1','eu-west-2','eu-south-1',
      'eu-west-3','eu-south-2','eu-north-1','eu-central-2','il-central-1',
      'me-south-1','me-central-1','sa-east-1','us-gov-east-1','us-gov-west-1'
    )
  ),
  u.id,
  u.id
FROM "user" u
WHERE u.username = 'ddxeda'
ON CONFLICT (provider) DO NOTHING;

INSERT INTO cloud_provider (provider, settings, created_by, updated_by)
SELECT
  'azure',
  jsonb_build_object(
    'displayName', 'Azure',
    'storageApi', 'azure_blob',
    'regions', jsonb_build_array(
      'eastus','eastus2','westus','westus2','westus3','centralus','northcentralus',
      'southcentralus','westcentralus','canadacentral','canadaeast','northeurope',
      'westeurope','uksouth','ukwest','francecentral','germanywestcentral',
      'switzerlandnorth','norwayeast','swedencentral','australiaeast',
      'australiasoutheast','southeastasia','eastasia','japaneast','japanwest',
      'koreacentral','centralindia','southindia','uaenorth','southafricanorth',
      'brazilsouth'
    )
  ),
  u.id,
  u.id
FROM "user" u
WHERE u.username = 'ddxeda'
ON CONFLICT (provider) DO NOTHING;

-- Migrate legacy s3_connection → credential + setting (secrets stay as columns were
-- already encrypted strings; store into secrets JSONB as-is).
DO $$
DECLARE
  r RECORD;
  cred_id UUID;
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 's3_connection'
  ) THEN
    FOR r IN SELECT * FROM s3_connection LOOP
      cred_id := uuid_generate_v7();
      INSERT INTO cloud_connection_credential (
        id, user_id, provider, name, secrets, created_by, created_at, updated_by, updated_at
      ) VALUES (
        cred_id,
        r.user_id,
        'aws',
        r.name,
        jsonb_build_object(
          'access_key_id', r.access_key_id,
          'secret_access_key', r.secret_access_key
        ),
        r.created_by,
        r.created_at,
        r.updated_by,
        r.updated_at
      )
      ON CONFLICT (user_id, provider, name) DO NOTHING;

      SELECT id INTO cred_id
      FROM cloud_connection_credential
      WHERE user_id = r.user_id AND provider = 'aws' AND name = r.name;

      INSERT INTO cloud_connection_setting (
        id, user_id, cloud_connection_credential_id, name, settings,
        created_by, created_at, updated_by, updated_at
      ) VALUES (
        r.id,
        r.user_id,
        cred_id,
        r.name,
        jsonb_strip_nulls(jsonb_build_object(
          'region', r.region,
          'bucket', r.bucket,
          'prefix', r.prefix
        )),
        r.created_by,
        r.created_at,
        r.updated_by,
        r.updated_at
      )
      ON CONFLICT (user_id, name) DO NOTHING;
    END LOOP;

    DROP TABLE s3_connection;
  END IF;
END $$;
-- <<< end absorbed 202611_25_cloud_connection.sql

-- >>> begin absorbed 202611_26_cloud_provider_rename.sql
-- Normalize provider keys: aws_s3 -> aws; ensure azure exists.
-- Safe to run if 202611_25 already applied with aws_s3.

DO $$
DECLARE
  sys_user UUID;
  legacy_settings JSONB;
BEGIN
  SELECT id INTO sys_user FROM "user" WHERE username = 'ddxeda' LIMIT 1;
  IF sys_user IS NULL THEN
    RETURN;
  END IF;

  SELECT settings INTO legacy_settings
  FROM cloud_provider
  WHERE provider = 'aws_s3';

  IF legacy_settings IS NOT NULL THEN
    INSERT INTO cloud_provider (provider, settings, created_by, updated_by)
    VALUES (
      'aws',
      legacy_settings
        || jsonb_build_object(
          'displayName', COALESCE(legacy_settings->>'displayName', 'AWS'),
          'storageApi', COALESCE(legacy_settings->>'storageApi', 's3')
        ),
      sys_user,
      sys_user
    )
    ON CONFLICT (provider) DO UPDATE
    SET
      settings = EXCLUDED.settings,
      updated_by = EXCLUDED.updated_by,
      updated_at = CURRENT_TIMESTAMP;

    UPDATE cloud_connection_credential
    SET provider = 'aws'
    WHERE provider = 'aws_s3';

    DELETE FROM cloud_provider WHERE provider = 'aws_s3';
  ELSIF NOT EXISTS (SELECT 1 FROM cloud_provider WHERE provider = 'aws') THEN
    INSERT INTO cloud_provider (provider, settings, created_by, updated_by)
    VALUES (
      'aws',
      jsonb_build_object(
        'displayName', 'AWS',
        'storageApi', 's3',
        'regions', '[]'::jsonb
      ),
      sys_user,
      sys_user
    );
  ELSE
    UPDATE cloud_provider
    SET
      settings = settings
        || jsonb_build_object(
          'displayName', COALESCE(settings->>'displayName', 'AWS'),
          'storageApi', COALESCE(settings->>'storageApi', 's3')
        ),
      updated_by = sys_user,
      updated_at = CURRENT_TIMESTAMP
    WHERE provider = 'aws'
      AND (
        settings->>'storageApi' IS NULL
        OR settings->>'displayName' IS NULL
      );
  END IF;

  INSERT INTO cloud_provider (provider, settings, created_by, updated_by)
  VALUES (
    'azure',
    jsonb_build_object(
      'displayName', 'Azure',
      'storageApi', 'azure_blob',
      'regions', jsonb_build_array(
        'eastus','eastus2','westus','westus2','westus3','centralus','northcentralus',
        'southcentralus','westcentralus','canadacentral','canadaeast','northeurope',
        'westeurope','uksouth','ukwest','francecentral','germanywestcentral',
        'switzerlandnorth','norwayeast','swedencentral','australiaeast',
        'australiasoutheast','southeastasia','eastasia','japaneast','japanwest',
        'koreacentral','centralindia','southindia','uaenorth','southafricanorth',
        'brazilsouth'
      )
    ),
    sys_user,
    sys_user
  )
  ON CONFLICT (provider) DO NOTHING;
END $$;
-- <<< end absorbed 202611_26_cloud_provider_rename.sql

-- >>> begin absorbed 202611_27_create_s3_connection_provider_param.sql
-- Require provider on CreateS3Connection (must match cloud_provider.provider).
DO $$
DECLARE
    user_id UUID;
    tool_id UUID;
BEGIN
    SELECT id INTO STRICT user_id
    FROM public.user
    WHERE username = 'ddxeda';

    IF NOT EXISTS (
        SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateS3Connection'
    ) THEN
        RETURN;
    END IF;

    SELECT id INTO STRICT tool_id
    FROM public.smartflow_tool
    WHERE tool = 'CreateS3Connection';

    UPDATE public.smartflow_tool
    SET description = 'Create and register a reusable cloud storage connection. provider must exist in cloud_provider (e.g. aws, azure).'
    WHERE id = tool_id;

    DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    )
    VALUES
    (uuid_generate_v7(), user_id, tool_id, 1, FALSE, 'id', 'Optional connection identifier. If not provided, a new ID is generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 2, TRUE, 'name', 'Display name for the cloud storage connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 3, TRUE, 'provider', 'Cloud provider key from cloud_provider (e.g. aws, azure).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 4, TRUE, 'access_key_id', 'Access key / account key for the provider.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 5, TRUE, 'secret_access_key', 'Secret key for the provider.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 6, TRUE, 'region', 'Region for the storage connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 7, FALSE, 'bucket', 'Optional default bucket or container name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 8, FALSE, 'prefix', 'Optional default key prefix (folder).', 'str', NULL, NULL, TRUE, user_id, user_id);
END $$;
-- <<< end absorbed 202611_27_create_s3_connection_provider_param.sql

-- >>> begin absorbed 202611_28_create_s3_connection_credential_id.sql
-- Align CreateS3Connection params with cloud_connection APIs:
-- optional cloud_connection_credential_id to reuse an existing credential.
DO $$
DECLARE
    user_id UUID;
    tool_id UUID;
BEGIN
    SELECT id INTO STRICT user_id
    FROM public.user
    WHERE username = 'ddxeda';

    IF NOT EXISTS (
        SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateS3Connection'
    ) THEN
        RETURN;
    END IF;

    SELECT id INTO STRICT tool_id
    FROM public.smartflow_tool
    WHERE tool = 'CreateS3Connection';

    UPDATE public.smartflow_tool
    SET description = 'Create a cloud storage setting. Creates cloud_connection_credential when keys are provided, or reuses cloud_connection_credential_id.'
    WHERE id = tool_id;

    DELETE FROM public.smartflow_tool_param WHERE smartflow_tool_id = tool_id;

    INSERT INTO public.smartflow_tool_param (
        id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type,
        options, default_value, allow_variable, created_by, updated_by
    )
    VALUES
    (uuid_generate_v7(), user_id, tool_id, 1, FALSE, 'id', 'Optional setting id. If omitted, a new id is generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 2, TRUE, 'name', 'Display name for the cloud storage setting.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 3, FALSE, 'cloud_connection_credential_id', 'Existing cloud_connection_credential id. When set, provider/keys are not required.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 4, FALSE, 'provider', 'Cloud provider key from cloud_provider (e.g. aws, azure). Required when creating a new credential.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 5, FALSE, 'access_key_id', 'Access key for a new credential. Required when cloud_connection_credential_id is omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 6, FALSE, 'secret_access_key', 'Secret key for a new credential. Required when cloud_connection_credential_id is omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 7, TRUE, 'region', 'Region for the storage setting.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 8, FALSE, 'bucket', 'Optional default bucket or container name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (uuid_generate_v7(), user_id, tool_id, 9, FALSE, 'prefix', 'Optional default key prefix (folder).', 'str', NULL, NULL, TRUE, user_id, user_id);
END $$;
-- <<< end absorbed 202611_28_create_s3_connection_credential_id.sql

-- >>> begin absorbed 202611_29_asset_scanning.sql
-- Asset scanning: rule/tag catalogs + per-asset scan outcomes
-- See plan: asset rule definitions + asset_scan_profile / asset_applied_tag

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_tag_class'
  ) THEN
    CREATE TABLE asset_tag_class (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      name VARCHAR NOT NULL,
      description VARCHAR,
      score INT NOT NULL DEFAULT 0,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (user_id, name)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_tag_group'
  ) THEN
    CREATE TABLE asset_tag_group (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      name VARCHAR NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (user_id, name)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_tag'
  ) THEN
    CREATE TABLE asset_tag (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      tag_type VARCHAR NOT NULL,
      name VARCHAR NOT NULL,
      tag_group_id UUID REFERENCES asset_tag_group(id) ON DELETE SET NULL,
      tag_class_id UUID REFERENCES asset_tag_class(id) ON DELETE SET NULL,
      tag_score INT,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_rule'
  ) THEN
    CREATE TABLE asset_rule (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      rule_ref VARCHAR NOT NULL,
      rule_type VARCHAR NOT NULL,
      enabled BOOLEAN NOT NULL DEFAULT TRUE,
      priority INT NOT NULL DEFAULT 0,
      rule_config JSONB NOT NULL DEFAULT '[]'::jsonb,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_rule_tag'
  ) THEN
    CREATE TABLE asset_rule_tag (
      rule_id UUID NOT NULL REFERENCES asset_rule(id) ON DELETE CASCADE,
      tag_id UUID NOT NULL REFERENCES asset_tag(id) ON DELETE CASCADE,
      PRIMARY KEY (rule_id, tag_id)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_rule_lookup_list'
  ) THEN
    CREATE TABLE asset_rule_lookup_list (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      name VARCHAR NOT NULL,
      values JSONB NOT NULL DEFAULT '[]'::jsonb,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (user_id, name)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_scan_variable'
  ) THEN
    CREATE TABLE asset_scan_variable (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      is_system BOOLEAN NOT NULL DEFAULT FALSE,
      name VARCHAR NOT NULL,
      display_name VARCHAR,
      value_type VARCHAR NOT NULL DEFAULT 'static',
      value VARCHAR,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (user_id, name)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_applied_tag'
  ) THEN
    CREATE TABLE asset_applied_tag (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      asset_id UUID NOT NULL,
      tag_id UUID NOT NULL REFERENCES asset_tag(id) ON DELETE CASCADE,
      rule_id UUID REFERENCES asset_rule(id) ON DELETE SET NULL,
      source VARCHAR NOT NULL DEFAULT 'rule',
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (asset_id, user_id, tag_id),
      FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE CASCADE
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_scan_profile'
  ) THEN
    CREATE TABLE asset_scan_profile (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      asset_id UUID NOT NULL,
      is_data_file BOOLEAN NOT NULL DEFAULT FALSE,
      file_score INT,
      content_score INT,
      content_group_scores JSONB,
      structure JSONB,
      file_meta JSONB,
      scanned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      UNIQUE (asset_id, user_id),
      FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE CASCADE
    );
  END IF;
END $$;

-- Seed system tag classes / groups for the bootstrap user that owns system chunk_methods
DO $$
DECLARE
  v_user_id UUID;
  v_class_public UUID := 'a0000000-0000-4000-8000-000000000001';
  v_class_internal UUID := 'a0000000-0000-4000-8000-000000000002';
  v_class_confidential UUID := 'a0000000-0000-4000-8000-000000000003';
  v_class_restricted UUID := 'a0000000-0000-4000-8000-000000000004';
  v_group_sensitive UUID := 'a0000000-0000-4000-8000-000000000101';
  v_group_employee UUID := 'a0000000-0000-4000-8000-000000000102';
  v_group_finance UUID := 'a0000000-0000-4000-8000-000000000103';
  v_group_pii UUID := 'a0000000-0000-4000-8000-000000000104';
BEGIN
  SELECT user_id INTO v_user_id
  FROM chunk_method
  WHERE is_system = TRUE
  ORDER BY created_at ASC
  LIMIT 1;

  IF v_user_id IS NULL THEN
    SELECT id INTO v_user_id FROM "user" ORDER BY created_at ASC LIMIT 1;
  END IF;

  IF v_user_id IS NULL THEN
    RAISE NOTICE 'asset_scanning seeds skipped: no user found';
    RETURN;
  END IF;

  INSERT INTO asset_tag_class (id, user_id, is_system, name, description, score, created_by, updated_by)
  VALUES
    (v_class_public, v_user_id, TRUE, 'public',
     'Data/information that is freely used, reused, and redistributed with no restrictions on access or usage.',
     1, v_user_id, v_user_id),
    (v_class_internal, v_user_id, TRUE, 'internal',
     'Data that is strictly accessible to internal employees/personnel who are granted access.',
     2, v_user_id, v_user_id),
    (v_class_confidential, v_user_id, TRUE, 'confidential',
     'Data that requires granted access and/or authorization and should be contained within the business.',
     4, v_user_id, v_user_id),
    (v_class_restricted, v_user_id, TRUE, 'restricted',
     'Data that is highly sensitive with use limited on a need-to-know basis.',
     5, v_user_id, v_user_id)
  ON CONFLICT (user_id, name) DO NOTHING;

  INSERT INTO asset_tag_group (id, user_id, is_system, name, created_by, updated_by)
  VALUES
    (v_group_sensitive, v_user_id, TRUE, 'sensitive', v_user_id, v_user_id),
    (v_group_employee, v_user_id, TRUE, 'employee', v_user_id, v_user_id),
    (v_group_finance, v_user_id, TRUE, 'finance', v_user_id, v_user_id),
    (v_group_pii, v_user_id, TRUE, 'PII', v_user_id, v_user_id)
  ON CONFLICT (user_id, name) DO NOTHING;

  -- Sample system file + content tags (minimal seed; users can add more via Rules UI)
  INSERT INTO asset_tag (id, user_id, is_system, tag_type, name, tag_group_id, tag_class_id, tag_score, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000201', v_user_id, TRUE, 'file', 'payrolls',
     v_group_employee, v_class_confidential, NULL, v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000202', v_user_id, TRUE, 'content', 'DOB',
     v_group_pii, NULL, 1, v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000203', v_user_id, TRUE, 'content', 'Email',
     v_group_pii, NULL, 1, v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000204', v_user_id, TRUE, 'content', 'Name',
     v_group_pii, NULL, 1, v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000205', v_user_id, TRUE, 'content', 'Phone',
     v_group_pii, NULL, 1, v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000206', v_user_id, TRUE, 'folder', 'HR',
     v_group_employee, NULL, NULL, v_user_id, v_user_id)
  ON CONFLICT DO NOTHING;

  -- Sample system rules
  INSERT INTO asset_rule (id, user_id, is_system, rule_ref, rule_type, enabled, priority, rule_config, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000301', v_user_id, TRUE, 'Employee / HR folder', 'folder', TRUE, 0,
     '[{"rule_field":"folderPath","conditions":[{"operation":"contains","value":"HR","value_type":0}]}]'::jsonb,
     v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000302', v_user_id, TRUE, 'Payroll file name', 'file', TRUE, 0,
     '[{"rule_field":"fileName","conditions":[{"operation":"contains","value":"payroll","value_type":0}]}]'::jsonb,
     v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000303', v_user_id, TRUE, 'DOB column', 'content', TRUE, 0,
     '[{"rule_field":"columnName","conditions":[{"operation":"regexMatch","value":"dob|birth","value_type":0}]}]'::jsonb,
     v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000304', v_user_id, TRUE, 'Email content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"Email","value_type":1,"threshold":"60","variable_id":"a0000000-0000-4000-8000-000000000401"}]}]'::jsonb,
     v_user_id, v_user_id)
  ON CONFLICT DO NOTHING;

  INSERT INTO asset_rule_tag (rule_id, tag_id)
  VALUES
    ('a0000000-0000-4000-8000-000000000301', 'a0000000-0000-4000-8000-000000000206'),
    ('a0000000-0000-4000-8000-000000000302', 'a0000000-0000-4000-8000-000000000201'),
    ('a0000000-0000-4000-8000-000000000303', 'a0000000-0000-4000-8000-000000000202'),
    ('a0000000-0000-4000-8000-000000000304', 'a0000000-0000-4000-8000-000000000203')
  ON CONFLICT DO NOTHING;

  INSERT INTO asset_scan_variable (id, user_id, is_system, name, display_name, value_type, value, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000401', v_user_id, TRUE, 'Email', 'Email', 'static',
     '(?i)[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}', v_user_id, v_user_id)
  ON CONFLICT (user_id, name) DO NOTHING;
END $$;
-- <<< end absorbed 202611_29_asset_scanning.sql

-- >>> begin absorbed 202611_30_chat_team.sql
-- Chat team sharing junction (mirror knowledge_base_team / assistant_team).
-- Personal chat = zero rows; Team share = one row per selected team.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'chat_team'
  ) THEN
    CREATE TABLE chat_team (
      chat_id UUID NOT NULL,
      team_id UUID NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (chat_id, team_id),
      CONSTRAINT fk_chat_team_chat FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE CASCADE,
      CONSTRAINT fk_chat_team_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE RESTRICT
    );
  END IF;
END $$;
-- <<< end absorbed 202611_30_chat_team.sql

-- >>> begin absorbed 202611_31_chat_prompt_layers.sql
-- Three-layer Chat prompts:
-- Layer 2: knowledge_base instructions/tone/strictness + knowledge_base_prompt overrides
-- Layer 3: user_chat_response_preference + chat.chat_response_preference_id

DO $$
BEGIN
  -- Layer 2: KB common policy
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'knowledge_base' AND column_name = 'instructions'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN instructions TEXT;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'knowledge_base' AND column_name = 'tone'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN tone VARCHAR;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'knowledge_base' AND column_name = 'strictness'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN strictness VARCHAR;
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'knowledge_base_prompt'
  ) THEN
    CREATE TABLE knowledge_base_prompt (
      knowledge_base_id UUID NOT NULL,
      name VARCHAR NOT NULL,
      prompt TEXT NOT NULL,
      user_id UUID NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (knowledge_base_id, name),
      CONSTRAINT fk_kb_prompt_kb FOREIGN KEY (knowledge_base_id)
        REFERENCES knowledge_base(id) ON DELETE CASCADE,
      CONSTRAINT fk_kb_prompt_user FOREIGN KEY (user_id)
        REFERENCES "user"(id) ON DELETE CASCADE
    );
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'user_chat_response_preference'
  ) THEN
    CREATE TABLE user_chat_response_preference (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      name VARCHAR NOT NULL,
      instructions TEXT NOT NULL,
      is_default BOOLEAN NOT NULL DEFAULT FALSE,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT fk_ucrp_user FOREIGN KEY (user_id)
        REFERENCES "user"(id) ON DELETE CASCADE,
      CONSTRAINT uq_ucrp_user_name UNIQUE (user_id, name)
    );
    CREATE INDEX idx_ucrp_user_id ON user_chat_response_preference (user_id);
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'chat'
      AND column_name = 'chat_response_preference_id'
  ) THEN
    ALTER TABLE chat
      ADD COLUMN chat_response_preference_id UUID;
    ALTER TABLE chat
      ADD CONSTRAINT fk_chat_response_preference
      FOREIGN KEY (chat_response_preference_id)
      REFERENCES user_chat_response_preference(id) ON DELETE SET NULL;
  END IF;
END $$;

COMMENT ON COLUMN knowledge_base.instructions IS
  'Layer 2 domain instructions/guardrails for Horizon Chat when this KB is in scope.';
COMMENT ON COLUMN knowledge_base.tone IS
  'Layer 2 tone enum; null falls back to chat-host assistant tone.';
COMMENT ON COLUMN knowledge_base.strictness IS
  'Layer 2 strictness enum; null falls back to chat-host assistant strictness.';
COMMENT ON TABLE knowledge_base_prompt IS
  'Layer 2 type-specific prompt overrides (db_text_to_sql, db_response, file_text_to_sql, file_response).';
COMMENT ON TABLE user_chat_response_preference IS
  'Layer 3 Chat Response Preferences — personal final-answer overlays.';
COMMENT ON COLUMN chat.chat_response_preference_id IS
  'Layer 3 selection for this chat; null means no personal overlay (-).';
-- <<< end absorbed 202611_31_chat_prompt_layers.sql

-- >>> begin absorbed 202611_33_kb_team_guardrails.sql
-- Team KB guardrails (Layer 2 additional conditions) + chat active team.
-- knowledge_base_team.instructions: additional instruction/condition for that KB×team.
-- chat.active_team_id: sticky team policy context (distinct from chat_team sharing ACL).

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'knowledge_base_team'
      AND column_name = 'instructions'
  ) THEN
    ALTER TABLE knowledge_base_team ADD COLUMN instructions TEXT;
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'chat'
      AND column_name = 'active_team_id'
  ) THEN
    ALTER TABLE chat
      ADD COLUMN active_team_id UUID;
    ALTER TABLE chat
      ADD CONSTRAINT fk_chat_active_team
      FOREIGN KEY (active_team_id)
      REFERENCES team(id) ON DELETE SET NULL;
  END IF;
END $$;

COMMENT ON COLUMN knowledge_base_team.instructions IS
  'Layer 2 team additional instruction/condition inserted into this KB guardrail when chat.active_team_id matches.';
COMMENT ON COLUMN chat.active_team_id IS
  'Sticky active team for Layer 2 team guardrail overlay; null = no team additional. Distinct from chat_team sharing.';
-- <<< end absorbed 202611_33_kb_team_guardrails.sql

-- >>> begin absorbed 202611_34_chat_list_recency_pref.sql
-- Chat list recency window preference (days; NULL = all).
ALTER TABLE user_profile
    ADD COLUMN IF NOT EXISTS chat_list_recency_days INTEGER NULL;
-- <<< end absorbed 202611_34_chat_list_recency_pref.sql

-- >>> begin absorbed 202611_35_resource_edit_lock.sql
-- Soft edit locks for concurrent resource editing (KB detail first).
-- One active lease per (resource_type, resource_id). Expired leases are
-- treated as abandoned and reclaimed on the next acquire.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_name = 'resource_edit_lock'
  ) THEN
    CREATE TABLE resource_edit_lock (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      resource_type TEXT NOT NULL,
      resource_id UUID NOT NULL,
      locked_by UUID NOT NULL,
      locked_by_name TEXT,
      lease_expires_at TIMESTAMPTZ NOT NULL,
      heartbeat_at TIMESTAMPTZ NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT uq_resource_edit_lock_resource UNIQUE (resource_type, resource_id),
      CONSTRAINT fk_resource_edit_lock_locked_by
        FOREIGN KEY (locked_by) REFERENCES "user"(id) ON DELETE CASCADE
    );

    CREATE INDEX idx_resource_edit_lock_lease_expires_at
      ON resource_edit_lock (lease_expires_at);
  END IF;
END $$;

COMMENT ON TABLE resource_edit_lock IS
  'Soft edit lease: one row per resource; expired leases are reclaimable.';
COMMENT ON COLUMN resource_edit_lock.resource_type IS
  'Resource kind, e.g. knowledge_base.';
COMMENT ON COLUMN resource_edit_lock.lease_expires_at IS
  'Lease end; after this time the lock is abandoned and may be reclaimed.';
-- <<< end absorbed 202611_35_resource_edit_lock.sql

-- >>> begin absorbed 202611_37_asset_scan_market_packs.sql
-- Asset scan market packs: pack column + user pack prefs + expanded system PII/ID seeds
-- Packs: global (always on for catalog), HK, SG (user-toggleable)

ALTER TABLE asset_rule
  ADD COLUMN IF NOT EXISTS market_pack VARCHAR NOT NULL DEFAULT 'global';

ALTER TABLE asset_tag
  ADD COLUMN IF NOT EXISTS market_pack VARCHAR NOT NULL DEFAULT 'global';

ALTER TABLE asset_scan_variable
  ADD COLUMN IF NOT EXISTS market_pack VARCHAR NOT NULL DEFAULT 'global';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'asset_scan_market_pack_pref'
  ) THEN
    CREATE TABLE asset_scan_market_pack_pref (
      user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
      pack_code VARCHAR NOT NULL,
      enabled BOOLEAN NOT NULL DEFAULT FALSE,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, pack_code)
    );
  END IF;
END $$;

-- Backfill existing system rows to global
UPDATE asset_rule SET market_pack = 'global' WHERE market_pack IS NULL OR market_pack = '';
UPDATE asset_tag SET market_pack = 'global' WHERE market_pack IS NULL OR market_pack = '';
UPDATE asset_scan_variable SET market_pack = 'global' WHERE market_pack IS NULL OR market_pack = '';

DO $$
DECLARE
  v_user_id UUID;
  v_group_pii UUID := 'a0000000-0000-4000-8000-000000000104';
  v_group_sensitive UUID := 'a0000000-0000-4000-8000-000000000101';
  v_class_confidential UUID := 'a0000000-0000-4000-8000-000000000003';
  v_class_restricted UUID := 'a0000000-0000-4000-8000-000000000004';
BEGIN
  SELECT user_id INTO v_user_id
  FROM chunk_method
  WHERE is_system = TRUE
  ORDER BY created_at ASC
  LIMIT 1;

  IF v_user_id IS NULL THEN
    SELECT id INTO v_user_id FROM "user" ORDER BY created_at ASC LIMIT 1;
  END IF;

  IF v_user_id IS NULL THEN
    RAISE NOTICE 'asset_scan_market_packs seeds skipped: no user found';
    RETURN;
  END IF;

  -- Ensure existing seeded rules/tags/vars are tagged global
  UPDATE asset_rule
  SET market_pack = 'global'
  WHERE is_system = TRUE
    AND id IN (
      'a0000000-0000-4000-8000-000000000301',
      'a0000000-0000-4000-8000-000000000302',
      'a0000000-0000-4000-8000-000000000303',
      'a0000000-0000-4000-8000-000000000304'
    );

  UPDATE asset_tag
  SET market_pack = 'global'
  WHERE is_system = TRUE
    AND id IN (
      'a0000000-0000-4000-8000-000000000201',
      'a0000000-0000-4000-8000-000000000202',
      'a0000000-0000-4000-8000-000000000203',
      'a0000000-0000-4000-8000-000000000204',
      'a0000000-0000-4000-8000-000000000205',
      'a0000000-0000-4000-8000-000000000206'
    );

  UPDATE asset_scan_variable
  SET market_pack = 'global'
  WHERE is_system = TRUE
    AND id = 'a0000000-0000-4000-8000-000000000401';

  -- New global tags
  INSERT INTO asset_tag (id, user_id, is_system, tag_type, name, tag_group_id, tag_class_id, tag_score, market_pack, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000207', v_user_id, TRUE, 'content', 'Password',
     v_group_sensitive, v_class_restricted, 2, 'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000208', v_user_id, TRUE, 'content', 'Passport',
     v_group_pii, v_class_confidential, 2, 'global', v_user_id, v_user_id)
  ON CONFLICT DO NOTHING;

  -- Market tags
  INSERT INTO asset_tag (id, user_id, is_system, tag_type, name, tag_group_id, tag_class_id, tag_score, market_pack, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000209', v_user_id, TRUE, 'content', 'HKID',
     v_group_pii, v_class_restricted, 2, 'HK', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000210', v_user_id, TRUE, 'content', 'SGID',
     v_group_pii, v_class_restricted, 2, 'SG', v_user_id, v_user_id)
  ON CONFLICT DO NOTHING;

  -- Scan variables (patterns live in DB — config, not app hardcoding for intent)
  INSERT INTO asset_scan_variable (id, user_id, is_system, name, display_name, value_type, value, market_pack, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000402', v_user_id, TRUE, 'Password', 'Password', 'static',
     '(?i)(password|passwd|pwd)\s*[:=]\s*\S+', 'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000403', v_user_id, TRUE, 'Phone', 'Phone', 'static',
     '(?i)(\+?\d{1,3}[\s\-]?)?(\(?\d{2,4}\)?[\s\-]?)?\d{3,4}[\s\-]?\d{3,4}', 'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000404', v_user_id, TRUE, 'Passport', 'Passport', 'static',
     '(?i)\b[A-Z]{1,2}\d{6,9}\b', 'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000405', v_user_id, TRUE, 'HKID', 'Hong Kong ID', 'static',
     '(?i)\b[A-Z]{1,2}\d{6}\(?[0-9A]\)?\b', 'HK', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000406', v_user_id, TRUE, 'SGID', 'Singapore NRIC/FIN', 'static',
     '(?i)\b[STFG]\d{7}[A-Z]\b', 'SG', v_user_id, v_user_id)
  ON CONFLICT (user_id, name) DO NOTHING;

  -- Global rules (Name/Phone/Password/Passport/DoB value)
  INSERT INTO asset_rule (id, user_id, is_system, rule_ref, rule_type, enabled, priority, rule_config, market_pack, created_by, updated_by)
  VALUES
    ('a0000000-0000-4000-8000-000000000305', v_user_id, TRUE, 'Name column', 'content', TRUE, 0,
     '[{"rule_field":"columnName","conditions":[{"operation":"regexMatch","value":"(?i)^(full[_\\s-]?name|first[_\\s-]?name|last[_\\s-]?name|surname|given[_\\s-]?name|name)$","value_type":0}]}]'::jsonb,
     'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000306', v_user_id, TRUE, 'Phone content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"Phone","value_type":1,"threshold":"40","variable_id":"a0000000-0000-4000-8000-000000000403"}]}]'::jsonb,
     'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000307', v_user_id, TRUE, 'Password content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"Password","value_type":1,"threshold":"20","variable_id":"a0000000-0000-4000-8000-000000000402"}]}]'::jsonb,
     'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000308', v_user_id, TRUE, 'Passport content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"Passport","value_type":1,"threshold":"30","variable_id":"a0000000-0000-4000-8000-000000000404"}]}]'::jsonb,
     'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000309', v_user_id, TRUE, 'DoB value scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"isDob","value":"","value_type":0,"threshold":"40"}]}]'::jsonb,
     'global', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000310', v_user_id, TRUE, 'HKID content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"HKID","value_type":1,"threshold":"20","variable_id":"a0000000-0000-4000-8000-000000000405"}]}]'::jsonb,
     'HK', v_user_id, v_user_id),
    ('a0000000-0000-4000-8000-000000000311', v_user_id, TRUE, 'SGID content scan', 'content', TRUE, 0,
     '[{"rule_field":"content","conditions":[{"operation":"scan","value":"SGID","value_type":1,"threshold":"20","variable_id":"a0000000-0000-4000-8000-000000000406"}]}]'::jsonb,
     'SG', v_user_id, v_user_id)
  ON CONFLICT DO NOTHING;

  INSERT INTO asset_rule_tag (rule_id, tag_id)
  VALUES
    ('a0000000-0000-4000-8000-000000000305', 'a0000000-0000-4000-8000-000000000204'),
    ('a0000000-0000-4000-8000-000000000306', 'a0000000-0000-4000-8000-000000000205'),
    ('a0000000-0000-4000-8000-000000000307', 'a0000000-0000-4000-8000-000000000207'),
    ('a0000000-0000-4000-8000-000000000308', 'a0000000-0000-4000-8000-000000000208'),
    ('a0000000-0000-4000-8000-000000000309', 'a0000000-0000-4000-8000-000000000202'),
    ('a0000000-0000-4000-8000-000000000310', 'a0000000-0000-4000-8000-000000000209'),
    ('a0000000-0000-4000-8000-000000000311', 'a0000000-0000-4000-8000-000000000210')
  ON CONFLICT DO NOTHING;
END $$;
-- <<< end absorbed 202611_37_asset_scan_market_packs.sql

-- >>> begin absorbed 202611_39_chunk_method_ocr.sql
-- Seed system chunk methods PDF | OCR and IMAGE | OCR (RapidOCR via extract.engine).
-- Idempotent. Leaves PDF | Scan / IMAGE | Describe as vision LLM methods.

DO $$
DECLARE
    v_user_id UUID;
BEGIN
    SELECT id INTO v_user_id FROM "user" ORDER BY created_at ASC NULLS LAST LIMIT 1;
    IF v_user_id IS NULL THEN
        RAISE NOTICE 'No user found; skip chunk_method OCR seeds';
        RETURN;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'PDF | OCR') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'PDF | OCR', 'document',
            '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
            v_user_id, v_user_id
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM chunk_method WHERE name = 'IMAGE | OCR') THEN
        INSERT INTO chunk_method (
            id, user_id, is_default, is_system, name, method, config, created_by, updated_by
        ) VALUES (
            uuid_generate_v7(), v_user_id, FALSE, TRUE,
            'IMAGE | OCR', 'image',
            '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
            v_user_id, v_user_id
        );
    END IF;
END $$;

UPDATE chunk_method
SET config = '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
    updated_at = NOW()
WHERE name = 'PDF | OCR'
  AND is_system = TRUE;

UPDATE chunk_method
SET config = '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
    updated_at = NOW()
WHERE name = 'IMAGE | OCR'
  AND is_system = TRUE;
-- <<< end absorbed 202611_39_chunk_method_ocr.sql

-- >>> begin absorbed 202611_47_chunk_method_streamline.sql
-- Streamline system Processing Methods to 12 presets.
-- Idempotent: normalize survivor configs, remap asset FKs, delete obsolete system rows.
--
-- Keep: PDF | General, Commercial, OCR, Scan; DOCX | General; PPTX | Slides;
--       TEXT | Plain; IMAGE | Describe, OCR; XLSX | All sheets, Report; CSV | Table
-- Remove: Financial, Circular, Brochure, Statute, To Image To Text, XLSX Q&A, Workbook

DO $$
DECLARE
    v_src UUID;
    v_dst UUID;
BEGIN
    -- -------------------------------------------------------------------------
    -- 1) Normalize survivor configs
    -- -------------------------------------------------------------------------
    UPDATE chunk_method
    SET config = '{"chunk_by":"size"}',
        updated_at = NOW()
    WHERE name = 'PDF | General'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"size","extract":{"table_rebuild":"geometry","table_header_hints":["item","code","description","qty","quantity","unit","price","amount","mo","color","u/p","del"]},"doc_types":["purchase_order","proforma","invoice","tax_invoice"]}',
        updated_at = NOW()
    WHERE name = 'PDF | Commercial'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
        updated_at = NOW()
    WHERE name = 'PDF | OCR'
      AND is_system = TRUE;

    -- Scan: page + vision describe + plain text (no vision_output)
    UPDATE chunk_method
    SET config = '{"chunk_by":"page","vision":"describe","vision_ocr":false,"doc_types":["handwriting","scanned","scan","form"]}',
        updated_at = NOW()
    WHERE name = 'PDF | Scan'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"size"}',
        updated_at = NOW()
    WHERE name = 'DOCX | General'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"page"}',
        updated_at = NOW()
    WHERE name = 'PPTX | Slides'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"size"}',
        updated_at = NOW()
    WHERE name = 'TEXT | Plain'
      AND is_system = TRUE;

    -- IMAGE | Describe: page + vision + plain text (no vision_output json)
    UPDATE chunk_method
    SET config = '{"chunk_by":"page","vision":"describe"}',
        updated_at = NOW()
    WHERE name = 'IMAGE | Describe'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"chunk_by":"page","extract":{"engine":"rapidocr"}}',
        updated_at = NOW()
    WHERE name = 'IMAGE | OCR'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"headerRowStart":"1","headerRowEnd":"1"}',
        updated_at = NOW()
    WHERE name = 'XLSX | All sheets'
      AND is_system = TRUE;

    -- Report: keep multi-row headers; drop unused profile
    UPDATE chunk_method
    SET config = '{"headerRowStart":"4","headerRowEnd":"8","doc_types":["production_matrix","sales_report","excel_report"]}',
        updated_at = NOW()
    WHERE name = 'XLSX | Report'
      AND is_system = TRUE;

    UPDATE chunk_method
    SET config = '{"headerRowStart":"1","headerRowEnd":"1"}',
        updated_at = NOW()
    WHERE name = 'CSV | Table'
      AND is_system = TRUE;

    -- -------------------------------------------------------------------------
    -- 2) Remap knowledge_base_asset + chat_asset FKs, then delete obsolete rows
    -- -------------------------------------------------------------------------

    -- Financial / Circular / Brochure / Statute → PDF | General
    SELECT id INTO v_dst FROM chunk_method WHERE name = 'PDF | General' AND is_system = TRUE LIMIT 1;
    IF v_dst IS NOT NULL THEN
        FOR v_src IN
            SELECT id FROM chunk_method
            WHERE is_system = TRUE
              AND name IN (
                  'PDF | Financial',
                  'PDF | Circular',
                  'PDF | Brochure',
                  'PDF | Statute'
              )
        LOOP
            UPDATE knowledge_base_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
            UPDATE chat_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
        END LOOP;
    END IF;

    -- To Image To Text → PDF | Scan
    SELECT id INTO v_dst FROM chunk_method WHERE name = 'PDF | Scan' AND is_system = TRUE LIMIT 1;
    IF v_dst IS NOT NULL THEN
        FOR v_src IN
            SELECT id FROM chunk_method
            WHERE is_system = TRUE
              AND name = 'PDF | To Image To Text'
        LOOP
            UPDATE knowledge_base_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
            UPDATE chat_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
        END LOOP;
    END IF;

    -- XLSX Q&A / Workbook → XLSX | All sheets
    SELECT id INTO v_dst FROM chunk_method WHERE name = 'XLSX | All sheets' AND is_system = TRUE LIMIT 1;
    IF v_dst IS NOT NULL THEN
        FOR v_src IN
            SELECT id FROM chunk_method
            WHERE is_system = TRUE
              AND name IN ('XLSX | Q&A', 'XLSX | Workbook')
        LOOP
            UPDATE knowledge_base_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
            UPDATE chat_asset SET chunk_method_id = v_dst, updated_at = NOW()
            WHERE chunk_method_id = v_src;
        END LOOP;
    END IF;

    -- Delete obsolete system rows only (custom methods with same names are kept)
    DELETE FROM chunk_method
    WHERE is_system = TRUE
      AND name IN (
          'PDF | Financial',
          'PDF | Circular',
          'PDF | Brochure',
          'PDF | Statute',
          'PDF | To Image To Text',
          'XLSX | Q&A',
          'XLSX | Workbook'
      );
END $$;
-- <<< end absorbed 202611_47_chunk_method_streamline.sql

-- >>> begin absorbed 202611_50_kb_image_model_setting.sql
-- Ensure KB image-model app settings exist for RAG vision (image_vision.py).
-- Canonical key: knowledge_base_image_model
-- Legacy key: kBase_Image_Model (still read by older Worker images)
--
-- Default on empty / missing / obsolete qwen-vl-plus → qwen3.8-27b (GB10 LocalLLM).
-- Does not overwrite an already-customized value (e.g. qwen3-omni-flash).
-- Idempotent.

DO $$
DECLARE
  v_user_id UUID;
  v_model TEXT := 'qwen3.8-27b';
  v_cur TEXT;
BEGIN
  SELECT id INTO v_user_id FROM public."user" WHERE username = 'ddxeda' LIMIT 1;
  IF v_user_id IS NULL THEN
    SELECT id INTO v_user_id FROM public."user" ORDER BY created_at NULLS LAST LIMIT 1;
  END IF;
  IF v_user_id IS NULL THEN
    RAISE NOTICE '202611_50: no user for app_setting audit columns; skip';
    RETURN;
  END IF;

  -- Canonical key (init seed name)
  SELECT value INTO v_cur FROM app_setting WHERE name = 'knowledge_base_image_model';
  IF NOT FOUND THEN
    INSERT INTO app_setting (name, value, options, created_by, updated_by)
    VALUES ('knowledge_base_image_model', v_model, NULL, v_user_id, v_user_id);
  ELSIF trim(coalesce(v_cur, '')) = '' OR trim(v_cur) IN ('qwen-vl-plus', 'qwen-vl-max') THEN
    UPDATE app_setting
    SET value = v_model,
        updated_by = v_user_id,
        updated_at = timezone('UTC', now())
    WHERE name = 'knowledge_base_image_model';
  END IF;

  -- Legacy key for Workers that still look up kBase_Image_Model only
  SELECT value INTO v_cur FROM app_setting WHERE name = 'kBase_Image_Model';
  IF NOT FOUND THEN
    INSERT INTO app_setting (name, value, options, created_by, updated_by)
    VALUES ('kBase_Image_Model', v_model, NULL, v_user_id, v_user_id);
  ELSIF trim(coalesce(v_cur, '')) = '' OR trim(v_cur) IN ('qwen-vl-plus', 'qwen-vl-max') THEN
    UPDATE app_setting
    SET value = v_model,
        updated_by = v_user_id,
        updated_at = timezone('UTC', now())
    WHERE name = 'kBase_Image_Model';
  END IF;
END $$;
-- <<< end absorbed 202611_50_kb_image_model_setting.sql

