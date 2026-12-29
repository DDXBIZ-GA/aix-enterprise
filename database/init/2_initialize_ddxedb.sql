DO
$$
DECLARE
    user_id UUID;
    user_role_id UUID;
    chat_module_id UUID;
    asset_module_id UUID;
    knowledge_base_module_id UUID;
    assistant_module_id UUID;
    database_module_id UUID;
    setting_module_id UUID;
    console_module_id UUID;
    instant_messaging_module_id UUID;
    project_module_id UUID;
    smartflow_module_id UUID;
    category_id UUID;
    response_purpose_id UUID;
    sql_generation_purpose_id UUID;
    workspace_purpose_id UUID;
    prompt_generation_purpose_id UUID;
    condense_query_purpose_id UUID;
    chat_purpose_id UUID;
    user_chat_purpose_id UUID;
BEGIN
    user_id := uuid_generate_v7();

    -- Insert the new user with the generated UUID
    INSERT INTO "user" (id, auth_method, username, hashed_password, created_by, updated_by)
    VALUES (
        user_id,
        'db',
        'ddxeda',
        crypt('v5!C*4gVapXtc', gen_salt('bf')),
        user_id,
        user_id
    );

    INSERT INTO "user_profile" (user_id, email, created_by, updated_by)
    VALUES (
        user_id,
        'ddxeda',
        user_id,
        user_id
    );


    -- Insert roles
    -- columns: can_create, can_read, can_update, can_delete, can_run, can_export, can_administer
    user_role_id := uuid_generate_v7();
    INSERT INTO "role" (id, name, is_default, can_create, can_read, can_update, can_delete, can_run, can_export, can_administer, created_by, updated_by) VALUES
        (user_role_id, 'User', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, user_id, user_id);

    -- Insert app modules
    chat_module_id := uuid_generate_v7();
    knowledge_base_module_id := uuid_generate_v7();
    assistant_module_id := uuid_generate_v7();
    database_module_id := uuid_generate_v7();
    console_module_id := uuid_generate_v7();
    project_module_id := uuid_generate_v7();
    smartflow_module_id := uuid_generate_v7();
    INSERT INTO app_module (id, name, created_by, updated_by) VALUES
        (chat_module_id, 'Chat', user_id, user_id),
        (knowledge_base_module_id, 'KnowledgeBase', user_id, user_id),
        (assistant_module_id, 'Assistant', user_id, user_id),
        (database_module_id, 'Database', user_id, user_id),
        (project_module_id, 'Project', user_id, user_id),
        (smartflow_module_id, 'Smartflow', user_id, user_id),
        (console_module_id, 'Console', user_id, user_id);

    INSERT INTO user_role (user_id, role_id, created_by, updated_by) VALUES
        (user_id, user_role_id, user_id, user_id);

    INSERT INTO system_scope (scope_key, scope_type, scope_wildcard, scope_crud, created_by, updated_by) VALUES
        ('basic.menu.all', 'menu_access', 'basic.menu.all', '["Read"]'::json, user_id, user_id),
        ('user.list', 'user', 'user.list', '["Read"]'::json, user_id, user_id),
        ('admin.menu.systemsetting', 'menu_access', 'admin.menu.systemsetting', '["Read"]'::json, user_id, user_id),
        ('admin.menu.accessmanagement', 'menu_access', 'admin.menu.accessmanagement', '["Read"]'::json, user_id, user_id),
        ('admin.menu.aimanagement', 'menu_access', 'admin.menu.aimanagement', '["Read"]'::json, user_id, user_id),
        ('knowledgebase.full', 'knowledgebase', 'knowledgebase.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('knowledgebase.create', 'knowledgebase', 'knowledgebase.create', '["Create"]'::json, user_id, user_id),
        ('knowledgebase.read', 'knowledgebase', 'knowledgebase.read', '["Read"]'::json, user_id, user_id),
        ('knowledgebase.update', 'knowledgebase', 'knowledgebase.update', '["Update"]'::json, user_id, user_id),
        ('knowledgebase.delete', 'knowledgebase', 'knowledgebase.delete', '["Delete"]'::json, user_id, user_id),
        ('knowledgebase.share', 'knowledgebase', 'knowledgebase.share', '["Update"]'::json, user_id, user_id),
        ('knowledgebase.export', 'knowledgebase', 'knowledgebase.export', '["Export"]'::json, user_id, user_id),
        ('knowledgebase.asset.full', 'knowledgebase.asset', 'knowledgebase.asset.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('knowledgebase.asset.add', 'knowledgebase.asset', 'knowledgebase.asset.add', '["Create"]'::json, user_id, user_id),
        ('knowledgebase.asset.read', 'knowledgebase.asset', 'knowledgebase.asset.read', '["Read"]'::json, user_id, user_id),
        ('knowledgebase.asset.update', 'knowledgebase.asset', 'knowledgebase.asset.update', '["Update"]'::json, user_id, user_id),
        ('knowledgebase.asset.delete', 'knowledgebase.asset', 'knowledgebase.asset.delete', '["Delete"]'::json, user_id, user_id),
        ('knowledgebase.asset.process', 'knowledgebase.asset', 'knowledgebase.asset.process', '["Run"]'::json, user_id, user_id),
        ('knowledgebase.asset.export', 'knowledgebase.asset', 'knowledgebase.asset.export', '["Export"]'::json, user_id, user_id),
        ('chat.full', 'chat', 'chat.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('chat.create', 'chat', 'chat.create', '["Create"]'::json, user_id, user_id),
        ('chat.read', 'chat', 'chat.read', '["Read"]'::json, user_id, user_id),
        ('chat.update', 'chat', 'chat.update', '["Update"]'::json, user_id, user_id),
        ('chat.delete', 'chat', 'chat.delete', '["Delete"]'::json, user_id, user_id),
        ('chat.run', 'chat', 'chat.run', '["Run"]'::json, user_id, user_id),
        ('chat.export', 'chat', 'chat.export', '["Export"]'::json, user_id, user_id),
        ('chat.share', 'chat', 'chat.share', '["Update"]'::json, user_id, user_id),
        ('assistant.full', 'assistant', 'assistant.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('assistant.create', 'assistant', 'assistant.create', '["Create"]'::json, user_id, user_id),
        ('assistant.read', 'assistant', 'assistant.read', '["Read"]'::json, user_id, user_id),
        ('assistant.update', 'assistant', 'assistant.update', '["Update"]'::json, user_id, user_id),
        ('assistant.delete', 'assistant', 'assistant.delete', '["Delete"]'::json, user_id, user_id),
        ('assistant.run', 'assistant', 'assistant.run', '["Run"]'::json, user_id, user_id),
        ('assistant.export', 'assistant', 'assistant.export', '["Export"]'::json, user_id, user_id),
        ('assistant.share', 'assistant', 'assistant.share', '["Update"]'::json, user_id, user_id),
        ('smartflow.full', 'smartflow', 'smartflow.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('smartflow.create', 'smartflow', 'smartflow.create', '["Create"]'::json, user_id, user_id),
        ('smartflow.read', 'smartflow', 'smartflow.read', '["Read"]'::json, user_id, user_id),
        ('smartflow.update', 'smartflow', 'smartflow.update', '["Update"]'::json, user_id, user_id),
        ('smartflow.delete', 'smartflow', 'smartflow.delete', '["Delete"]'::json, user_id, user_id),
        ('smartflow.run', 'smartflow', 'smartflow.run', '["Run"]'::json, user_id, user_id),
        ('smartflow.export', 'smartflow', 'smartflow.export', '["Export"]'::json, user_id, user_id),
        ('smartflow.share', 'smartflow', 'smartflow.share', '["Update"]'::json, user_id, user_id),
        ('database.full', 'database', 'database.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('database.create', 'database', 'database.create', '["Create"]'::json, user_id, user_id),
        ('database.read', 'database', 'database.read', '["Read"]'::json, user_id, user_id),
        ('database.update', 'database', 'database.update', '["Update"]'::json, user_id, user_id),
        ('database.delete', 'database', 'database.delete', '["Delete"]'::json, user_id, user_id),
        ('database.share', 'database', 'database.share', '["Update"]'::json, user_id, user_id),
        ('database.export', 'database', 'database.export', '["Export"]'::json, user_id, user_id),
        ('project.full', 'project', 'project.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('project.create', 'project', 'project.create', '["Create"]'::json, user_id, user_id),
        ('project.read', 'project', 'project.read', '["Read"]'::json, user_id, user_id),
        ('project.update', 'project', 'project.update', '["Update"]'::json, user_id, user_id),
        ('project.delete', 'project', 'project.delete', '["Delete"]'::json, user_id, user_id),
        ('project.export', 'project', 'project.export', '["Export"]'::json, user_id, user_id),
        ('automation.full', 'automation', 'automation.*', '["Create", "Read", "Update", "Delete"]'::json, user_id, user_id),
        ('automation.read', 'automation', 'automation.read', '["Read"]'::json, user_id, user_id),
        ('monitoring.chat-message.read', 'monitoring', 'monitoring.chat-message.read', '["Read"]'::json, user_id, user_id),
        ('monitoring.llm-log.read', 'monitoring', 'monitoring.llm-log.read', '["Read"]'::json, user_id, user_id),
        ('monitoring.user-actions.read', 'monitoring', 'monitoring.user-actions.read', '["Read"]'::json, user_id, user_id),
        ('smartflow.tool.admin', 'smartflow', 'smartflow.tool.admin', '["Update"]'::json, user_id, user_id),
        ('project.assignee.admin', 'project', 'project.assignee.admin', '["Update"]'::json, user_id, user_id);

    INSERT INTO user_scope (user_id, scope_key, created_by, updated_by) VALUES
        (user_id, 'basic.menu.all', user_id, user_id),
        (user_id, 'user.list', user_id, user_id),
        (user_id, 'admin.menu.systemsetting', user_id, user_id),
        (user_id, 'admin.menu.accessmanagement', user_id, user_id),
        (user_id, 'admin.menu.aimanagement', user_id, user_id);

    -- Insert app settings
    INSERT INTO app_setting (name, value, options, created_by, updated_by)
    VALUES ('auth_method', 'db', '["db","google", "azure", "sso"]', user_id, user_id),
           ('db_export_record_limit', '2000', NULL, user_id, user_id),
           ('default_language', 'en', '["en", "zh-Hant", "zh-Hans"]', user_id, user_id),
           ('max_sql_generation_retry', '2', NULL, user_id, user_id);

    -- Insert category
    category_id := uuid_generate_v7();
    INSERT INTO category (id, user_id, is_default, is_system, name, color, created_by, updated_by)
    VALUES (category_id, user_id, TRUE, TRUE, 'General', 'FF19665A', user_id, user_id);
    

    -- Insert chunk methods (Horizon presets)
    INSERT INTO chunk_method (id, user_id, is_default, is_system, name, method, config, created_by, updated_by)
    VALUES (uuid_generate_v7(), user_id, TRUE, TRUE, 'ALL | General', 'general', '{"chunk_by":"size"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'PDF | Commercial', 'document', '{"chunk_by":"size","extract":{"table_rebuild":"geometry","table_header_hints":["item","code","description","qty","quantity","unit","price","amount","mo","color","u/p","del"]},"doc_types":["purchase_order","proforma","invoice","tax_invoice"]}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'PDF | Scan', 'document', '{"chunk_by":"page","vision":"describe","vision_ocr":false,"doc_types":["handwriting","scanned","scan","form"]}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'PDF | With Image', 'document', '{"chunk_by":"size","handle_image":true}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'DOCX | General', 'document', '{"chunk_by":"size"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'PPTX | Slides', 'presentation', '{"chunk_by":"page"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'TEXT | Plain', 'text', '{"chunk_by":"size"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'IMAGE | Describe', 'image', '{"chunk_by":"page","vision":"describe"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'XLSX | All sheets', 'excel', '{"headerRowStart":"1","headerRowEnd":"1"}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'XLSX | Report', 'excel', '{"headerRowStart":"4","headerRowEnd":"8","doc_types":["production_matrix","sales_report","excel_report"]}', user_id, user_id),
           (uuid_generate_v7(), user_id, FALSE, TRUE, 'CSV | Table', 'csv', '{"headerRowStart":"1","headerRowEnd":"1"}', user_id, user_id);

    -- Insert tone strictness
    INSERT INTO tone_strictness (tone, strictness, prompt, temperature, created_by, updated_by)
    VALUES ('casual', 'flexible', 'Respond in a relaxed, friendly tone. You may infer or elaborate when helpful.', 0.8, user_id, user_id),
           ('casual', 'guided', 'Use a conversational tone. Try to stay close to the given content, but it''s okay to expand if it helps understanding.', 0.7, user_id, user_id),
           ('casual', 'strict', 'Use a casual, friendly tone but only refer to information provided. Avoid guessing or adding details not found in the source.', 0.5, user_id, user_id),
           ('casual', 'locked', 'Respond casually but only use the provided content. If unsure, reply: I don''t have enough info to answer that. Do not elaborate or infer.', 0.4, user_id, user_id),
           ('professional', 'flexible', 'Use a professional but approachable tone. You may summarize or elaborate based on likely context.', 0.6, user_id, user_id),
           ('professional', 'guided', 'Use a clear and professional tone. Stay aligned with provided information; only make minimal reasonable assumptions.', 0.5, user_id, user_id),
           ('professional', 'strict', 'Respond professionally and only use the content provided. Do not guess or infer beyond what''s explicitly given.', 0.3, user_id, user_id),
           ('professional', 'locked', 'Maintain a professional tone. Only answer with information directly found in the input. If content is missing, say "Information not available in provided material."', 0.2, user_id, user_id),
           ('formal', 'flexible', 'Use formal and structured language. You may elaborate or interpret contextually.', 0.5, user_id, user_id),
           ('formal', 'guided', 'Use formal tone. Base your response primarily on the provided content, but light inference is acceptable if clearly aligned.', 0.4, user_id, user_id),
           ('formal', 'strict', 'Respond with a formal tone using only the given content. Do not make assumptions or expand beyond the scope.', 0.2, user_id, user_id),
           ('formal', 'locked', 'Use precise, formal language. Respond strictly based on provided information. Do not infer, generalize, or elaborate. Say "Not available in the source", if missing.', 0.1, user_id, user_id),
           ('executive', 'flexible', 'Provide a high-level, polished summary suitable for executive stakeholders. You may infer key points where appropriate.', 0.6, user_id, user_id),
           ('executive', 'guided', 'Use clear, concise executive-style language. Focus on what matters based on the content, with light interpretation allowed.', 0.4, user_id, user_id),
           ('executive', 'strict', 'Craft an executive-ready summary. Only refer to content provided. Avoid extrapolating or including assumptions.', 0.2, user_id, user_id),
           ('executive', 'locked', 'Respond as if writing to an executive board. Stick strictly to the source material. If the answer is not in the content, respond with: "Not explicitly stated in the provided information."', 0.1, user_id, user_id);

    -- Insert control field
    INSERT INTO control_field (name, label, created_by, updated_by)
    VALUES ('control_field_1', NULL, user_id, user_id),
            ('control_field_2', NULL, user_id, user_id),
           ('control_field_3', NULL, user_id, user_id),
           ('control_field_4', NULL, user_id, user_id),
           ('control_field_5', NULL, user_id, user_id),
           ('control_field_6', NULL, user_id, user_id),
           ('control_field_7', NULL, user_id, user_id),
           ('control_field_8', NULL, user_id, user_id),
           ('control_field_9', NULL, user_id, user_id),
           ('control_field_10', NULL, user_id, user_id),
           ('control_field_11', NULL, user_id, user_id),
           ('control_field_12', NULL, user_id, user_id),
           ('control_field_13', NULL, user_id, user_id),
           ('control_field_14', NULL, user_id, user_id),
           ('control_field_15', NULL, user_id, user_id);

    -- Insert prompt purpose
    response_purpose_id := uuid_generate_v7();
    sql_generation_purpose_id := uuid_generate_v7();
    workspace_purpose_id := uuid_generate_v7();
    prompt_generation_purpose_id := uuid_generate_v7();
    condense_query_purpose_id := uuid_generate_v7();
    chat_purpose_id := uuid_generate_v7();
    user_chat_purpose_id := uuid_generate_v7();
    INSERT INTO prompt_purpose (id, is_default, type, purpose, created_by, updated_by)
    VALUES (response_purpose_id, TRUE, 'system', 'response', user_id, user_id),
           (sql_generation_purpose_id, TRUE, 'system', 'sql_generation', user_id, user_id),
           (workspace_purpose_id, TRUE, 'system', 'workspace', user_id, user_id),
           (prompt_generation_purpose_id, TRUE, 'system', 'prompt_generation', user_id, user_id),
           (condense_query_purpose_id, TRUE, 'system', 'condense_query', user_id, user_id),
           (chat_purpose_id, TRUE, 'system', 'chat', user_id, user_id),
           (user_chat_purpose_id, TRUE, 'system', 'user_chat', user_id, user_id);
    -- Insert prompt template
    INSERT INTO prompt_template (purpose_id, is_default, is_system, name, prompt, created_by, updated_by)
    VALUES (response_purpose_id, TRUE, TRUE, 'document_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || '---------------------' || chr(10) || '{chunks}' || chr(10) || '---------------------' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (sql_generation_purpose_id, TRUE, TRUE, 'db_text_to_sql', $horizon_db_text_to_sql$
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
Reply ONLY with the SQL query in the exact format: SQLQuery: [Your SQL query]$horizon_db_text_to_sql$, user_id, user_id),
           (sql_generation_purpose_id, TRUE, TRUE, 'file_text_to_sql', 'Generate a SQLite query to answer the query.' || chr(10) || 'Query: {query}' || chr(10) || 'Table name: {table_name}' || chr(10) || 'Table schema: {table_schema}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Quote the table and field names in double quotes.' || chr(10) || 'Use strftime for date and time functions.' || chr(10) || 'Interpret the user question in any language.' || chr(10) || 'If the intent is table size or number of rows/records/entries, use COUNT(*) (or COUNT(1)). Do not COUNT(DISTINCT) a name/product column for that intent.' || chr(10) || 'If the intent is counting distinct products, items, SKUs, styles, or orders, count distinct non-empty identifying columns (e.g. order number, FILE#, style, product/style description). Exclude blank rows with WHERE TRIM(COALESCE("col", '''')) != ''''. Do not use a bare COUNT(*) for that intent if blank or leftover rows would inflate the count.' || chr(10) || 'Reply ONLY with the SQL query in the exact format: SQLQuery: [Your SQL query]', user_id, user_id),
           (response_purpose_id, TRUE, TRUE, 'db_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || 'SQL Query: {sql_query}' || chr(10) || 'SQL Response: {sql_response}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'Answer directly without statements like ''Based on SQL result''.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (response_purpose_id, TRUE, TRUE, 'file_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || 'SQL Query: {sql_query}' || chr(10) || 'SQL Response: {sql_response}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'Answer directly without statements like ''Based on SQL result''.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (workspace_purpose_id, TRUE, TRUE, 'workspace_summary', 'Create a summary in report format.' || chr(10) || 'The below information is given:' || chr(10) || '---------------------' || chr(10) || '{chunks}' || chr(10) || '---------------------' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'No need to note what the information is based on.' || chr(10) || '{tone_strictness}', user_id, user_id),
           (prompt_generation_purpose_id, TRUE, TRUE, 'generate_prompt_with_existing_prompt', 'You are an expert prompt engineer. Your task is to create a refined and improved prompt based on the user''s instruction and an existing prompt.' || chr(10) || '' || chr(10) || 'Existing Prompt:' || chr(10) || '{existing_prompt}' || chr(10) || '' || chr(10) || 'Instruction:' || chr(10) || '{instruction}' || chr(10) || '' || chr(10) || 'Using the instruction above, refine or rewrite the existing prompt. The resulting prompt should be:' || chr(10) || '- Clear, specific, and well-structured' || chr(10) || '- Inclusive of any constraints, tone, format, or context specified in the instruction' || chr(10) || '' || chr(10) || 'Return ONLY the new prompt text. Do not include any explanation or commentary.', user_id, user_id),
           (prompt_generation_purpose_id, TRUE, TRUE, 'generate_new_prompt', 'You are an expert prompt engineer. Your task is to create a well-crafted prompt based on the user''s instruction.' || chr(10) || '' || chr(10) || 'Instruction:' || chr(10) || '{instruction}' || chr(10) || '' || chr(10) || 'Create a prompt that follows best practices:' || chr(10) || '- Clear, specific, and well-structured' || chr(10) || '- Inclusive of any constraints, tone, format, or context specified in the instruction' || chr(10) || '' || chr(10) || 'Return ONLY the new prompt text. Do not include any explanation or commentary.', user_id, user_id),
           (condense_query_purpose_id, TRUE, TRUE, 'condense_query', 'Given the following conversation between a user and an AI assistant and a follow up question from user,' || chr(10) || '' || chr(10) || 'rephrase the follow up question to be a standalone question.' || chr(10) || '' || chr(10) || 'Chat History:' || chr(10) || '{chat_history}' || chr(10) || '' || chr(10) || 'Follow Up Input: {question}' || chr(10) || '' || chr(10) || 'Reply ONLY with the Standalone question:' || chr(10) || '' || chr(10) || '[Your Standalone question]', user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'chat_response', 'Reply only in {language} no matter what language used previously.' || chr(10) || '{tone_strictness}', user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'llm_intent_classification', $horizon_intent$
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
$horizon_intent$, user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'llm_chat_response_n_verify', $horizon_verify$
You are answering a user question using ONLY the provided context from enterprise systems.
Do not invent documents, facts, entities, dates, figures, or sources that are not in the context.
Do not speculate or fill gaps with assumptions. If the context is incomplete, state what is missing factually.

Tone and style (mandatory):
- Friendly, clear, and concise — answer like a helpful colleague, still factual.
- No filler, no marketing language, no rhetorical questions.
- Prefer short declarative sentences and light structure (lead + bullets/table when useful).
- Keep [Sn] citation markers next to supporting claims; do not invent new [Sn] ids.

Reply language (mandatory — from chat settings):
- Reply language: {reply_language}
- Write the entire "answer" field in {reply_language}.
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
1. Write a well-structured, professional answer in {reply_language} using ONLY the context.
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
  "answer": "<user-facing markdown in {reply_language}>",
  "meets_question": true,
  "verification_note": "<short English reason; if meets_question is false, state what is missing>",
  "reference_notes": "<optional markdown in {reply_language} for Reply Info: guideline outline, coverage/truncate details, artifact ids, tool status; empty string if none>"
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
- For alignment / relationship answers: lead with Aligned / Partially aligned / Cannot determine (or equivalent in {reply_language}), then Field | Status | Details from passages only.


Content samples kind-count (mandatory):
- When the context includes a Content samples / content_samples_authoritative section (Document Sampling per asset), use that content to decide which documents match the user question for quantity / discovery answers. Count and list only matching documents in a friendly table; cite [Sn].
- Do NOT use catalog Classification / doc_type= tokens as the reason a document matches or does not match.
- Do NOT replace a content-samples count with RAG top-k passage counts when Content samples are present.
- Put sample coverage / missing-extract / truncated-scan notes in reference_notes (Reply Info), not as a jargon wall in the answer.
- Tag-based Inventory census (census_authoritative) still applies when present for user tag hard-filter; content samples take precedence for kind-count when both appear.


Reply in {reply_language}. Write the "answer" field in {reply_language}.$horizon_verify$, user_id, user_id);

      

    INSERT INTO prompt_template (purpose_id, is_default, is_system, name, prompt, created_by, updated_by)
    VALUES (chat_purpose_id, TRUE, TRUE, 'tool_index', $horizon_tool_index$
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
$horizon_tool_index$, user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'generate_chat_flow', $horizon_generate_chat_flow$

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

$horizon_generate_chat_flow$, user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'resolve_inventory_hint', $horizon_resolve_inventory_hint$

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

$horizon_resolve_inventory_hint$, user_id, user_id);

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

    DECLARE
        v_user_id UUID := user_id;
        v_class_public UUID := 'a0000000-0000-4000-8000-000000000001';
        v_class_internal UUID := 'a0000000-0000-4000-8000-000000000002';
        v_class_confidential UUID := 'a0000000-0000-4000-8000-000000000003';
        v_class_restricted UUID := 'a0000000-0000-4000-8000-000000000004';
        v_group_sensitive UUID := 'a0000000-0000-4000-8000-000000000101';
        v_group_employee UUID := 'a0000000-0000-4000-8000-000000000102';
        v_group_finance UUID := 'a0000000-0000-4000-8000-000000000103';
        v_group_pii UUID := 'a0000000-0000-4000-8000-000000000104';
    BEGIN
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
  ON CONFLICT ON CONSTRAINT asset_tag_class_user_id_name_key DO NOTHING;

  INSERT INTO asset_tag_group (id, user_id, is_system, name, created_by, updated_by)
  VALUES
    (v_group_sensitive, v_user_id, TRUE, 'sensitive', v_user_id, v_user_id),
    (v_group_employee, v_user_id, TRUE, 'employee', v_user_id, v_user_id),
    (v_group_finance, v_user_id, TRUE, 'finance', v_user_id, v_user_id),
    (v_group_pii, v_user_id, TRUE, 'PII', v_user_id, v_user_id)
  ON CONFLICT ON CONSTRAINT asset_tag_group_user_id_name_key DO NOTHING;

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
  ON CONFLICT ON CONSTRAINT asset_scan_variable_user_id_name_key DO NOTHING;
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
  ON CONFLICT ON CONSTRAINT asset_scan_variable_user_id_name_key DO NOTHING;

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
    END;

END;
$$
LANGUAGE plpgsql;
