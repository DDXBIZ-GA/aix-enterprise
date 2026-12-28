-- Access model: system_scope, user_scope, team_role, team_role_scope.
-- Collapses login roles onto User and moves user_team.role_id to team_role.
-- Safe to run more than once.

-- Access model Phase 1: system_scope, user_scope
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'system_scope'
  ) THEN
    CREATE TABLE system_scope (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      scope_key VARCHAR UNIQUE NOT NULL,
      scope_type VARCHAR NOT NULL,
      scope_wildcard VARCHAR NOT NULL,
      scope_crud JSON NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'user_scope'
  ) THEN
    CREATE TABLE user_scope (
      user_id UUID NOT NULL,
      scope_key VARCHAR NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (user_id, scope_key),
      CONSTRAINT fk_user_scope_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
      CONSTRAINT fk_user_scope_key FOREIGN KEY (scope_key) REFERENCES system_scope(scope_key) ON DELETE RESTRICT
    );
  END IF;
END $$;

DO $$
DECLARE
  actor_id UUID;
  user_role_id UUID;
BEGIN
  SELECT id INTO actor_id FROM "user" WHERE username = 'ddxeda' LIMIT 1;
  IF actor_id IS NULL THEN
    RETURN;
  END IF;

  INSERT INTO "role" (id, name, is_default, can_create, can_read, can_update, can_delete, can_run, can_export, can_administer, created_by, updated_by)
  SELECT uuid_generate_v7(), 'User', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, actor_id, actor_id
  WHERE NOT EXISTS (SELECT 1 FROM "role" WHERE name = 'User');

  SELECT id INTO user_role_id FROM "role" WHERE name = 'User' LIMIT 1;

  UPDATE "role"
  SET can_create = TRUE,
      can_read = TRUE,
      can_update = TRUE,
      can_delete = TRUE,
      can_run = TRUE,
      can_export = TRUE,
      can_administer = FALSE,
      updated_by = actor_id
  WHERE id = user_role_id;

  INSERT INTO system_scope (scope_key, scope_type, scope_wildcard, scope_crud, created_by, updated_by)
  SELECT v.scope_key, v.scope_type, v.scope_wildcard, v.scope_crud::json, actor_id, actor_id
  FROM (
    VALUES
      ('basic.menu.all', 'menu_access', 'basic.menu.all', '["Read"]'),
      ('user.list', 'user', 'user.list', '["Read"]'),
      ('admin.menu.systemsetting', 'menu_access', 'admin.menu.systemsetting', '["Read"]'),
      ('admin.menu.accessmanagement', 'menu_access', 'admin.menu.accessmanagement', '["Read"]'),
      ('admin.menu.aimanagement', 'menu_access', 'admin.menu.aimanagement', '["Read"]'),
      ('knowledgebase.full', 'knowledgebase', 'knowledgebase.*', '["Create", "Read", "Update", "Delete"]'),
      ('knowledgebase.create', 'knowledgebase', 'knowledgebase.create', '["Create"]'),
      ('knowledgebase.read', 'knowledgebase', 'knowledgebase.read', '["Read"]'),
      ('knowledgebase.update', 'knowledgebase', 'knowledgebase.update', '["Update"]'),
      ('knowledgebase.delete', 'knowledgebase', 'knowledgebase.delete', '["Delete"]'),
      ('knowledgebase.share', 'knowledgebase', 'knowledgebase.share', '["Update"]'),
      ('knowledgebase.export', 'knowledgebase', 'knowledgebase.export', '["Export"]'),
      ('knowledgebase.asset.full', 'knowledgebase.asset', 'knowledgebase.asset.*', '["Create", "Read", "Update", "Delete"]'),
      ('knowledgebase.asset.add', 'knowledgebase.asset', 'knowledgebase.asset.add', '["Create"]'),
      ('knowledgebase.asset.read', 'knowledgebase.asset', 'knowledgebase.asset.read', '["Read"]'),
      ('knowledgebase.asset.update', 'knowledgebase.asset', 'knowledgebase.asset.update', '["Update"]'),
      ('knowledgebase.asset.delete', 'knowledgebase.asset', 'knowledgebase.asset.delete', '["Delete"]'),
      ('knowledgebase.asset.process', 'knowledgebase.asset', 'knowledgebase.asset.process', '["Run"]'),
      ('knowledgebase.asset.export', 'knowledgebase.asset', 'knowledgebase.asset.export', '["Export"]'),
      ('chat.full', 'chat', 'chat.*', '["Create", "Read", "Update", "Delete"]'),
      ('chat.create', 'chat', 'chat.create', '["Create"]'),
      ('chat.read', 'chat', 'chat.read', '["Read"]'),
      ('chat.update', 'chat', 'chat.update', '["Update"]'),
      ('chat.delete', 'chat', 'chat.delete', '["Delete"]'),
      ('chat.run', 'chat', 'chat.run', '["Run"]'),
      ('chat.export', 'chat', 'chat.export', '["Export"]'),
      ('chat.share', 'chat', 'chat.share', '["Update"]'),
      ('assistant.full', 'assistant', 'assistant.*', '["Create", "Read", "Update", "Delete"]'),
      ('assistant.create', 'assistant', 'assistant.create', '["Create"]'),
      ('assistant.read', 'assistant', 'assistant.read', '["Read"]'),
      ('assistant.update', 'assistant', 'assistant.update', '["Update"]'),
      ('assistant.delete', 'assistant', 'assistant.delete', '["Delete"]'),
      ('assistant.run', 'assistant', 'assistant.run', '["Run"]'),
      ('assistant.export', 'assistant', 'assistant.export', '["Export"]'),
      ('assistant.share', 'assistant', 'assistant.share', '["Update"]'),
      ('smartflow.full', 'smartflow', 'smartflow.*', '["Create", "Read", "Update", "Delete"]'),
      ('smartflow.create', 'smartflow', 'smartflow.create', '["Create"]'),
      ('smartflow.read', 'smartflow', 'smartflow.read', '["Read"]'),
      ('smartflow.update', 'smartflow', 'smartflow.update', '["Update"]'),
      ('smartflow.delete', 'smartflow', 'smartflow.delete', '["Delete"]'),
      ('smartflow.run', 'smartflow', 'smartflow.run', '["Run"]'),
      ('smartflow.export', 'smartflow', 'smartflow.export', '["Export"]'),
      ('smartflow.share', 'smartflow', 'smartflow.share', '["Update"]'),
      ('database.full', 'database', 'database.*', '["Create", "Read", "Update", "Delete"]'),
      ('database.create', 'database', 'database.create', '["Create"]'),
      ('database.read', 'database', 'database.read', '["Read"]'),
      ('database.update', 'database', 'database.update', '["Update"]'),
      ('database.delete', 'database', 'database.delete', '["Delete"]'),
      ('database.share', 'database', 'database.share', '["Update"]'),
      ('database.export', 'database', 'database.export', '["Export"]'),
      ('project.full', 'project', 'project.*', '["Create", "Read", "Update", "Delete"]'),
      ('project.create', 'project', 'project.create', '["Create"]'),
      ('project.read', 'project', 'project.read', '["Read"]'),
      ('project.update', 'project', 'project.update', '["Update"]'),
      ('project.delete', 'project', 'project.delete', '["Delete"]'),
      ('project.export', 'project', 'project.export', '["Export"]'),
      ('automation.full', 'automation', 'automation.*', '["Create", "Read", "Update", "Delete"]'),
      ('automation.read', 'automation', 'automation.read', '["Read"]'),
      ('monitoring.chat-message.read', 'monitoring', 'monitoring.chat-message.read', '["Read"]'),
      ('monitoring.llm-log.read', 'monitoring', 'monitoring.llm-log.read', '["Read"]'),
      ('monitoring.user-actions.read', 'monitoring', 'monitoring.user-actions.read', '["Read"]'),
      ('smartflow.tool.admin', 'smartflow', 'smartflow.tool.admin', '["Update"]'),
      ('project.assignee.admin', 'project', 'project.assignee.admin', '["Update"]')
  ) AS v(scope_key, scope_type, scope_wildcard, scope_crud)
  WHERE NOT EXISTS (
    SELECT 1 FROM system_scope s WHERE s.scope_key = v.scope_key
  );

  -- Keep one membership row per user before collapsing onto the User role.
  DELETE FROM user_role a
  USING user_role b
  WHERE a.user_id = b.user_id
    AND a.ctid < b.ctid;

  UPDATE user_role
  SET role_id = user_role_id,
      updated_by = actor_id
  WHERE role_id <> user_role_id;

  -- Legacy memberships still point at login roles. Do not auto-map.
  -- Once fk_team_role exists, user_team.role_id is a team_role id and is left alone.
  IF EXISTS (
    SELECT 1
    FROM information_schema.table_constraints
    WHERE table_name = 'user_team'
      AND constraint_name = 'fk_role'
  ) THEN
    DELETE FROM user_team;
    ALTER TABLE user_team DROP CONSTRAINT fk_role;
  END IF;

  DELETE FROM "role"
  WHERE name <> 'User'
    AND NOT EXISTS (SELECT 1 FROM user_role ur WHERE ur.role_id = "role".id)
    AND NOT EXISTS (SELECT 1 FROM user_team ut WHERE ut.role_id = "role".id);

  INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
  SELECT us.user_id, 'basic.menu.all', actor_id, actor_id
  FROM user_scope us
  WHERE us.scope_key = 'basic.full'
    AND NOT EXISTS (
      SELECT 1 FROM user_scope existing
      WHERE existing.user_id = us.user_id AND existing.scope_key = 'basic.menu.all'
    );

  INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
  SELECT us.user_id, v.scope_key, actor_id, actor_id
  FROM user_scope us
  CROSS JOIN (
    VALUES
      ('admin.menu.systemsetting'),
      ('admin.menu.accessmanagement'),
      ('admin.menu.aimanagement')
  ) AS v(scope_key)
  WHERE us.scope_key = 'admin.full'
    AND NOT EXISTS (
      SELECT 1 FROM user_scope existing
      WHERE existing.user_id = us.user_id AND existing.scope_key = v.scope_key
    );

  DELETE FROM user_scope
  WHERE scope_key IN ('basic.full', 'admin.full');

  IF EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'team_scope'
  ) THEN
    DELETE FROM team_scope
    WHERE scope_key IN ('basic.full', 'admin.full');
  END IF;

  DELETE FROM system_scope
  WHERE scope_key IN ('basic.full', 'admin.full');

  INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
  SELECT u.id, 'basic.menu.all', actor_id, actor_id
  FROM "user" u
  WHERE u.status = 'active'
    AND NOT EXISTS (
      SELECT 1 FROM user_scope us
      WHERE us.user_id = u.id AND us.scope_key = 'basic.menu.all'
    );

  INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
  SELECT u.id, 'user.list', actor_id, actor_id
  FROM "user" u
  WHERE u.status = 'active'
    AND NOT EXISTS (
      SELECT 1 FROM user_scope us
      WHERE us.user_id = u.id AND us.scope_key = 'user.list'
    );

  INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
  SELECT actor_id, v.scope_key, actor_id, actor_id
  FROM (
    VALUES
      ('user.list'),
      ('admin.menu.systemsetting'),
      ('admin.menu.accessmanagement'),
      ('admin.menu.aimanagement')
  ) AS v(scope_key)
  WHERE NOT EXISTS (
    SELECT 1 FROM user_scope us
    WHERE us.user_id = actor_id AND us.scope_key = v.scope_key
  );
