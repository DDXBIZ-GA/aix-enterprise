-- CREATE TABLE: user_app_module
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_name = 'user_app_module'
  ) THEN
    CREATE TABLE user_app_module (
      user_id UUID NOT NULL,
      app_module_id UUID NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, app_module_id),
      CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      CONSTRAINT fk_app_module FOREIGN KEY (app_module_id) REFERENCES app_module(id) ON DELETE RESTRICT
    );
  END IF;
END $$;

-- user_role: remove app_module_id (PK was user_id, role_id, app_module_id -> user_id, role_id)
-- Migrate existing module access into user_app_module first
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'user_role'
      AND column_name = 'app_module_id'
  ) THEN
    INSERT INTO user_app_module (user_id, app_module_id, created_by, created_at, updated_by, updated_at)
    SELECT DISTINCT ON (user_id, app_module_id)
      user_id, app_module_id, created_by, created_at, updated_by, updated_at
    FROM user_role
    ON CONFLICT (user_id, app_module_id) DO NOTHING;

    -- Collapse duplicate (user_id, role_id) rows before shrinking the PK
    DELETE FROM user_role a
    USING user_role b
    WHERE a.user_id = b.user_id
      AND a.role_id = b.role_id
      AND a.app_module_id > b.app_module_id;

    ALTER TABLE user_role DROP CONSTRAINT IF EXISTS fk_app_module;
    ALTER TABLE user_role DROP CONSTRAINT IF EXISTS user_role_pkey;
    ALTER TABLE user_role DROP COLUMN app_module_id;
    ALTER TABLE user_role ADD PRIMARY KEY (user_id, role_id);
  END IF;
END $$;

-- user_team: add role_id (PK was user_id, team_id -> user_id, team_id, role_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'user_team'
      AND column_name = 'role_id'
  ) THEN
    ALTER TABLE user_team ADD COLUMN role_id UUID;

    -- Backfill existing memberships with the default 'User' role when present
    UPDATE user_team
    SET role_id = (SELECT id FROM "role" WHERE name = 'User' LIMIT 1)
    WHERE role_id IS NULL;

    ALTER TABLE user_team ALTER COLUMN role_id SET NOT NULL;
    ALTER TABLE user_team DROP CONSTRAINT IF EXISTS user_team_pkey;
    ALTER TABLE user_team ADD PRIMARY KEY (user_id, team_id, role_id);
    ALTER TABLE user_team
      ADD CONSTRAINT fk_role FOREIGN KEY (role_id) REFERENCES "role"(id) ON DELETE RESTRICT;
  END IF;
END $$;

-- app_module: add Smartflow, remove Asset / Setting / InstantMessaging
DO $$
DECLARE
  actor_id UUID;
  smartflow_module_id UUID;
BEGIN
  SELECT id INTO actor_id
  FROM "user"
  ORDER BY created_at
  LIMIT 1;

  IF actor_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM app_module WHERE name = 'Smartflow'
  ) THEN
    smartflow_module_id := uuid_generate_v7();

    INSERT INTO app_module (id, name, created_by, updated_by)
    VALUES (smartflow_module_id, 'Smartflow', actor_id, actor_id);

    -- Grant Smartflow to users who had InstantMessaging (replacement) or Super Admin
    INSERT INTO user_app_module (user_id, app_module_id, created_by, updated_by)
    SELECT DISTINCT u.id, smartflow_module_id, actor_id, actor_id
    FROM "user" u
    WHERE EXISTS (
      SELECT 1
      FROM user_app_module uam
      JOIN app_module am ON am.id = uam.app_module_id
      WHERE uam.user_id = u.id
        AND am.name = 'InstantMessaging'
    )
    OR EXISTS (
      SELECT 1
      FROM user_role ur
      JOIN "role" r ON r.id = ur.role_id
      WHERE ur.user_id = u.id
        AND r.name = 'Super Admin'
    )
    ON CONFLICT (user_id, app_module_id) DO NOTHING;
  END IF;

  DELETE FROM user_app_module
  WHERE app_module_id IN (
    SELECT id FROM app_module WHERE name IN ('Asset', 'Setting', 'InstantMessaging')
  );

  DELETE FROM app_module
  WHERE name IN ('Asset', 'Setting', 'InstantMessaging');
END $$;

-- message: add knowledge_base_id
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'message'
      AND column_name = 'knowledge_base_id'
  ) THEN
    ALTER TABLE message ADD COLUMN knowledge_base_id UUID;
    ALTER TABLE message
      ADD CONSTRAINT message_knowledge_base_id_fkey
      FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL;
  END IF;
END $$;

-- role: add can_run, can_export (before can_administer)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'role'
      AND column_name = 'can_run'
  ) THEN
    ALTER TABLE "role" ADD COLUMN can_run BOOLEAN DEFAULT FALSE;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'role'
      AND column_name = 'can_export'
  ) THEN
    ALTER TABLE "role" ADD COLUMN can_export BOOLEAN DEFAULT FALSE;
  END IF;

  UPDATE "role"
  SET can_run = TRUE,
      can_export = TRUE
  WHERE name IN ('User', 'Super Admin');
END $$;

