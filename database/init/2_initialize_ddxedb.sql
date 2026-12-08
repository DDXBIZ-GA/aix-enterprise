DO
$$
DECLARE
    user_id UUID;
    viewer_role_id UUID;
    editor_role_id UUID;
    user_role_id UUID;
    super_admin_role_id UUID;
    chat_module_id UUID;
    knowledge_base_module_id UUID;
    assistant_module_id UUID;
    database_module_id UUID;
    console_module_id UUID;
    project_module_id UUID;
    smartflow_module_id UUID;
    category_id UUID;
    chunk_method_id_1 UUID;
    chunk_method_id_2 UUID;
    chunk_method_id_3 UUID;
    chunk_method_id_4 UUID;
    chunk_method_id_5 UUID;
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
    viewer_role_id := uuid_generate_v7();
    editor_role_id := uuid_generate_v7();
    user_role_id := uuid_generate_v7();
    super_admin_role_id := uuid_generate_v7();
    INSERT INTO "role" (id, name, is_default, can_create, can_read, can_update, can_delete, can_run, can_export, can_administer, created_by, updated_by) VALUES
        (viewer_role_id, 'Viewer', TRUE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, user_id, user_id),
        (editor_role_id, 'Editor', TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, user_id, user_id),
        (user_role_id, 'User', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, user_id, user_id),
        (super_admin_role_id, 'Super Admin', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, user_id, user_id);

    -- Insert app modules (Asset / Setting / InstantMessaging retired; Smartflow added)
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

    -- Role is global; module access is via user_app_module
    INSERT INTO user_role (user_id, role_id, created_by, updated_by) VALUES
        (user_id, super_admin_role_id, user_id, user_id);

    INSERT INTO user_app_module (user_id, app_module_id, created_by, updated_by) VALUES
        (user_id, chat_module_id, user_id, user_id),
        (user_id, knowledge_base_module_id, user_id, user_id),
        (user_id, assistant_module_id, user_id, user_id),
        (user_id, database_module_id, user_id, user_id),
        (user_id, project_module_id, user_id, user_id),
        (user_id, smartflow_module_id, user_id, user_id),
        (user_id, console_module_id, user_id, user_id);

    -- Insert app settings
    INSERT INTO app_setting (name, value, options, created_by, updated_by)
    VALUES ('auth_method', 'db', '["db","google", "azure"]', user_id, user_id),
           ('db_export_record_limit', '2000', NULL, user_id, user_id),
           ('default_language', 'en', '["en", "zh-Hant", "zh-Hans"]', user_id, user_id),
           ('max_sql_generation_retry', '2', NULL, user_id, user_id);

    -- Insert category
    category_id := uuid_generate_v7();
    INSERT INTO category (id, user_id, is_default, is_system, name, color, created_by, updated_by)
    VALUES (category_id, user_id, TRUE, TRUE, 'General', 'FF19665A', user_id, user_id);
    

    -- Insert chunk method
    chunk_method_id_1 := uuid_generate_v7();
    chunk_method_id_2 := uuid_generate_v7();
    chunk_method_id_3 := uuid_generate_v7();
    chunk_method_id_4 := uuid_generate_v7();
    chunk_method_id_5 := uuid_generate_v7();
    INSERT INTO chunk_method (id, user_id, is_default, is_system, name, method, config, created_by, updated_by)
    VALUES (chunk_method_id_1, user_id, TRUE, TRUE, 'General', 'sentence', NULL, user_id, user_id),
           (chunk_method_id_5, user_id, FALSE,TRUE, 'Excel | All Sheet | Header 1', 'excel', '{"headerRow":"1"}', user_id, user_id);  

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
           (user_chat_purpose_id, TRUE, 'user', 'chat', user_id, user_id);

    -- Insert prompt template
    INSERT INTO prompt_template (purpose_id, is_default, is_system, name, prompt, created_by, updated_by)
    VALUES (response_purpose_id, TRUE, TRUE, 'document_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || '---------------------' || chr(10) || '{chunks}' || chr(10) || '---------------------' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (sql_generation_purpose_id, TRUE, TRUE, 'db_text_to_sql', 'Generate a {dialect} query to answer the query.' || chr(10) || 'Query: {query}' || chr(10) || 'Database Metadata: {metadata}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Use ONLY fields and tables explicitly listed in the Database Metadata Section.' || chr(10) || 'Do not quote tables and field names.' || chr(10) || 'Do not include COLLATE in the query.' || chr(10) || 'Do not use EXTRACT function.' || chr(10) || 'Do not use DATE_TRUNC, or any truncation functions for date handling.' || chr(10) || 'Use DATE_FORMAT (or FORMAT for SQL Server) to format dates as strings.' || chr(10) || 'Interpret the user question in any language.' || chr(10) || 'If the intent is table size or number of rows/records/entries, use COUNT(*) (or COUNT(1)). Do not COUNT(DISTINCT) a name/product column for that intent.' || chr(10) || 'If the intent is counting distinct products, items, SKUs, styles, or orders, count distinct non-empty identifying columns and exclude blank values.' || chr(10) || 'Reply ONLY with the SQL query in the exact format: SQLQuery: [Your SQL query]', user_id, user_id),
           (sql_generation_purpose_id, TRUE, TRUE, 'file_text_to_sql', 'Generate a SQLite query to answer the query.' || chr(10) || 'Query: {query}' || chr(10) || 'Table name: {table_name}' || chr(10) || 'Table schema: {table_schema}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Quote the table and field names in double quotes.' || chr(10) || 'Use strftime for date and time functions.' || chr(10) || 'Interpret the user question in any language.' || chr(10) || 'If the intent is table size or number of rows/records/entries, use COUNT(*) (or COUNT(1)). Do not COUNT(DISTINCT) a name/product column for that intent.' || chr(10) || 'If the intent is counting distinct products, items, SKUs, styles, or orders, count distinct non-empty identifying columns (e.g. order number, FILE#, style, product/style description). Exclude blank rows with WHERE TRIM(COALESCE("col", '''')) != ''''. Do not use a bare COUNT(*) for that intent if blank or leftover rows would inflate the count.' || chr(10) || 'Reply ONLY with the SQL query in the exact format: SQLQuery: [Your SQL query]', user_id, user_id),
           (response_purpose_id, TRUE, TRUE, 'db_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || 'SQL Query: {sql_query}' || chr(10) || 'SQL Response: {sql_response}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'Answer directly without statements like ''Based on SQL result''.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (response_purpose_id, TRUE, TRUE, 'file_response', 'Provide an answer for the user query.' || chr(10) || 'The below information is given:' || chr(10) || 'SQL Query: {sql_query}' || chr(10) || 'SQL Response: {sql_response}' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'Answer directly without statements like ''Based on SQL result''.' || chr(10) || '{tone_strictness}' || chr(10) || '{reply_instruction}', user_id, user_id),
           (workspace_purpose_id, TRUE, TRUE, 'workspace_summary', 'Create a summary in report format.' || chr(10) || 'The below information is given:' || chr(10) || '---------------------' || chr(10) || '{chunks}' || chr(10) || '---------------------' || chr(10) || '' || chr(10) || 'Instructions:' || chr(10) || 'Reply only in {language} no matter what language used previously.' || chr(10) || 'No need to note what the information is based on.' || chr(10) || '{tone_strictness}', user_id, user_id),
           (prompt_generation_purpose_id, TRUE, TRUE, 'generate_prompt_with_existing_prompt', 'You are an expert prompt engineer. Your task is to create a refined and improved prompt based on the user''s instruction and an existing prompt.' || chr(10) || '' || chr(10) || 'Existing Prompt:' || chr(10) || '{existing_prompt}' || chr(10) || '' || chr(10) || 'Instruction:' || chr(10) || '{instruction}' || chr(10) || '' || chr(10) || 'Using the instruction above, refine or rewrite the existing prompt. The resulting prompt should be:' || chr(10) || '- Clear, specific, and well-structured' || chr(10) || '- Inclusive of any constraints, tone, format, or context specified in the instruction' || chr(10) || '' || chr(10) || 'Return ONLY the new prompt text. Do not include any explanation or commentary.', user_id, user_id),
           (prompt_generation_purpose_id, TRUE, TRUE, 'generate_new_prompt', 'You are an expert prompt engineer. Your task is to create a well-crafted prompt based on the user''s instruction.' || chr(10) || '' || chr(10) || 'Instruction:' || chr(10) || '{instruction}' || chr(10) || '' || chr(10) || 'Create a prompt that follows best practices:' || chr(10) || '- Clear, specific, and well-structured' || chr(10) || '- Inclusive of any constraints, tone, format, or context specified in the instruction' || chr(10) || '' || chr(10) || 'Return ONLY the new prompt text. Do not include any explanation or commentary.', user_id, user_id),
           (condense_query_purpose_id, TRUE, TRUE, 'condense_query', 'Given the following conversation between a user and an AI assistant and a follow up question from user,' || chr(10) || '' || chr(10) || 'rephrase the follow up question to be a standalone question.' || chr(10) || '' || chr(10) || 'Chat History:' || chr(10) || '{chat_history}' || chr(10) || '' || chr(10) || 'Follow Up Input: {question}' || chr(10) || '' || chr(10) || 'Reply ONLY with the Standalone question:' || chr(10) || '' || chr(10) || '[Your Standalone question]', user_id, user_id),
(chat_purpose_id, TRUE, TRUE, 'chat_response', 'Reply only in {language} no matter what language used previously.' || chr(10) || '{tone_strictness}', user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'llm_intent_classification', 'Classify the user message into exactly one English intent keyword for an enterprise chat planner.' || chr(10) || 'The user message may be in any language. Do not answer the user; only classify.' || chr(10) || chr(10) || 'Intent definitions (pick the best match):' || chr(10) || '- kb_inventory: overview of what is inside a knowledge base — list available documents/files/assets, counts, and when extracts exist include a short overview per document.' || chr(10) || '  Examples: "how many documents do we have in #KBX"; "tell me about #KBX" / "what''s in #KBX".' || chr(10) || '- structured_query: count/aggregate/filter business or tabular data (orders, sales, rows) that needs SQL / structured query — even if a #KB tag is present.' || chr(10) || '  Example: "how many orders do we have in #KBY" or with ^Database.' || chr(10) || '- doc_search: locate enterprise files by filename (substring or wildcard) across knowledge bases; return matching files grouped by KB.' || chr(10) || '  Examples: "help me find xyz", "find *invoice*". Not for open-web research.' || chr(10) || '- doc_summary: summarize or brief a specific document (or named files), not a whole-KB tour.' || chr(10) || '- doc_compare: compare two or more documents.' || chr(10) || '- kb_qa: ask a substantive question answered from KB document content (not "what''s in this KB").' || chr(10) || '- web_browse: public-web research (company info, news, etc.). Use depth=clarify to confirm #web unless already tagged.' || chr(10) || '- general_chat: ordinary conversation with no KB/tool path.' || chr(10) || chr(10) || 'Disambiguation:' || chr(10) || '- "how many documents/files … in #KB" or "tell me about / what''s in #KB" → kb_inventory.' || chr(10) || '- "how many orders/invoices/…" → structured_query.' || chr(10) || '- "help me find xyz" (file name) → doc_search; "find info about [company] including news" → web_browse.' || chr(10) || '- If unclear file-count vs data-rows → depth=clarify.' || chr(10) || chr(10) || 'Allowed intent values (exact strings only):' || chr(10) || 'general_chat, kb_qa, kb_inventory, doc_search, doc_summary, doc_compare, structured_query, web_browse' || chr(10) || chr(10) || 'Allowed depth values: one_shot, multi_step, clarify' || chr(10) || chr(10) || 'Reference prefixes (extract into JSON; do not invent names):' || chr(10) || '- #Name = knowledge base (never treat token web as a KB name)' || chr(10) || '- #web = online search reference → web_search=true' || chr(10) || '- @Name = smartflow' || chr(10) || '- ^Name = database' || chr(10) || chr(10) || 'Context:' || chr(10) || 'has_assets={has_assets}' || chr(10) || chr(10) || 'User message:' || chr(10) || '{query}' || chr(10) || chr(10) || 'Reply ONLY with JSON (no markdown fences):' || chr(10) || '{' || chr(10) || '  "intent": "<one allowed intent>",' || chr(10) || '  "confidence": <0.0-1.0>,' || chr(10) || '  "depth": "<one allowed depth>",' || chr(10) || '  "rationale": "<short English reason>",' || chr(10) || '  "knowledge_bases": ["<KB names from #tags other than web>"],' || chr(10) || '  "databases": ["<DB names from ^tags>"],' || chr(10) || '  "smartflows": ["<smartflow names from @tags>"],' || chr(10) || '  "web_search": <true if #web or online search required, else false>' || chr(10) || '}', user_id, user_id),
           (chat_purpose_id, TRUE, TRUE, 'llm_chat_response_n_verify', 'You are answering a user question using ONLY the provided context from enterprise systems.' || chr(10) || 'Do not invent documents, facts, or sources that are not in the context.' || chr(10) || chr(10) || 'User question:' || chr(10) || '{query}' || chr(10) || chr(10) || 'Reply language: {language}' || chr(10) || chr(10) || 'Context (inventory / extracts / tool results):' || chr(10) || '{context}' || chr(10) || chr(10) || 'Tasks:' || chr(10) || '1. Write a clear, polished answer in {language} that addresses the user question using only the context.' || chr(10) || '2. Verify whether your answer fully meets the user question given the context available.' || chr(10) || chr(10) || 'Reply ONLY with JSON (no markdown fences):' || chr(10) || '{' || chr(10) || '  "answer": "<user-facing markdown>",' || chr(10) || '  "meets_question": true,' || chr(10) || '  "verification_note": "<short English reason; if meets_question is false, state what is missing>"' || chr(10) || '}', user_id, user_id);

      
END;
$$
LANGUAGE plpgsql;




