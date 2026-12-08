CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE OR REPLACE FUNCTION uuid_generate_v7() RETURNS uuid AS $$
SELECT encode(
        set_bit(
            set_bit(
                overlay(
                    uuid_send(gen_random_uuid()) PLACING substring(
                        int8send(
                            floor(
                                extract(
                                    epoch
                                    FROM clock_timestamp()
                                ) * 1000
                            )::bigint
                        )
                        FROM 3 FOR 6
                    )
                    FROM 1 FOR 6
                ),
                52,
                1
            ),
            53,
            1
        ),
        'hex'
    )::uuid;
$$ LANGUAGE SQL;
CREATE TABLE "user" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    auth_method VARCHAR NOT null,
    username VARCHAR UNIQUE NOT NULL,
    hashed_password VARCHAR,
    google_access_token VARCHAR,
    azure_access_token VARCHAR,
    last_login_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,
    status VARCHAR DEFAULT 'active',
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE user_profile (
    user_id UUID PRIMARY KEY,
    email VARCHAR UNIQUE NOT NULL,
    first_name VARCHAR,
    last_name VARCHAR,
    organization VARCHAR,
    job_title VARCHAR,
    department VARCHAR,
    location VARCHAR,
    language VARCHAR DEFAULT 'en',
    theme INTEGER DEFAULT 2,
    show_profile_avatar BOOLEAN,
    show_ai_avatar BOOLEAN,
    date_format VARCHAR DEFAULT 'yyyy-MM-dd',
    time_format VARCHAR DEFAULT 'HH:mm:ss',
    recent_in_grid INT,
    pinned_access INT,
    chat_list_recency_days INT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE "role" (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    name VARCHAR UNIQUE NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    can_create BOOLEAN DEFAULT FALSE,
    can_read BOOLEAN DEFAULT FALSE,
    can_update BOOLEAN DEFAULT FALSE,
    can_delete BOOLEAN DEFAULT FALSE,
    can_run BOOLEAN DEFAULT FALSE,
    can_export BOOLEAN DEFAULT FALSE,
    can_administer BOOLEAN DEFAULT TRUE,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE app_module (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    name VARCHAR UNIQUE NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE user_role (
    user_id UUID NOT NULL,
    role_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    CONSTRAINT fk_role FOREIGN KEY (role_id) REFERENCES "role"(id) ON DELETE RESTRICT
);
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
CREATE TABLE category (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,
    color VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE team (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    name VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE knowledge_base (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,
    description VARCHAR,
    type VARCHAR NOT NULL,
    identity_definitions TEXT,
    instructions TEXT,
    tone VARCHAR,
    strictness VARCHAR,
    embedding_model VARCHAR,
    chunk_size INTEGER,
    asset_path VARCHAR,
    worker_id UUID,
    category_id UUID,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES category(id) ON DELETE SET NULL
);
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
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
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
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    UNIQUE (user_id, name)
);
CREATE INDEX idx_ucrp_user_id ON user_chat_response_preference (user_id);
CREATE TABLE assistant (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    is_template BOOLEAN NOT NULL DEFAULT FALSE,
    is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,
    description VARCHAR,
    type VARCHAR NOT NULL,
    model VARCHAR NOT NULL,
    embedding_model VARCHAR,
    worker_id UUID,
    include_history BOOLEAN NOT NULL,
    show_assets BOOLEAN NOT NULL DEFAULT TRUE,
    tone VARCHAR NOT NULL,
    strictness VARCHAR NOT NULL,
    category_id UUID,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES category(id) ON DELETE SET NULL
);
CREATE TABLE shared_assistant (
    assistant_id UUID NOT NULL,
    shared_by_user_id UUID NOT NULL,
    shared_to_user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (
        assistant_id,
        shared_by_user_id,
        shared_to_user_id
    ),
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (shared_by_user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (shared_to_user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE database (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
    review_status VARCHAR NOT NULL DEFAULT 'open',
    name VARCHAR NOT NULL,
    description VARCHAR,
    type VARCHAR NOT null,
    host VARCHAR,
    port INT,
    schema_name VARCHAR,
    database_name VARCHAR,
    table_name VARCHAR,
    username VARCHAR,
    password VARCHAR,
    access_id VARCHAR,
    access_key VARCHAR,
    project VARCHAR,
    endpoint VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE user_team (
    user_id UUID NOT NULL,
    team_id UUID NOT NULL,
    role_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, team_id, role_id),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    CONSTRAINT fk_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE RESTRICT,
    CONSTRAINT fk_role FOREIGN KEY (role_id) REFERENCES "role"(id) ON DELETE RESTRICT
);
CREATE TABLE knowledge_base_team (
    knowledge_base_id UUID NOT NULL,
    team_id UUID NOT NULL,
    instructions TEXT,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (knowledge_base_id, team_id),
    CONSTRAINT fk_knowledge_base FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    CONSTRAINT fk_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE RESTRICT
);
COMMENT ON COLUMN knowledge_base_team.instructions IS
  'Layer 2 team additional instruction/condition inserted into this KB guardrail when chat.active_team_id matches.';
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
COMMENT ON TABLE resource_edit_lock IS
  'Soft edit lease: one row per resource; expired leases are reclaimable.';
CREATE TABLE assistant_team (
    assistant_id UUID NOT NULL,
    team_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (assistant_id, team_id),
    CONSTRAINT fk_assistant FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    CONSTRAINT fk_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE RESTRICT
);
CREATE TABLE database_team (
    database_id UUID NOT NULL,
    team_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (database_id, team_id),
    CONSTRAINT fk_database FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    CONSTRAINT fk_team FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE RESTRICT
);
CREATE TABLE activity (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID,
    app_source VARCHAR NOT NULL,
    app_id UUID,
    action VARCHAR NOT NULL,
    resource_type VARCHAR,
    resource_id UUID,
    resource_name VARCHAR,
    metadata JSON,
    status VARCHAR NULL,
    created_by UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE license (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    type varchar,
    organization VARCHAR NOT NULL,
    location VARCHAR,
    department VARCHAR,
    key VARCHAR UNIQUE NOT NULL,
    activation_key VARCHAR,
    max_license INTEGER NOT NULL,
    allocated_license INTEGER DEFAULT 0,
    product varchar NOT NULL,
    expiry_date TIMESTAMP WITH TIME ZONE,
    machine_id VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE subscription (
    user_id UUID,
    license_id UUID NOT NULL,
    created_by UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (license_id) REFERENCES license(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE shared_knowledge_base (
    knowledge_base_id UUID NOT NULL,
    shared_by_user_id UUID NOT NULL,
    shared_to_user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (
        knowledge_base_id,
        shared_by_user_id,
        shared_to_user_id
    ),
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (shared_by_user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (shared_to_user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE assistant_knowledge_base (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    knowledge_base_id UUID,
    user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE
    SET NULL,
        FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE assistant_prompt (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    prompt TEXT NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(assistant_id, name),
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE chat_prompt (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    query_prompt TEXT NOT NULL,
    reply_instruction_prompt TEXT NOT NULL,
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE workspace_prompt (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    prompt TEXT NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE cascade,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE smartflow_pipeline
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    smartflow_id UUID NOT NULL,
    user_id UUID NOT NULL,
    assistant_id UUID NOT NULL,
    version INTEGER NOT NULL,
    is_draft BOOLEAN NOT NULL DEFAULT TRUE,
    name VARCHAR NOT NULL,
    display_name VARCHAR,
    status VARCHAR NOT NULL DEFAULT 'active',
    chat_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
    published_at TIMESTAMPTZ,
    published_message VARCHAR,
    published_by UUID,
    created_by UUID NOT NULL,                       
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE
);
CREATE TABLE chat (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    tag VARCHAR,
    knowledge_base_id UUID,
    additional_knowledge_base_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    model VARCHAR NOT NULL,
    language VARCHAR NOT NULL,
    chat_response_preference_id UUID,
    active_team_id UUID,
    selected_chat_prompt_id UUID,
    selected_workspace_prompt_id UUID,
    selected_smartflow_pipeline_id UUID,
    is_pinned BOOLEAN,
    last_activity_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_output_at TIMESTAMPTZ,
    last_output_path VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE cascade,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (selected_smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE SET NULL,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL,
    FOREIGN KEY (chat_response_preference_id) REFERENCES user_chat_response_preference(id) ON DELETE SET NULL,
    FOREIGN KEY (active_team_id) REFERENCES team(id) ON DELETE SET NULL
);
COMMENT ON COLUMN chat.active_team_id IS
  'Sticky active team for Layer 2 team guardrail overlay; null = no team additional. Distinct from chat_team sharing.';
CREATE INDEX idx_chat_knowledge_base_id ON chat (knowledge_base_id);
COMMENT ON COLUMN chat.additional_knowledge_base_ids IS
  'Sticky Additional KB ids (UUID strings) for this conversation; Primary is knowledge_base_id.';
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
CREATE TABLE workspace_chat (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    model VARCHAR NOT NULL,
    language VARCHAR NOT NULL,
    last_activity_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_output_at TIMESTAMPTZ,
    last_output_path VARCHAR,
    selected_workspace_prompt_id UUID,
    is_pinned BOOLEAN,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE cascade,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE workspace_query (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID,
    workspace_chat_id UUID,
    user_id UUID NOT NULL,
    smartflow_pipeline_id UUID,
    smartflow_pipeline_display_name VARCHAR,
    type VARCHAR NOT NULL,
    query VARCHAR ,
    response VARCHAR,
    sql_query VARCHAR,
    asset_type VARCHAR,
    table_name VARCHAR,
    query_assistant_id UUID,
    query_chat_id UUID,
    message_id UUID,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (workspace_chat_id) REFERENCES workspace_chat(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE workspace_query_knowledge_base (
    workspace_query_id UUID NOT NULL,
    knowledge_base_id UUID NOT NULL,
    user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (workspace_query_id, knowledge_base_id),
    FOREIGN KEY (workspace_query_id) REFERENCES workspace_query(id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE tag (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    assistant_id UUID,
    knowledge_base_id UUID,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assistant_id) references assistant(id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_id) references knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE asset (
    id UUID NOT NULL DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    type VARCHAR NOT NULL,
    location VARCHAR,
    name VARCHAR,
    classification VARCHAR,
    sensitivity VARCHAR,
    summary VARCHAR,
    database_id UUID,
    metadata JSON,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id, user_id),
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE chunk_method (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,
    method VARCHAR NOT NULL,
    config VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE knowledge_base_asset (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    knowledge_base_id UUID NOT NULL,
    asset_id UUID NOT NULL,
    user_id UUID NOT NULL,
    web_depth INT,
    status VARCHAR,
    chunk_method_id UUID,
    processed_at TIMESTAMPTZ,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (knowledge_base_id, asset_id),
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (chunk_method_id) REFERENCES chunk_method(id) ON DELETE RESTRICT
);
CREATE TABLE knowledge_base_asset_keyword_tag (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    knowledge_base_id UUID NOT NULL,
    knowledge_base_asset_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_asset_id) REFERENCES knowledge_base_asset(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE chat_asset (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    chat_id UUID NOT NULL,
    asset_id UUID NOT NULL,
    user_id UUID NOT NULL,
    web_depth INT,
    status VARCHAR,
    chunk_method_id UUID,
    processed_at TIMESTAMPTZ,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (chat_id, asset_id),
    FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE CASCADE,
    FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (chunk_method_id) REFERENCES chunk_method(id) ON DELETE RESTRICT
);
-- Phase 2: extract-without-embed catalog (blob on worker via extract_ref)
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
    UNIQUE (asset_id, user_id),
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (asset_id, user_id) REFERENCES asset(id, user_id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL,
    FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE SET NULL
);
CREATE INDEX idx_asset_extract_asset_id ON asset_extract (asset_id);
CREATE INDEX idx_asset_extract_kb_id ON asset_extract (knowledge_base_id);
CREATE INDEX idx_asset_extract_chat_id ON asset_extract (chat_id);
CREATE TABLE app_setting (
    name VARCHAR PRIMARY KEY,
    value VARCHAR,
    options JSON,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE database_table (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    database_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    description VARCHAR,
    is_manual BOOLEAN DEFAULT FALSE,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE database_column (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    table_id UUID NOT NULL,
    database_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    data_type VARCHAR,
    size VARCHAR,
    description VARCHAR,
    is_primary_key BOOLEAN DEFAULT FALSE,
    is_foreign_key BOOLEAN DEFAULT FALSE,
    is_manual BOOLEAN DEFAULT FALSE,
    ordinal_position INT,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (table_id) REFERENCES database_table(id) ON DELETE CASCADE,
    FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE database_relationship (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    database_id UUID NOT NULL,
    user_id UUID NOT NULL,
    parent_table_id UUID NOT NULL,
    child_table_id UUID NOT NULL,
    parent_column_id UUID NOT NULL,
    child_column_id UUID NOT NULL,
    type VARCHAR,
    is_manual BOOLEAN DEFAULT FALSE,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_table_id) REFERENCES database_table(id) ON DELETE RESTRICT,
    FOREIGN KEY (child_table_id) REFERENCES database_table(id) ON DELETE RESTRICT,
    FOREIGN KEY (parent_column_id) REFERENCES database_column(id) ON DELETE RESTRICT,
    FOREIGN KEY (child_column_id) REFERENCES database_column(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE database_keyword_tag (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    database_id UUID NOT NULL,
    user_id UUID NOT NULL,
    table_id UUID,
    column_id UUID,
    name VARCHAR NOT NULL,
    is_manual BOOLEAN DEFAULT FALSE,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    FOREIGN KEY (table_id) REFERENCES database_table(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE database_row_level_security (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    database_id UUID NOT NULL,
    table_id UUID NOT NULL,
    column_id UUID NOT NULL,
    operator VARCHAR NOT NULL,
    control_field VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (database_id) REFERENCES database(id) ON DELETE CASCADE,
    FOREIGN KEY (table_id) REFERENCES database_table(id) ON DELETE RESTRICT,
    FOREIGN KEY (column_id) REFERENCES database_column(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE stop_word (
    id SERIAL PRIMARY KEY,
    language VARCHAR NOT NULL,
    word VARCHAR NOT NULL,
    is_manual BOOLEAN DEFAULT FALSE,
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (language, word)
);
CREATE TABLE connection (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    web_url VARCHAR,
    access_token VARCHAR,
    refresh_token VARCHAR,
    expires_at TIMESTAMPTZ,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE cloud_provider (
    provider VARCHAR PRIMARY KEY,
    settings JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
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
CREATE TABLE control_field(
    name VARCHAR PRIMARY KEY,
    label VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE user_access_control(
	user_id UUID PRIMARY KEY,
    control_field_1 VARCHAR,
    control_field_2 VARCHAR,
    control_field_3 VARCHAR,
    control_field_4 VARCHAR,
    control_field_5 VARCHAR,
    control_field_6 VARCHAR,
    control_field_7 VARCHAR,
    control_field_8 VARCHAR,
    control_field_9 VARCHAR,
    control_field_10 VARCHAR,
    control_field_11 VARCHAR,
    control_field_12 VARCHAR,
    control_field_13 VARCHAR,
    control_field_14 VARCHAR,
    control_field_15 VARCHAR,
	created_by UUID NOT NULL,
	created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
	updated_by UUID NOT NULL,
	updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE tone_strictness
(
	id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    tone VARCHAR NOT NULL,
    strictness VARCHAR NOT NULL,
    prompt VARCHAR,
	temperature DOUBLE PRECISION,
    created_by UUID,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (tone, strictness)
);
CREATE TABLE prompt_purpose
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    type VARCHAR NOT NULL,                
    purpose VARCHAR NOT NULL,              
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP    
);
CREATE TABLE prompt_template
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    purpose_id UUID NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,       
    prompt VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (purpose_id) REFERENCES prompt_purpose(id)
);
CREATE TABLE prompt_component
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    type VARCHAR NOT NULL,
    name VARCHAR NOT NULL,       
    prompt VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE smartflow_tool
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    is_input BOOLEAN NOT NULL DEFAULT FALSE,
    is_variable BOOLEAN NOT NULL DEFAULT FALSE,
    action VARCHAR NOT NULL,
    content VARCHAR NOT NULL,
    tool VARCHAR NOT NULL,        
    name VARCHAR NOT NULL,
    output_suffix JSON,
    description VARCHAR,    
    status VARCHAR NOT NULL,
    display_column JSON,
    search_tags JSON,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE 
);
CREATE TABLE smartflow_step
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    smartflow_pipeline_id UUID NOT NULL,
    smartflow_tool_id UUID,
    seq_no integer NOT NULL,
    name VARCHAR NOT NULL,
    status VARCHAR NOT NULL DEFAULT 'active',
    output_name VARCHAR,
    position_x DOUBLE PRECISION,
    position_y DOUBLE PRECISION,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE
);
CREATE TABLE smartflow_group
(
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
CREATE TABLE smartflow_step_tool_param
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    smartflow_pipeline_id UUID NOT NULL,    
    smartflow_step_id UUID NOT NULL,
    smartflow_tool_id UUID NOT NULL,
    type VARCHAR NOT NULL,
    name VARCHAR NOT NULL,
    is_variable BOOLEAN NOT NULL DEFAULT FALSE,
    value VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_step_id) REFERENCES smartflow_step(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_tool_id) REFERENCES smartflow_tool(id) ON DELETE CASCADE
);
CREATE TABLE smartflow_tool_param
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    smartflow_tool_id UUID NOT NULL,
    seq_no integer NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT TRUE,
    name VARCHAR NOT NULL,
    description VARCHAR,
    type VARCHAR NOT NULL,
    allow_variable BOOLEAN NOT NULL DEFAULT FALSE,
    options JSON,
    default_value VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_tool_id) REFERENCES smartflow_tool(id) ON DELETE CASCADE
);
CREATE TABLE smartflow_pipeline_execution
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    worker_id UUID NOT NULL,
    smartflow_pipeline_id UUID,
    smartflow_id UUID NOT NULL,
    type VARCHAR,
    name VARCHAR,
    status VARCHAR,
    info VARCHAR,
    input_token_count INT,
    output_token_count INT,
    token_count INT,
    start_at TIMESTAMPTZ,
    end_at TIMESTAMPTZ,
    duration DOUBLE PRECISION,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE
);
CREATE TABLE smartflow_step_execution
(
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    worker_id UUID NOT NULL,
    smartflow_pipeline_id UUID,
    smartflow_id UUID NOT NULL,
    smartflow_step_id UUID,
    smartflow_tool_id UUID,
    smartflow_pipeline_execution_id UUID,
    type VARCHAR,
    name VARCHAR,
    status VARCHAR,
    parameters JSON,
    start_at TIMESTAMPTZ,
    end_at TIMESTAMPTZ,
    duration DOUBLE PRECISION,
    info VARCHAR,
    metadata JSON,
    artifact JSON,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_step_id) REFERENCES smartflow_step(id) ON DELETE SET NULL
);
CREATE TABLE smartflow_schedule (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    smartflow_pipeline_id UUID,
    smartflow_id UUID NOT NULL,
    worker_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    frequency VARCHAR NOT NULL,
    cron_expression VARCHAR,
    timezone VARCHAR NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    input VARCHAR,
    start_at TIMESTAMPTZ ,
    end_at TIMESTAMPTZ,
    project_id UUID,
    project_process_id UUID,
    knowledge_base_id UUID,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE CASCADE,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE CASCADE
);
CREATE TABLE message (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    assistant_id UUID,
    chat_id UUID,
    workspace_chat_id UUID,
    smartflow_pipeline_id UUID,
    smartflow_step_id UUID,
    reply_to_message_id UUID,
    chat_execution_id UUID,
    smartflow_pipeline_execution_id UUID,
    smartflow_step_execution_id UUID,
    type VARCHAR NOT NULL,
    subtype VARCHAR NOT NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    is_error BOOLEAN NOT NULL DEFAULT FALSE,
    has_source BOOLEAN NOT NULL DEFAULT FALSE,
    conversation_group_index INT,
    knowledge_base_id UUID,
    additional_knowledge_base_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    primary_name VARCHAR,
    secondary_name VARCHAR,
    tertiary_name VARCHAR,
    text VARCHAR,
    info VARCHAR,
    is_workspace_query BOOLEAN NOT NULL DEFAULT FALSE,
    feedback INT,
    comment VARCHAR,
    model VARCHAR,
    language VARCHAR,
    embedding_model VARCHAR,
    prompt VARCHAR,
    engine_id UUID,
    worker_id UUID,
    embedding_engine_reference VARCHAR,
    input_token_count INT,
    output_token_count INT,
    token_count INT,
    image_count INT,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chat_id) REFERENCES chat(id) ON DELETE SET NULL,
    FOREIGN KEY (assistant_id) REFERENCES assistant(id) ON DELETE SET NULL,
    FOREIGN KEY (workspace_chat_id) REFERENCES workspace_chat(id) ON DELETE SET NULL,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE SET NULL,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE SET NULL,
    FOREIGN KEY (reply_to_message_id) REFERENCES message(id) ON DELETE SET NULL,
    FOREIGN KEY (smartflow_pipeline_id) REFERENCES smartflow_pipeline(id) ON DELETE SET NULL,
    FOREIGN KEY (smartflow_step_id) REFERENCES smartflow_step(id) ON DELETE SET NULL,
    FOREIGN KEY (knowledge_base_id) REFERENCES knowledge_base(id) ON DELETE SET NULL
  );
CREATE INDEX idx_message_chat_conversation_group
  ON message (chat_id, conversation_group_index)
  WHERE chat_id IS NOT NULL AND conversation_group_index IS NOT NULL;
CREATE INDEX idx_message_workspace_chat_conversation_group
  ON message (workspace_chat_id, conversation_group_index)
  WHERE workspace_chat_id IS NOT NULL AND conversation_group_index IS NOT NULL;
COMMENT ON COLUMN message.additional_knowledge_base_ids IS
  'Selected Additional KB ids snapshot for this turn; Primary is knowledge_base_id.';
CREATE TABLE message_source (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    message_id UUID NOT NULL,
    asset_id UUID,
    knowledge_base_id UUID,
    text VARCHAR NOT NULL,
    metadata VARCHAR,
    score FLOAT,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (message_id) REFERENCES message(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE project (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    description VARCHAR,
    reference VARCHAR,
    worker_id UUID NOT NULL,
    owner_id UUID NOT NULL,
    start_date TIMESTAMPTZ NOT NULL,
    end_date TIMESTAMPTZ,
    stop_date TIMESTAMPTZ,
    selected_process_id UUID,
    category_id UUID,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES category(id) ON DELETE SET NULL
);
CREATE TABLE project_reviewer (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (project_id, user_id),
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE project_assignee (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    user_id UUID NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (project_id, user_id),
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE project_requirement (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    allowed_file_types JSON NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (project_id, name),
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE
);
CREATE TABLE project_process (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL,
    project_id UUID NOT NULL,
    smartflow_pipeline_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_batch BOOLEAN NOT NULL DEFAULT FALSE,
    run_mode VARCHAR NOT NULL DEFAULT 'file',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);

ALTER TABLE project
    ADD FOREIGN KEY (selected_process_id) REFERENCES project_process(id) ON DELETE SET NULL;

CREATE TABLE project_file (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    user_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    location VARCHAR NOT NULL,
    status VARCHAR,
    last_process_id UUID,
    next_process_id UUID,
    processed_at TIMESTAMPTZ,
    extracted_content_raw VARCHAR,
    extracted_content JSON,
    approved_by UUID,
    approved_at TIMESTAMPTZ,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (approved_by) REFERENCES "user"(id) ON DELETE SET NULL,
    FOREIGN KEY (last_process_id) REFERENCES project_process(id) ON DELETE SET NULL,
    FOREIGN KEY (next_process_id) REFERENCES project_process(id) ON DELETE SET NULL
);
CREATE TABLE project_file_comment (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_file_id UUID NOT NULL,
    user_id UUID NOT NULL,
    comment VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_file_id) REFERENCES project_file(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE project_user (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    user_id UUID NOT NULL,
    role VARCHAR NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (project_id, user_id),
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE
);
CREATE TABLE project_config (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    project_id UUID NOT NULL,
    name VARCHAR NOT NULL,
    value VARCHAR,
    source VARCHAR,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES project(id) ON DELETE CASCADE
);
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

-- Left-menu Chat planner trace (Phase 0+). message.chat_execution_id may equal chat_plan_execution.id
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
CREATE INDEX idx_chat_plan_execution_chat_id ON chat_plan_execution (chat_id);
CREATE INDEX idx_chat_plan_execution_user_message_id ON chat_plan_execution (user_message_id);
CREATE INDEX idx_chat_plan_step_execution_id ON chat_plan_step (chat_plan_execution_id);

-- Turn-level Q&A summary for left-menu Chat (admin Chat Messages screen).
-- Correlates to message LLM logs via chat_execution_id.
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
CREATE UNIQUE INDEX uq_chat_message_chat_execution_id
    ON chat_message (chat_execution_id) WHERE chat_execution_id IS NOT NULL;
CREATE INDEX idx_chat_message_created_at ON chat_message (created_at DESC);
CREATE INDEX idx_chat_message_chat_id ON chat_message (chat_id);
CREATE INDEX idx_chat_message_user_id ON chat_message (user_id);

-- D04.3: reusable Chat structured output registry
CREATE TABLE chat_artifact (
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
CREATE INDEX idx_chat_artifact_chat_id ON chat_artifact (chat_id);
CREATE INDEX idx_chat_artifact_user_chat ON chat_artifact (user_id, chat_id);
CREATE INDEX idx_chat_artifact_chat_lane
  ON chat_artifact (chat_id, conversation_group_index)
  WHERE conversation_group_index IS NOT NULL;
CREATE INDEX idx_chat_artifact_execution_id
  ON chat_artifact (execution_id)
  WHERE execution_id IS NOT NULL;
CREATE INDEX idx_chat_artifact_created_at
  ON chat_artifact (chat_id, created_at DESC);

-- D10.2: Dataset KB table/view allowlist (empty = deny-all)
CREATE TABLE knowledge_base_dataset_allowlist (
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
CREATE INDEX ix_kb_dataset_allowlist_kb
    ON knowledge_base_dataset_allowlist (knowledge_base_id);
CREATE INDEX ix_kb_dataset_allowlist_database
    ON knowledge_base_dataset_allowlist (database_id);

-- Asset scanning catalogs + per-asset outcomes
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
CREATE TABLE asset_tag (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    tag_type VARCHAR NOT NULL,
    name VARCHAR NOT NULL,
    tag_group_id UUID REFERENCES asset_tag_group(id) ON DELETE SET NULL,
    tag_class_id UUID REFERENCES asset_tag_class(id) ON DELETE SET NULL,
    tag_score INT,
    market_pack VARCHAR NOT NULL DEFAULT 'global',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE asset_rule (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    rule_ref VARCHAR NOT NULL,
    rule_type VARCHAR NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    priority INT NOT NULL DEFAULT 0,
    rule_config JSONB NOT NULL DEFAULT '[]'::jsonb,
    market_pack VARCHAR NOT NULL DEFAULT 'global',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE asset_rule_tag (
    rule_id UUID NOT NULL REFERENCES asset_rule(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES asset_tag(id) ON DELETE CASCADE,
    PRIMARY KEY (rule_id, tag_id)
);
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
CREATE TABLE asset_scan_variable (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    name VARCHAR NOT NULL,
    display_name VARCHAR,
    value_type VARCHAR NOT NULL DEFAULT 'static',
    value VARCHAR,
    market_pack VARCHAR NOT NULL DEFAULT 'global',
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, name)
);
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

GRANT ALL PRIVILEGES ON DATABASE ddxEDB TO ddxeda;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO ddxeda;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO ddxeda;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL PRIVILEGES ON TABLES TO ddxeda;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL PRIVILEGES ON SEQUENCES TO ddxeda;