END $$;

-- Access model Phase 3: team_role, team_role_scope; drop unused team_scope
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'team_role'
  ) THEN
    CREATE TABLE team_role (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
      name VARCHAR NOT NULL,
      team_id UUID NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT fk_team_role_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE CASCADE,
      CONSTRAINT uq_team_role_id_team UNIQUE (id, team_id)
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'team_role_scope'
  ) THEN
    CREATE TABLE team_role_scope (
      team_role_id UUID NOT NULL,
      scope_key VARCHAR NOT NULL,
      created_by UUID NOT NULL,
      created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      updated_by UUID NOT NULL,
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (team_role_id, scope_key),
      CONSTRAINT fk_team_role_scope_role FOREIGN KEY (team_role_id) REFERENCES team_role(id) ON DELETE CASCADE,
      CONSTRAINT fk_team_role_scope_key FOREIGN KEY (scope_key) REFERENCES system_scope(scope_key) ON DELETE RESTRICT
    );
  END IF;

  -- Existing memberships still point at login User. Do not auto-map.
  IF EXISTS (
    SELECT 1
    FROM information_schema.table_constraints
    WHERE table_name = 'user_team'
      AND constraint_name = 'fk_role'
  ) THEN
    DELETE FROM user_team;
    ALTER TABLE user_team DROP CONSTRAINT fk_role;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.table_constraints
    WHERE table_name = 'user_team'
      AND constraint_name = 'fk_team_role'
  ) THEN
    DELETE FROM user_team
    WHERE NOT EXISTS (
      SELECT 1 FROM team_role tr
      WHERE tr.id = user_team.role_id
        AND tr.team_id = user_team.team_id
    );
    ALTER TABLE user_team
      ADD CONSTRAINT fk_team_role
      FOREIGN KEY (role_id, team_id) REFERENCES team_role(id, team_id) ON DELETE RESTRICT;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_name = 'team_scope'
  ) THEN
    DROP TABLE team_scope;
  END IF;