-- activity: rename action_reference* -> resource_*, description -> resource_name, info -> metadata
DO $$
DECLARE
  has_info BOOLEAN;
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'action_reference'
  ) AND NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'resource_type'
  ) THEN
    ALTER TABLE activity RENAME COLUMN action_reference TO resource_type;
  END IF;

  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'action_reference_id'
  ) AND NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'resource_id'
  ) THEN
    ALTER TABLE activity RENAME COLUMN action_reference_id TO resource_id;
  END IF;

  -- action_reference_description -> resource_name
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'action_reference_description'
  ) AND NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'resource_name'
  ) THEN
    ALTER TABLE activity RENAME COLUMN action_reference_description TO resource_name;
  ELSIF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'resource_name'
  ) THEN
    ALTER TABLE activity ADD COLUMN resource_name VARCHAR;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'activity'
      AND column_name = 'metadata'
  ) THEN
    ALTER TABLE activity ADD COLUMN metadata JSON;
  END IF;

  -- Recover description previously moved into metadata
  UPDATE activity
  SET resource_name = metadata->>'description',
      metadata = (metadata::jsonb - 'description')::json
  WHERE resource_name IS NULL
    AND metadata IS NOT NULL
    AND metadata::jsonb ? 'description';

  -- Clear empty metadata objects left after removing description
  UPDATE activity
  SET metadata = NULL
  WHERE metadata IS NOT NULL
    AND metadata::text IN ('{}', 'null');

  SELECT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'activity' AND column_name = 'action_reference_info'
  ) INTO has_info;

  IF has_info THEN
    EXECUTE $sql$
      UPDATE activity
      SET metadata = (
        COALESCE(metadata, '{}'::json)::jsonb || jsonb_strip_nulls(jsonb_build_object(
          'info', action_reference_info
        ))
      )::json
      WHERE action_reference_info IS NOT NULL
    $sql$;
  END IF;

  ALTER TABLE activity DROP COLUMN IF EXISTS action_reference_description;
  ALTER TABLE activity DROP COLUMN IF EXISTS action_reference_info;
  ALTER TABLE activity DROP COLUMN IF EXISTS ip;
END $$;

-- asset: change metadata from VARCHAR to JSON; normalize JSON null -> SQL NULL
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'asset'
      AND column_name = 'metadata'
      AND data_type IN ('character varying', 'text')
  ) THEN
    ALTER TABLE asset
      ALTER COLUMN metadata TYPE JSON
      USING CASE
        WHEN metadata IS NULL
          OR BTRIM(metadata) = ''
          OR LOWER(BTRIM(metadata)) IN ('null', '"null"')
        THEN NULL
        ELSE metadata::JSON
      END;
  END IF;

  -- Clean up rows that already became JSON null from an earlier cast
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'asset'
      AND column_name = 'metadata'
      AND data_type = 'json'
  ) THEN
    UPDATE asset
    SET metadata = NULL
    WHERE metadata IS NOT NULL
      AND metadata::text = 'null';
  END IF;
END $$;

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

-- knowledge_base: add chunk_size, asset_path
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'knowledge_base'
      AND column_name = 'chunk_size'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN chunk_size INTEGER;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'knowledge_base'
      AND column_name = 'asset_path'
  ) THEN
    ALTER TABLE knowledge_base ADD COLUMN asset_path VARCHAR;
  END IF;
END $$;

-- smartflow_tool: add search_tags
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'smartflow_tool'
      AND column_name = 'search_tags'
  ) THEN
    ALTER TABLE smartflow_tool ADD COLUMN search_tags JSON;
  END IF;
END $$;

-- smartflow_step: add canvas position_x / position_y
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'smartflow_step'
      AND column_name = 'position_x'
  ) THEN
    ALTER TABLE smartflow_step ADD COLUMN position_x DOUBLE PRECISION;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_name = 'smartflow_step'
      AND column_name = 'position_y'
  ) THEN
    ALTER TABLE smartflow_step ADD COLUMN position_y DOUBLE PRECISION;
  END IF;
END $$;

-- CREATE TABLE: smartflow_group
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_name = 'smartflow_group'
  ) THEN
    CREATE TABLE smartflow_group (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      user_id UUID NOT NULL,
      smartflow_pipeline_id UUID NOT NULL,
      name VARCHAR NOT NULL,
      color VARCHAR NOT NULL,
      position_x DOUBLE PRECISION,
      position_y DOUBLE PRECISION,
      width DOUBLE PRECISION,
      height DOUBLE PRECISION,
      created_by UUID NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE
    );
  END IF;
END $$;

-- CREATE TABLE: project_activity
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_name = 'project_activity'
  ) THEN
    CREATE TABLE project_activity (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      project_id UUID NOT NULL,
      user_id UUID,
      action VARCHAR NOT NULL,
      project_file_id UUID,
      project_file_name VARCHAR,
      project_process_id UUID,
      project_process_name VARCHAR,
      project_process_execution_id UUID,
      status VARCHAR,
      metadata JSON,
      created_by UUID,
      created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID,
      updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE,
      FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE SET NULL,
      FOREIGN KEY (project_file_id) REFERENCES project_file(id) ON DELETE SET NULL,
      FOREIGN KEY (project_process_id) REFERENCES project_process(id) ON DELETE SET NULL
    );
  END IF;
END $$;