END $$;

-- Rename admin.menu.ai_management to admin.menu.aimanagement
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM system_scope WHERE scope_key = 'admin.menu.ai_management'
  ) THEN
    INSERT INTO system_scope (scope_key, scope_type, scope_wildcard, scope_crud, created_by, updated_by)
    SELECT 'admin.menu.aimanagement', scope_type, 'admin.menu.aimanagement', scope_crud, created_by, updated_by
    FROM system_scope
    WHERE scope_key = 'admin.menu.ai_management'
      AND NOT EXISTS (
        SELECT 1 FROM system_scope WHERE scope_key = 'admin.menu.aimanagement'
      );

    INSERT INTO user_scope (user_id, scope_key, created_by, updated_by)
    SELECT user_id, 'admin.menu.aimanagement', created_by, updated_by
    FROM user_scope
    WHERE scope_key = 'admin.menu.ai_management'
      AND NOT EXISTS (
        SELECT 1 FROM user_scope existing
        WHERE existing.user_id = user_scope.user_id
          AND existing.scope_key = 'admin.menu.aimanagement'
      );

    DELETE FROM user_scope WHERE scope_key = 'admin.menu.ai_management';

    IF EXISTS (
      SELECT 1 FROM information_schema.tables WHERE table_name = 'team_role_scope'
    ) THEN
      INSERT INTO team_role_scope (team_role_id, scope_key, created_by, updated_by)
      SELECT team_role_id, 'admin.menu.aimanagement', created_by, updated_by
      FROM team_role_scope
      WHERE scope_key = 'admin.menu.ai_management'
        AND NOT EXISTS (
          SELECT 1 FROM team_role_scope existing
          WHERE existing.team_role_id = team_role_scope.team_role_id
            AND existing.scope_key = 'admin.menu.aimanagement'
        );

      DELETE FROM team_role_scope WHERE scope_key = 'admin.menu.ai_management';
    END IF;

    DELETE FROM system_scope WHERE scope_key = 'admin.menu.ai_management';
  END IF;
END $$;
