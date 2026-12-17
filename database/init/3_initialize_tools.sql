DO
$$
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
    param_id_8 UUID;
    param_id_9 UUID;
    param_id_10 UUID;
    param_id_11 UUID;
    param_id_12 UUID;
    param_id_13 UUID;
    param_id_14 UUID;
    param_id_15 UUID;
BEGIN
    SELECT id INTO STRICT user_id
    FROM public.user
    WHERE username = 'ddxeda';

    ---------------------------------
    -- TOOL NAME: AddDatabaseConnection
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AddDatabaseConnection') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AddDatabaseConnection';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'database', name = 'addDatabaseConnection', description = 'Add and register a reusable external database connection.', output_suffix = NULL, search_tags = NULL WHERE tool = 'AddDatabaseConnection';
        RAISE NOTICE 'Existing Tool [%]: id=%','AddDatabaseConnection', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'platform', 'database', 'AddDatabaseConnection', 'addDatabaseConnection', 'Add and register a reusable external database connection.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','AddDatabaseConnection', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'id', 'Optional database connection identifier. If not provided, a new ID will be generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'name', 'The display name of the database connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'description', 'Optional description of the database connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'type', 'The database type.', 'dropdown', '["mysql", "postgresql", "mssql", "oracle", "snowflake", "redshift", "databricks"]', 'postgresql', TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'host', 'Database server host name or IP address.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'port', 'Database server port.', 'int', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'database_name', 'Database, catalog, or service name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'schema_name', 'Default schema name for the database connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'table_name', 'Optional default table name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'username', 'Username / Access ID for database authentication.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'password', 'Password / Access Key for database authentication.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'project', 'Project, warehouse, workspace, or cloud project identifier.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'endpoint', 'Optional endpoint URL or HTTP path for supported database platforms.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: AddRecordID
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AddRecordID') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AddRecordID';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'addRecordID', description = 'Add a sequential record ID column, optionally partitioned and ordered.', output_suffix = NULL, search_tags = NULL WHERE tool = 'AddRecordID';
        RAISE NOTICE 'Existing Tool [%]: id=%','AddRecordID', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'AddRecordID', 'addRecordID', 'Add a sequential record ID column, optionally partitioned and ordered.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','AddRecordID', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'new_column_name', 'The name of the new column that will contain the generated record IDs.', 'str', NULL, 'id', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'starting_value', 'The starting value for the sequence.', 'int', NULL, 1, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'column_position', 'The position of the new column.', 'dropdown', '["first", "last"]', 'first', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'id_type', 'The type of ID to generate. Currently supports sequence for sequential numbering, or uuid for unique identifiers.', 'dropdown', '["sequence", "uuid"]', 'sequence', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'partition_by', 'The columns to partition the data by.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'order_by', 'The columns to order the data by.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'sort_output', 'Whether to sort the output dataset by the order_by columns.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: AiLlmQuery
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AiLlmQuery') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AiLlmQuery';
        UPDATE public.smartflow_tool SET action = 'ai', content = 'data', name = 'aiLlmQuery', description = 'Execute an LLM query against input data, processing each record in the dataset separately.', output_suffix = NULL, search_tags = NULL WHERE tool = 'AiLlmQuery';
        RAISE NOTICE 'Existing Tool [%]: id=%','AiLlmQuery', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'ai', 'data', 'AiLlmQuery', 'aiLlmQuery', 'Execute an LLM query against input data, processing each record in the dataset separately.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','AiLlmQuery', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'primary input data used to format the prompt and provide context for the LLM query', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'prompt', 'instruction prompt sent to the LLM; should include the placeholder {dataset}', 'prompt', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'model', 'LLM model used for querying; if not provided, the default model is used', 'model', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'query', 'question or query text to include in the LLM request', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'result_column', 'output field name used to store the generated result when merging back into the dataset', 'str', NULL, 'result', TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'data2', 'optional secondary data used to provide additional context in the prompt', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: AppendColumns
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AppendColumns') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AppendColumns';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'appendColumns', description = 'Combine two datasets side-by-side by row position, appending columns from data2 to the right of data.', output_suffix = NULL, search_tags = '["Side by Side Merge", "Row by Row Merge"]' WHERE tool = 'AppendColumns';
        RAISE NOTICE 'Existing Tool [%]: id=%','AppendColumns', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'AppendColumns', 'appendColumns', 'Combine two datasets side-by-side by row position, appending columns from data2 to the right of data.', 'active', NULL, False, False, user_id, user_id, '["Side by Side Merge", "Row by Row Merge"]');
        RAISE NOTICE 'New Tool [%]: id=%','AppendColumns', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset whose rows and existing columns are preserved.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Secondary dataset whose columns are appended by row position.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: AppendRows
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AppendRows') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AppendRows';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'appendRows', description = 'Vertically stack two datasets with identical column names and order (strict schema).', output_suffix = NULL, search_tags = '["stack"]' WHERE tool = 'AppendRows';
        RAISE NOTICE 'Existing Tool [%]: id=%','AppendRows', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'AppendRows', 'appendRows', 'Vertically stack two datasets with identical column names and order (strict schema).', 'active', NULL, False, False, user_id, user_id, '["stack"]');
        RAISE NOTICE 'New Tool [%]: id=%','AppendRows', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset whose schema will be preserved.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Secondary dataset whose rows will be appended using only columns from the primary dataset.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ApplyFormula
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ApplyFormula') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ApplyFormula';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'applyFormula', description = 'Create or overwrite columns using row-level formula expressions.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ApplyFormula';
        RAISE NOTICE 'Existing Tool [%]: id=%','ApplyFormula', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'ApplyFormula', 'applyFormula', 'Create or overwrite columns using row-level formula expressions.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ApplyFormula', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'formula', 'Formula expression used to compute the new column value.', 'formula_table', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: AskAssistant
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'AskAssistant') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'AskAssistant';
        UPDATE public.smartflow_tool SET action = 'ai', content = 'data', name = 'askAssistant', description = 'Ask an assistant a question and return relevant information.', output_suffix = NULL, search_tags = NULL WHERE tool = 'AskAssistant';
        RAISE NOTICE 'Existing Tool [%]: id=%','AskAssistant', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'ai', 'data', 'AskAssistant', 'askAssistant', 'Ask an assistant a question and return relevant information.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','AskAssistant', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'assistant_id', 'The id of the assistant to ask.', 'assistant_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'model', 'The model to use for the assistant.', 'model', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'query', 'The question to ask the assistant.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: Block
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'Block') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'Block';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'workflow', name = 'block', description = 'Stop the pipeline execution and wait for the user to continue.', output_suffix = NULL, search_tags = '["Stop"]' WHERE tool = 'Block';
        RAISE NOTICE 'Existing Tool [%]: id=%','Block', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'workflow', 'Block', 'block', 'Stop the pipeline execution and wait for the user to continue.', 'active', NULL, False, True, user_id, user_id, '["Stop"]');
        RAISE NOTICE 'New Tool [%]: id=%','Block', tool_id;
    END IF;


    -- (no smartflow_tool_param rows for this tool)



    ---------------------------------
    -- TOOL NAME: BlockUntilDone
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'BlockUntilDone') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'BlockUntilDone';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'workflow', name = 'blockUntilDone', description = 'Pass data through unchanged while preserving Alteryx Block Until Done compatibility.', output_suffix = NULL, search_tags = NULL WHERE tool = 'BlockUntilDone';
        RAISE NOTICE 'Existing Tool [%]: id=%','BlockUntilDone', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'workflow', 'BlockUntilDone', 'blockUntilDone', 'Pass data through unchanged while preserving Alteryx Block Until Done compatibility.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','BlockUntilDone', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to pass through without modification.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CallRestApi
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CallRestApi') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CallRestApi';
        UPDATE public.smartflow_tool SET action = 'extract', content = 'api', name = 'callRestApi', description = 'Call an external REST API endpoint with configurable authentication, headers, query parameters, and payload.', output_suffix = NULL, search_tags = NULL WHERE tool = 'CallRestApi';
        RAISE NOTICE 'Existing Tool [%]: id=%','CallRestApi', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'extract', 'api', 'CallRestApi', 'callRestApi', 'Call an external REST API endpoint with configurable authentication, headers, query parameters, and payload.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','CallRestApi', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'endpoint_url', 'Full API endpoint URL.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'method', 'HTTP method such as GET, POST, PUT, PATCH, DELETE.', 'dropdown', '["GET", "POST", "PUT", "PATCH", "DELETE"]', 'GET', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'auth_type', 'Authentication type: none, bearer, basic, api_key.', 'dropdown', '["none", "bearer", "basic", "api_key"]', 'bearer', TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'auth_token', 'Bearer token when auth_type is bearer.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'username', 'Username when auth_type is basic.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'password', 'Password when auth_type is basic.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'api_key', 'API key value when auth_type is api_key.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'api_key_header', 'Header name for the API key.', 'str', NULL, 'x-api-key', TRUE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'headers', 'Additional HTTP headers as a JSON object.', 'multi_line', NULL, NULL, TRUE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'query_params', 'Query string parameters as a JSON object.', 'multi_line', NULL, NULL, TRUE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'payload', 'Request payload/body as JSON object.', 'multi_line', NULL, NULL, TRUE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'timeout', 'Request timeout in seconds.', 'int', NULL, 60, TRUE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'verify_ssl', 'Whether to verify SSL certificates.', 'bool', NULL, TRUE, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CleanText
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CleanText') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CleanText';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'cleanText', description = 'Trim, normalize whitespace, strip invisible characters, optionally remove punctuation from text columns.', output_suffix = NULL, search_tags = '["Cleansing"]' WHERE tool = 'CleanText';
        RAISE NOTICE 'Existing Tool [%]: id=%','CleanText', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'CleanText', 'cleanText', 'Trim, normalize whitespace, strip invisible characters, optionally remove punctuation from text columns.', 'active', NULL, False, False, user_id, user_id, '["Cleansing"]');
        RAISE NOTICE 'New Tool [%]: id=%','CleanText', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'columns', 'The columns to clean the text of.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'trim', 'Whether to trim the text.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'normalize_whitespace', 'Whether to normalize the whitespace.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'remove_line_breaks', 'Whether to remove the line breaks.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'remove_tabs', 'Whether to remove the tabs.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'remove_invisible', 'Whether to remove the invisible characters.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'remove_punctuation', 'Whether to remove the punctuation.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'remove_special_chars', 'Whether to remove the special characters.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CompareDocument
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CompareDocument') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CompareDocument';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'document', name = 'compareDocument', description = 'Compare student report documents for same-student progression and cross-student similarity using an application/rubric configuration.', output_suffix = '["comparison", "section_comparison", "keyword_comparison", "summary_comparison"]', search_tags = NULL WHERE tool = 'CompareDocument';
        RAISE NOTICE 'Existing Tool [%]: id=%','CompareDocument', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'platform', 'document', 'CompareDocument', 'compareDocument', 'Compare student report documents for same-student progression and cross-student similarity using an application/rubric configuration.', 'active', '["comparison", "section_comparison", "keyword_comparison", "summary_comparison"]', False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','CompareDocument', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'File-list dataset containing documents to compare.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'course_code', 'The course code used to select the document comparison profile.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'submission_type', 'The submission type used to select the document comparison profile.', 'str', NULL, 'MONTHLY', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'config', 'The application configuration Excel file containing the rubric profile.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'comparison_mode', 'The comparison mode to apply.', 'dropdown', '["progression", "similarity", "both"]', 'both', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'progression_strategy', 'The strategy for comparing same-student documents.', 'dropdown', '["adjacent", "all_pairs"]', 'adjacent', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'similarity_strategy', 'The strategy for comparing documents from different students.', 'dropdown', '["same_period", "all_pairs", "adjacent"]', 'same_period', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'same_course_only', 'Whether similarity comparison should only compare documents from the same course.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'similarity_threshold', 'Similarity percentage threshold used to flag high similarity between documents.', 'number', NULL, 70, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ComposeDocX
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ComposeDocX') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ComposeDocX';
        UPDATE public.smartflow_tool SET action = 'format_compose', content = 'document', name = 'composeDocX', description = 'Merge a dataset into a DOCX template and return file_bytes per output for downstream save or email tools.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ComposeDocX';
        RAISE NOTICE 'Existing Tool [%]: id=%','ComposeDocX', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'format_compose', 'document', 'ComposeDocX', 'composeDocX', 'Merge a dataset into a DOCX template and return file_bytes per output for downstream save or email tools.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ComposeDocX', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset rows to merge into the template.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'template_input', 'Template dataset row containing file_path for the DOCX template.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'group_by', 'Optional dataset column used to group rows into one output file per group.', 'column', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ComposeExcel
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ComposeExcel') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ComposeExcel';
        UPDATE public.smartflow_tool SET action = 'format_compose', content = 'excel', name = 'composeExcel', description = 'Build an Excel workbook from an optional XLSXSchema JSON plan and/or plain upstream datasets.', output_suffix = NULL, search_tags = '["xlsx"]' WHERE tool = 'ComposeExcel';
        RAISE NOTICE 'Existing Tool [%]: id=%','ComposeExcel', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'format_compose', 'excel', 'ComposeExcel', 'composeExcel', 'Build an Excel workbook from an optional XLSXSchema JSON plan and/or plain upstream datasets.', 'active', NULL, False, False, user_id, user_id, '["xlsx"]');
        RAISE NOTICE 'New Tool [%]: id=%','ComposeExcel', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Optional upstream datasets. With xlsxschema, each dataset is appended as its own sheet after schema sheets. Without xlsxschema, datasets are written as plain sheets (columns + rows).', 'multi_step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'xlsxschema', 'Optional XLSXSchema JSON workbook plan: workbook and sheets[] with inline content. When omitted, ComposeExcel writes data only (or an empty workbook shell).', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'data_sheet_names', 'Optional sheet tab names aligned with data[] indices. Defaults to data_1, data_2, ...', 'list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'infer_types', 'When true, coerce string numeric and datetime columns on upstream data[] before writing Excel cells. Default false.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ComposeHTML
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ComposeHTML') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ComposeHTML';
        UPDATE public.smartflow_tool SET action = 'format_compose', content = 'html', name = 'composeHTML', description = 'Merge a dataset into an HTML, TXT, or Markdown template and return file_bytes per output for downstream save or email tools.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ComposeHTML';
        RAISE NOTICE 'Existing Tool [%]: id=%','ComposeHTML', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'format_compose', 'html', 'ComposeHTML', 'composeHTML', 'Merge a dataset into an HTML, TXT, or Markdown template and return file_bytes per output for downstream save or email tools.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ComposeHTML', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset rows to merge into the template.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'template_input', 'Template dataset row containing file_path for the HTML, TXT, or Markdown template.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'group_by', 'Optional dataset column used to group rows into one output file per group.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'output_format', 'Output format for the composed file.', 'dropdown', '["html", "txt", "md"]', 'html', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'encoding', 'Text encoding used when reading the template file.', 'dropdown', '["Auto", "UTF-8", "ANSI", "Unicode", "Latin-1", "ASCII", "GBK", "GB2312", "Big5", "UTF-8 with BOM"]', 'Auto', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ComposePPTX
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ComposePPTX') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ComposePPTX';
        UPDATE public.smartflow_tool SET action = 'format_compose', content = 'powerpoint', name = 'composePPTX', description = 'Build a PowerPoint deck from a PPTXSchema JSON plan with inline slide data and optional upstream datasets.', output_suffix = NULL, search_tags = '["PowerPoint"]' WHERE tool = 'ComposePPTX';
        RAISE NOTICE 'Existing Tool [%]: id=%','ComposePPTX', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'format_compose', 'powerpoint', 'ComposePPTX', 'composePPTX', 'Build a PowerPoint deck from a PPTXSchema JSON plan with inline slide data and optional upstream datasets.', 'active', NULL, False, False, user_id, user_id, '["PowerPoint"]');
        RAISE NOTICE 'New Tool [%]: id=%','ComposePPTX', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Optional upstream datasets used only when pptxschema.dataBindings is set.', 'multi_step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'pptxschema', 'PPTXSchema JSON deck plan: presentation and slides[] with inline slide data.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'template_input', 'Optional template dataset row containing file_path for the PPTX theme. Template mapping is auto-derived from this input.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ConvertAYXtoAIX
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ConvertAYXtoAIX') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ConvertAYXtoAIX';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'workflow', name = 'convertAYXtoAIX', description = 'Convert Alteryx workflow files into AiX Smartflow pipeline definitions.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ConvertAYXtoAIX';
        RAISE NOTICE 'Existing Tool [%]: id=%','ConvertAYXtoAIX', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'platform', 'workflow', 'ConvertAYXtoAIX', 'convertAYXtoAIX', 'Convert Alteryx workflow files into AiX Smartflow pipeline definitions.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ConvertAYXtoAIX', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset of Alteryx workflow files to convert.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'folder', 'Output folder for converted Smartflow JSON.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'user_id', 'OneDrive user when source is onedrive.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'source', 'Output destination: local_network or onedrive.', 'dropdown', '["local_network", "onedrive"]', 'local_network', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'apply_batch_ref', 'When true, generate/apply batch_ref prefix on smartflow and pipeline names.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'batch_ref', 'Batch reference prefixed to smartflow/pipeline names. Auto-generated 5-char hex when empty and apply_batch_ref is true.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ConvertDocumentToImage
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ConvertDocumentToImage') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ConvertDocumentToImage';
        UPDATE public.smartflow_tool SET action = 'read', content = 'image', name = 'convertDocumentToImage', description = 'Convert PDF and image files from a file-list dataset into one PNG row per page (file_bytes) for DescribeImage or Save* tools.', output_suffix = NULL, search_tags = '["PDF to Image"]' WHERE tool = 'ConvertDocumentToImage';
        RAISE NOTICE 'Existing Tool [%]: id=%','ConvertDocumentToImage', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'image', 'ConvertDocumentToImage', 'convertDocumentToImage', 'Convert PDF and image files from a file-list dataset into one PNG row per page (file_bytes) for DescribeImage or Save* tools.', 'active', NULL, False, False, user_id, user_id, '["PDF to Image"]');
        RAISE NOTICE 'New Tool [%]: id=%','ConvertDocumentToImage', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'File-list dataset from ListOneDriveFiles, ListSharePointFiles, ListLocalFiles, or ListDropboxFiles.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'extensions', 'The extensions of the documents to convert.', 'multi_dropdown', '[".pdf", ".png", ".jpg", ".jpeg"]', '[".pdf", ".png", ".jpg", ".jpeg"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_report*).', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CreateDropboxConnection
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateDropboxConnection') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CreateDropboxConnection';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'file', name = 'createDropboxConnection', description = 'Create and register a reusable Dropbox connection.', output_suffix = NULL, search_tags = NULL WHERE tool = 'CreateDropboxConnection';
        RAISE NOTICE 'Existing Tool [%]: id=%','CreateDropboxConnection', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'platform', 'file', 'CreateDropboxConnection', 'createDropboxConnection', 'Create and register a reusable Dropbox connection.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','CreateDropboxConnection', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'id', 'Optional connection identifier. If not provided, a new ID is generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'name', 'Display name for the Dropbox connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'description', 'Optional description of the connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'access_token', 'Dropbox OAuth access token.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'refresh_token', 'Optional Dropbox refresh token for token renewal.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'account_id', 'Optional Dropbox account identifier.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'app_key', 'Optional Dropbox app key associated with the token.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CreateJsonInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateJsonInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CreateJsonInput';
        UPDATE public.smartflow_tool SET action = 'input', content = 'json', name = 'createJsonInput', description = 'Create a structured dataset from user-provided JSON (object, array of objects, or JSON string).', output_suffix = NULL, search_tags = NULL WHERE tool = 'CreateJsonInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','CreateJsonInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'json', 'CreateJsonInput', 'createJsonInput', 'Create a structured dataset from user-provided JSON (object, array of objects, or JSON string).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','CreateJsonInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'json_input', 'The JSON to be used within this tool as input.', 'json_input', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CreateProject
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateProject') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CreateProject';
        UPDATE public.smartflow_tool SET action = 'project', content = 'setting', name = 'createProject', description = 'Create a new project with a name, optional description, folder, and source.', output_suffix = NULL, search_tags = '["Convert Alteryx"]' WHERE tool = 'CreateProject';
        RAISE NOTICE 'Existing Tool [%]: id=%','CreateProject', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'project', 'setting', 'CreateProject', 'createProject', 'Create a new project with a name, optional description, folder, and source.', 'active', NULL, False, False, user_id, user_id, '["Convert Alteryx"]');
        RAISE NOTICE 'New Tool [%]: id=%','CreateProject', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'project_name', 'The name of the project to create.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'project_description', 'The description of the project to create.', 'multi_line', NULL, '', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'project_folder', 'The main folder path of the project to create.', 'str', NULL, 'c:\projects', TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'project_source', 'The storage source for the project folder.', 'dropdown', '["local_network"]', 'local_network', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CrossJoin
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CrossJoin') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CrossJoin';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'crossJoin', description = 'Cartesian product of two datasets (every row * every row).', output_suffix = NULL, search_tags = '["cartesian", "multiply rows"]' WHERE tool = 'CrossJoin';
        RAISE NOTICE 'Existing Tool [%]: id=%','CrossJoin', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'CrossJoin', 'crossJoin', 'Cartesian product of two datasets (every row * every row).', 'active', NULL, False, False, user_id, user_id, '["cartesian", "multiply rows"]');
        RAISE NOTICE 'New Tool [%]: id=%','CrossJoin', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'First dataset to be joined.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Second dataset to be joined.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CrossTabData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CrossTabData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CrossTabData';
        UPDATE public.smartflow_tool SET action = 'transform', content = 'data', name = 'crossTabData', description = 'Pivot: group rows and spread header_field values into columns with aggregations.', output_suffix = NULL, search_tags = '["Pivot Table"]' WHERE tool = 'CrossTabData';
        RAISE NOTICE 'Existing Tool [%]: id=%','CrossTabData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'transform', 'data', 'CrossTabData', 'crossTabData', 'Pivot: group rows and spread header_field values into columns with aggregations.', 'active', NULL, False, False, user_id, user_id, '["Pivot Table"]');
        RAISE NOTICE 'New Tool [%]: id=%','CrossTabData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be pivoted.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'group_fields', 'The columns to group by.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'header_field', 'The column to spread into columns.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'data_field', 'The column to aggregate.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'method', 'The method to aggregate.', 'multi_dropdown', '["sum", "average", "concat", "count", "count_null", "count_distinct", "count_distinct_non_null", "percent_row", "percent_column", "total_column", "total_row"]', '["sum"]', TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'concat_separator', 'The separator to use for the concatenated values. Blank means no separator.', 'str', NULL, ',', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DescribeImage
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DescribeImage') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DescribeImage';
        UPDATE public.smartflow_tool SET action = 'ai', content = 'image', name = 'describeImage', description = 'Describe images from a multi-source file-list dataset using a vision LLM (not OCR).', output_suffix = NULL, search_tags = NULL WHERE tool = 'DescribeImage';
        RAISE NOTICE 'Existing Tool [%]: id=%','DescribeImage', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'ai', 'image', 'DescribeImage', 'describeImage', 'Describe images from a multi-source file-list dataset using a vision LLM (not OCR).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DescribeImage', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'File-list dataset from ListOneDriveFiles, ListSharePointFiles, ListLocalFiles, ListDropboxFiles, or ConvertDocumentToImage.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'extensions', 'The extensions of the image files to describe.', 'multi_dropdown', '[".png", ".jpg", ".jpeg", ".bmp", ".tif", ".tiff", ".webp"]', '[".png", ".jpg", ".jpeg", ".bmp", ".tif", ".tiff", ".webp"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_scan*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to describe.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'prompt', 'Instruction prompt sent to the vision LLM for each image.', 'prompt', NULL, 'Describe this image in detail.', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'model', 'Vision LLM model used to describe each image.', 'image_model', NULL, 'qwen-vl-max', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'result_column', 'Output column name for the LLM description.', 'str', NULL, 'image_description', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: Download
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'Download') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'Download';
        UPDATE public.smartflow_tool SET action = 'extract', content = 'web', name = 'download', description = 'Fetch URL content for each input row into DownloadData and DownloadHeaders; use downstream tools to parse or transform the response.', output_suffix = NULL, search_tags = '["URL"]' WHERE tool = 'Download';
        RAISE NOTICE 'Existing Tool [%]: id=%','Download', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'extract', 'web', 'Download', 'download', 'Fetch URL content for each input row into DownloadData and DownloadHeaders; use downstream tools to parse or transform the response.', 'active', NULL, False, False, user_id, user_id, '["URL"]');
        RAISE NOTICE 'New Tool [%]: id=%','Download', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'url_field_name', 'Field containing the URL to download for each row.', 'column', NULL, 'URL', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'method', 'HTTP method used to request each URL.', 'dropdown', '["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD"]', 'GET', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'headers', 'Optional HTTP request headers as a JSON object.', 'multi_line', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'payload', 'Optional request body for POST, PUT, or PATCH requests.', 'multi_line', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'output_mode', 'Return downloaded content in DownloadData or write response bytes to a file path field.', 'dropdown', '["field", "file"]', 'field', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'encode_url', 'Encode unsafe URL characters before sending the request.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'auth_type', 'Authentication type applied to each download request.', 'dropdown', '["none", "bearer", "basic", "api_key"]', 'none', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'auth_token', 'Bearer token when auth_type is bearer.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'username', 'Username when auth_type is basic.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'password', 'Password when auth_type is basic.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'api_key', 'API key value when auth_type is api_key.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'api_key_header', 'Header name for the API key when auth_type is api_key.', 'str', NULL, 'x-api-key', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicApplyFormula
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicApplyFormula') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicApplyFormula';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'dynamicApplyFormula', description = 'Apply row-level formula rules from a formula table dataset onto a primary dataset.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicApplyFormula';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicApplyFormula', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'DynamicApplyFormula', 'dynamicApplyFormula', 'Apply row-level formula rules from a formula table dataset onto a primary dataset.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicApplyFormula', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset to transform.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Formula table dataset with one rule per row.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'formula_column', 'Column in data2 containing formula expressions.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'type_column', 'Optional column in data2 containing output types.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'field_column', 'Optional column in data2 containing target field names.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'status_column', 'Optional column in data2 with enabled/disabled rule status.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'field_prefix', 'Prefix for generated target field names when field_column is missing or empty.', 'str', NULL, 'ofld_', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicRenameColumn
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicRenameColumn') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicRenameColumn';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'dynamicRenameColumn', description = 'Rename columns dynamically using a lookup dataset, right-input metadata, or first-row headers.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicRenameColumn';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicRenameColumn', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'DynamicRenameColumn', 'dynamicRenameColumn', 'Rename columns dynamically using a lookup dataset, right-input metadata, or first-row headers.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicRenameColumn', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset whose columns will be renamed.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'data2', 'Lookup dataset used for rename rules.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'mode', 'Rename mode for lookup, first-row headers, or positional metadata.', 'dropdown', '["right_input_rows", "first_row", "right_input_metadata"]', 'right_input_rows', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'old_name_column', 'Lookup column containing current field names.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'new_name_column', 'Lookup column containing replacement field names.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'fields', 'Columns to rename; unlisted columns can be included via include_unknown_fields.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'include_unknown_fields', 'Rename columns not explicitly listed in fields.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'on_unmapped', 'Behavior when a selected column has no rename mapping.', 'dropdown', '["ignore", "error"]', 'ignore', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicReplace
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicReplace') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicReplace';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'dynamicReplace', description = 'Resolve a template string by replacing a token with a runtime value from an upstream step.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicReplace';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicReplace', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'DynamicReplace', 'dynamicReplace', 'Resolve a template string by replacing a token with a runtime value from an upstream step.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicReplace', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Replacement value, typically from a UserQuery macro control step.', 'step_output', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'template', 'Template string containing the text to replace.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'find', 'Substring in the template to replace with the runtime value.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'output_field', 'Name of the output field containing the resolved string.', 'str', NULL, 'result', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicSelectColumn
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicSelectColumn') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicSelectColumn';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'dynamicSelectColumn', description = 'Keep or drop columns using a field-metadata expression evaluated per column.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicSelectColumn';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicSelectColumn', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'DynamicSelectColumn', 'dynamicSelectColumn', 'Keep or drop columns using a field-metadata expression evaluated per column.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicSelectColumn', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'select_expr', 'Boolean expression used to decide which columns are kept.', 'expression', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicSelectFromList
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicSelectFromList') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicSelectFromList';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'dynamicSelectFromList', description = 'Keep columns on the primary dataset whose names appear in a field list dataset.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicSelectFromList';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicSelectFromList', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'DynamicSelectFromList', 'dynamicSelectFromList', 'Keep columns on the primary dataset whose names appear in a field list dataset.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicSelectFromList', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset whose columns will be selected.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Field list dataset containing column names to keep.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'name_column', 'Column in data2 that contains field names to match.', 'str', NULL, 'Name', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'preserve_order', 'Whether output column order follows the primary data or the field list.', 'dropdown', '["data", "list"]', 'data', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'on_missing', 'Behavior when a field list name is not present in data.', 'dropdown', '["ignore", "error"]', 'ignore', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: DynamicSQL
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'DynamicSQL') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'DynamicSQL';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'database', name = 'dynamicSQL', description = 'Execute a SQL template once per input row, applying string replacements from column values, and merge all query results into one dataset.', output_suffix = NULL, search_tags = NULL WHERE tool = 'DynamicSQL';
        RAISE NOTICE 'Existing Tool [%]: id=%','DynamicSQL', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'database', 'DynamicSQL', 'dynamicSQL', 'Execute a SQL template once per input row, applying string replacements from column values, and merge all query results into one dataset.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','DynamicSQL', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset containing parameter values used to modify the SQL template.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'database_id', 'The database connection identifier to execute SQL against.', 'database_id', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'sql', 'The SQL template to execute for each input row.', 'multi_line', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'mod_action', 'How to modify the SQL template using values from the input dataset.', 'dropdown', '["ReplaceString"]', 'ReplaceString', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'mod_field', 'Input column whose value replaces the placeholder in the SQL template.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'mod_replace_text', 'Placeholder text in the SQL template to replace with the column value.', 'str', NULL, '', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'limit', 'Optional row limit applied to each generated SQL query.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'error_behaviour', 'Whether a failed input row stops execution or is skipped with a warning.', 'dropdown', '["Error", "Warning"]', 'Error', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ExtractApiResult
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ExtractApiResult') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ExtractApiResult';
        UPDATE public.smartflow_tool SET action = 'extract', content = 'api', name = 'extractApiResult', description = 'Extract a nested object or list from an API response using a dot path.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ExtractApiResult';
        RAISE NOTICE 'Existing Tool [%]: id=%','ExtractApiResult', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'extract', 'api', 'ExtractApiResult', 'extractApiResult', 'Extract a nested object or list from an API response using a dot path.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ExtractApiResult', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'API response data to extract from.', 'step_output', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'result_path', 'Dot path to the nested result such as data.items or records.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ExtractContent2Text
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ExtractContent2Text') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ExtractContent2Text';
        UPDATE public.smartflow_tool SET action = 'extract', content = 'document', name = 'extractContent2Text', description = 'Extract plain text from multi-source file-list documents (PDF, Word, PowerPoint, Excel), optionally per page.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ExtractContent2Text';
        RAISE NOTICE 'Existing Tool [%]: id=%','ExtractContent2Text', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'extract', 'document', 'ExtractContent2Text', 'extractContent2Text', 'Extract plain text from multi-source file-list documents (PDF, Word, PowerPoint, Excel), optionally per page.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ExtractContent2Text', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'File-list dataset from ListOneDriveFiles, ListSharePointFiles, ListLocalFiles, or ListDropboxFiles.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'extensions', 'The extensions of the document files to extract.', 'multi_dropdown', '[".pdf", ".docx", ".pptx", ".xlsx"]', '[".pdf", ".docx", ".pptx", ".xlsx"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_report*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to extract.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'content_list_by_page', 'If True, return extracted content page by page as [{page, text}, ...]. If False, return one combined text block.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'result_column', 'Output column name used to store the extracted text result.', 'column', NULL, 'xdoc_content_result', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ExtractWebContent
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ExtractWebContent') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ExtractWebContent';
        UPDATE public.smartflow_tool SET action = 'extract', content = 'web', name = 'extractWebContent', description = 'Fetch and extract page text and metadata from URLs in a dataset.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ExtractWebContent';
        RAISE NOTICE 'Existing Tool [%]: id=%','ExtractWebContent', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'extract', 'web', 'ExtractWebContent', 'extractWebContent', 'Fetch and extract page text and metadata from URLs in a dataset.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ExtractWebContent', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'list of records in a dataset', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'url_field_name', 'The URL field where we find the URL to perform the web scraping', 'column', NULL, 'link', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'level', 'single page or multiple pages', 'dropdown', '["single", "pages"]', 'single', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_pages', '20 pages max.', 'int', NULL, 20, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: FieldInfo
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'FieldInfo') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'FieldInfo';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'data', name = 'fieldInfo', description = 'Emit one row per input column with Name, Type, and Size metadata.', output_suffix = NULL, search_tags = NULL WHERE tool = 'FieldInfo';
        RAISE NOTICE 'Existing Tool [%]: id=%','FieldInfo', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'data', 'FieldInfo', 'fieldInfo', 'Emit one row per input column with Name, Type, and Size metadata.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','FieldInfo', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset whose column metadata will be described.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: FilterData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'FilterData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'FilterData';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'filterData', description = 'Split a dataset into true and false outputs using a row-level filter expression.', output_suffix = '["true", "false"]', search_tags = NULL WHERE tool = 'FilterData';
        RAISE NOTICE 'Existing Tool [%]: id=%','FilterData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'FilterData', 'filterData', 'Split a dataset into true and false outputs using a row-level filter expression.', 'active', '["true", "false"]', False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','FilterData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'filter_expr', 'Conditional expression used to select which records are included in the output dataset.', 'expression', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: FindReplace
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'FindReplace') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'FindReplace';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'findReplace', description = 'Find values in a column using a lookup dataset and replace matched text or append lookup fields (Alteryx Find Replace).', output_suffix = NULL, search_tags = NULL WHERE tool = 'FindReplace';
        RAISE NOTICE 'Existing Tool [%]: id=%','FindReplace', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'FindReplace', 'findReplace', 'Find values in a column using a lookup dataset and replace matched text or append lookup fields (Alteryx Find Replace).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','FindReplace', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Primary dataset containing the field to search (Find / F input).', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data2', 'Lookup dataset containing find values and replace or append fields (Replace / R input).', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'find_within_field', 'Column in the primary dataset to search within.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'find_value_field', 'Column in the lookup dataset containing the values to find.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'match_mode', 'Where in the field the find value must appear.', 'dropdown', '["beginning", "any", "entire"]', 'entire', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'case_insensitive', 'Ignore case when matching find values.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'match_whole_word', 'Only match whole words bounded by spaces (or cell edges).', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, TRUE, 'action', 'Replace matched text in the find field, or append selected lookup columns.', 'dropdown', '["replace", "append"]', 'replace', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'replace_value_field', 'Lookup column whose value replaces matched text when action is replace.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'replace_multiple', 'When match_mode is any, replace every occurrence in the cell; otherwise only the first.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'append_fields', 'Lookup columns to append when action is append.', 'column_list', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: FlattenData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'FlattenData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'FlattenData';
        UPDATE public.smartflow_tool SET action = 'transform', content = 'data', name = 'flattenData', description = 'Flatten nested structures into columns; optionally explode array paths into rows.', output_suffix = NULL, search_tags = NULL WHERE tool = 'FlattenData';
        RAISE NOTICE 'Existing Tool [%]: id=%','FlattenData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'transform', 'data', 'FlattenData', 'flattenData', 'Flatten nested structures into columns; optionally explode array paths into rows.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','FlattenData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset or structured JSON data to be flattened.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'explode_columns', 'Optional list of array columns to expand into rows. If not provided, array columns are auto-detected.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'exclude_columns', 'Optional list of columns to exclude from the flattening process.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'separator', 'The separator to use for the flattened columns.', 'str', NULL, '_', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: GenerateRows
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'GenerateRows') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'GenerateRows';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'generateRows', description = 'Expand each input record into rows using an Alteryx-style init / condition / loop expression.', output_suffix = NULL, search_tags = NULL WHERE tool = 'GenerateRows';
        RAISE NOTICE 'Existing Tool [%]: id=%','GenerateRows', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'GenerateRows', 'generateRows', 'Expand each input record into rows using an Alteryx-style init / condition / loop expression.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','GenerateRows', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Optional upstream dataset. When provided, each input record is expanded independently.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'output_field', 'Loop variable column created or updated on each generated row.', 'str', NULL, 'RowCount', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'init_expression', 'Expression that sets the initial value of output_field.', 'expression', NULL, '1', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'condition_expression', 'Boolean expression evaluated before each row is emitted. Loop continues while true.', 'expression', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'loop_expression', 'Expression that updates output_field after each emitted row.', 'expression', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'max_rows', 'Safety cap on rows generated per input record.', 'int', NULL, 1000000, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: GetKnowledgeBaseFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'GetKnowledgeBaseFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'GetKnowledgeBaseFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'getKnowledgeBaseFiles', description = 'Get the files from a knowledge base.', output_suffix = NULL, search_tags = '["Get KB"]' WHERE tool = 'GetKnowledgeBaseFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','GetKnowledgeBaseFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'GetKnowledgeBaseFiles', 'getKnowledgeBaseFiles', 'Get the files from a knowledge base.', 'active', NULL, False, False, user_id, user_id, '["Get KB"]');
        RAISE NOTICE 'New Tool [%]: id=%','GetKnowledgeBaseFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'knowledge_base_id', 'The id of the knowledge base to get the files from.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: HandleMissingValues
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'HandleMissingValues') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'HandleMissingValues';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'handleMissingValues', description = 'Fill or convert null, empty, or whitespace values using declarative actions.', output_suffix = NULL, search_tags = NULL WHERE tool = 'HandleMissingValues';
        RAISE NOTICE 'Existing Tool [%]: id=%','HandleMissingValues', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'HandleMissingValues', 'handleMissingValues', 'Fill or convert null, empty, or whitespace values using declarative actions.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','HandleMissingValues', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'columns', 'Columns to be used within this tool.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'action', 'The action to use.', 'dropdown', '["null_to_empty", "null_to_zero", "empty_to_null", "zero_to_null", "missing_to_default"]', NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'default_value', 'The default value to use.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'treat_whitespace_as_empty', 'Whether to treat whitespace as empty.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ImportSmartflow
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ImportSmartflow') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ImportSmartflow';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'workflow', name = 'importSmartflow', description = 'Read AiX Smartflow import JSON files and optionally create assistant and pipeline records in AppServer.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ImportSmartflow';
        RAISE NOTICE 'Existing Tool [%]: id=%','ImportSmartflow', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'platform', 'workflow', 'ImportSmartflow', 'importSmartflow', 'Read AiX Smartflow import JSON files and optionally create assistant and pipeline records in AppServer.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ImportSmartflow', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset of converted workflow rows with an aix smartflow import file link.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'create_smartflow', 'When true, create assistant and pipeline records in AppServer.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: InspectPPTXTemplate
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'InspectPPTXTemplate') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'InspectPPTXTemplate';
        UPDATE public.smartflow_tool SET action = 'format_compose', content = 'powerpoint', name = 'inspectPPTXTemplate', description = 'Read a PowerPoint template and generate an editable JSON mapping of layouts and named panels.', output_suffix = '["templateMapping", "layoutCatalog"]', search_tags = '["PowerPoint"]' WHERE tool = 'InspectPPTXTemplate';
        RAISE NOTICE 'Existing Tool [%]: id=%','InspectPPTXTemplate', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'format_compose', 'powerpoint', 'InspectPPTXTemplate', 'inspectPPTXTemplate', 'Read a PowerPoint template and generate an editable JSON mapping of layouts and named panels.', 'active', '["templateMapping", "layoutCatalog"]', False, False, user_id, user_id, '["PowerPoint"]');
        RAISE NOTICE 'New Tool [%]: id=%','InspectPPTXTemplate', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Template dataset row with file_path to the PPTX template file.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: JoinData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'JoinData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'JoinData';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'joinData', description = 'Join two datasets on keys; outputs matched rows plus left-only and right-only unmatched rows.', output_suffix = '["left", "join", "right"]', search_tags = NULL WHERE tool = 'JoinData';
        RAISE NOTICE 'Existing Tool [%]: id=%','JoinData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'JoinData', 'joinData', 'Join two datasets on keys; outputs matched rows plus left-only and right-only unmatched rows.', 'active', '["left", "join", "right"]', False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','JoinData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'left_data', 'First dataset to be joined.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'right_data', 'Second dataset to be joined.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'keys', 'Join keys for the join operation.', 'join_keys', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'fields', 'Data from the left and right datasets to be included in the joined dataset.', 'join_table', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'include_unknown_fields', 'Include unknown fields in the join operation.', 'join_options', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: JoinMultiple
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'JoinMultiple') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'JoinMultiple';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'joinMultiple', description = 'Inner-join three or more datasets sequentially on shared or mapped key columns.', output_suffix = NULL, search_tags = NULL WHERE tool = 'JoinMultiple';
        RAISE NOTICE 'Existing Tool [%]: id=%','JoinMultiple', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'JoinMultiple', 'joinMultiple', 'Inner-join three or more datasets sequentially on shared or mapped key columns.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','JoinMultiple', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'List of datasets to join together.', 'multi_step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'keys', 'Shared join key columns used by every input when key_map is not provided.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'key_map', 'Per-input join key definitions when column names differ across inputs.', 'list', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: JSONParse
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'JSONParse') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'JSONParse';
        UPDATE public.smartflow_tool SET action = 'parse', content = 'json', name = 'jSONParse', description = 'Expand top-level fields from a JSON object column into dataset columns.', output_suffix = NULL, search_tags = NULL WHERE tool = 'JSONParse';
        RAISE NOTICE 'Existing Tool [%]: id=%','JSONParse', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'parse', 'json', 'JSONParse', 'jSONParse', 'Expand top-level fields from a JSON object column into dataset columns.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','JSONParse', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'source_column', 'Column containing a JSON object (or JSON text of an object) per row.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'keep_source', 'When true, keep sibling columns from the input records and merge parsed fields (JSON overrides name collisions). When false, output only columns from the JSON object.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListDropboxFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListDropboxFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListDropboxFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listDropboxFiles', description = 'List Dropbox files using a registered connection with optional folder, filename pattern, and subfolder search criteria.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListDropboxFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListDropboxFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListDropboxFiles', 'listDropboxFiles', 'List Dropbox files using a registered connection with optional folder, filename pattern, and subfolder search criteria.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListDropboxFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'connection_id', 'Registered Dropbox connection identifier from CreateDropboxConnection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'folder_path', 'Dropbox folder path to list files from.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'file_name', 'Optional filename or keyword used to filter files.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'include_subfolder', 'Whether to include files from subfolders recursively.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListInstantMessages
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListInstantMessages') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListInstantMessages';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'message', name = 'listInstantMessages', description = 'List instant messaging records from supported messaging sources such as Teams, LINE, WhatsApp, or all sources, using process status filters.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListInstantMessages';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListInstantMessages', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'message', 'ListInstantMessages', 'listInstantMessages', 'List instant messaging records from supported messaging sources such as Teams, LINE, WhatsApp, or all sources, using process status filters.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListInstantMessages', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'source', 'The instant message provider to list messages from (e.g. Microsoft Teams, WhatsApp, Line).', 'dropdown', '["teams", "line", "whatsapp", "all"]', 'teams', FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'status', 'Processing status of the instant message.', 'dropdown', '["new", "processed", "all"]', 'all', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListKnowledgeBaseFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListKnowledgeBaseFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListKnowledgeBaseFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listKnowledgeBaseFiles', description = 'List the files from a knowledge base.', output_suffix = NULL, search_tags = '["List KB"]' WHERE tool = 'ListKnowledgeBaseFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListKnowledgeBaseFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListKnowledgeBaseFiles', 'listKnowledgeBaseFiles', 'List the files from a knowledge base.', 'active', NULL, False, False, user_id, user_id, '["List KB"]');
        RAISE NOTICE 'New Tool [%]: id=%','ListKnowledgeBaseFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'knowledge_base_id', 'The id of the knowledge base to list the files from.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'file_name', 'optional filename or keyword used to filter files', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListLocalFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListLocalFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListLocalFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listLocalFiles', description = 'List files from local or network folders using folder path, filename pattern, and optional subfolder search criteria.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListLocalFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListLocalFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListLocalFiles', 'listLocalFiles', 'List files from local or network folders using folder path, filename pattern, and optional subfolder search criteria.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListLocalFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'folder_path', 'local or network folder path used to list files from', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'file_name', 'optional filename, keyword, or wildcard pattern used to filter files', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'browse_subfolder', 'whether to include files from subfolders recursively', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListOneDriveFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListOneDriveFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListOneDriveFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listOneDriveFiles', description = 'List OneDrive files using optional user, folder, filename pattern, and subfolder search criteria.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListOneDriveFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListOneDriveFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListOneDriveFiles', 'listOneDriveFiles', 'List OneDrive files using optional user, folder, filename pattern, and subfolder search criteria.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListOneDriveFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'user_id', 'user ID (email or UPN) associated with the OneDrive account', 'user_email', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'folder_path', 'folder path in OneDrive to list files from', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'file_name', 'optional filename or keyword used to filter files', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'include_subfolder', 'whether to include files from subfolders recursively', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListOutlookEmails
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListOutlookEmails') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListOutlookEmails';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'email', name = 'listOutlookEmails', description = 'List Outlook emails from a mailbox and folder using filters such as unread, category, date range, and limits.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListOutlookEmails';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListOutlookEmails', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'email', 'ListOutlookEmails', 'listOutlookEmails', 'List Outlook emails from a mailbox and folder using filters such as unread, category, date range, and limits.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListOutlookEmails', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'mailbox', 'Mailbox UPN/email to read (e.g., email_login@domain.com)', 'user_email', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'mailbox_folder', 'Folder name to read (default: Inbox)', 'str', NULL, 'inbox', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'unread_email_only', 'If True, return only unread emails. If False, return all emails.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'without_category', 'If True, return only emails with no categories assigned.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'mark_as_read', 'If True, mark returned emails as read (sets isRead=true).', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'recent', 'Number of most recent emails to retrieve (default: 30)', 'int', NULL, 30, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'date_range', 'Date range to filter emails. Supported values: current_day, previous_day, last_7_days, last_14_days, last_30_days, last_month, last_3_months, month_to_date, year_to_date.', 'dropdown', '["current_day", "previous_day", "last_7_days", "last_14_days", "last_30_days", "last_month", "last_3_months", "month_to_date", "year_to_date", "all"]', 'current_day', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListProjectWorkingFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListProjectWorkingFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListProjectWorkingFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listProjectWorkingFiles', description = 'List files from the project working folder using the project identifier.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListProjectWorkingFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListProjectWorkingFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListProjectWorkingFiles', 'listProjectWorkingFiles', 'List files from the project working folder using the project identifier.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListProjectWorkingFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'status', 'Project file statuses to include in the listing.', 'multi_dropdown', '["new", "changed", "processed", "deleted", "failed", "pending", "approved", "not_approved", "completed"]', NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListSharePointFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListSharePointFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListSharePointFiles';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listSharePointFiles', description = 'List SharePoint document library files using optional library, folder, filename pattern, and subfolder search criteria.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListSharePointFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListSharePointFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListSharePointFiles', 'listSharePointFiles', 'List SharePoint document library files using optional library, folder, filename pattern, and subfolder search criteria.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListSharePointFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'folder_path', 'folder path within the SharePoint document library. Leave empty to list from the library root', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'library_name', 'SharePoint document library name. Default is Documents', 'str', NULL, 'Documents', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'file_name', 'optional filename or keyword pattern used to filter files', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'include_subfolder', 'whether to include files from subfolders recursively', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: MoveOutlookEmail
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'MoveOutlookEmail') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'MoveOutlookEmail';
        UPDATE public.smartflow_tool SET action = 'output', content = 'email', name = 'moveOutlookEmail', description = 'Move Outlook email messages to a specified folder.', output_suffix = NULL, search_tags = NULL WHERE tool = 'MoveOutlookEmail';
        RAISE NOTICE 'Existing Tool [%]: id=%','MoveOutlookEmail', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'email', 'MoveOutlookEmail', 'moveOutlookEmail', 'Move Outlook email messages to a specified folder.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','MoveOutlookEmail', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset containing emails to move.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'mailbox', 'Mailbox UPN/email to use.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'move_to', 'Destination folder in the mailbox.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'message_id_column', 'Column containing Outlook message IDs.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: MultiFieldFormula
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'MultiFieldFormula') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'MultiFieldFormula';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'multiFieldFormula', description = 'Apply one formula template across multiple columns using the [_CurrentField_] placeholder.', output_suffix = NULL, search_tags = NULL WHERE tool = 'MultiFieldFormula';
        RAISE NOTICE 'Existing Tool [%]: id=%','MultiFieldFormula', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'MultiFieldFormula', 'multiFieldFormula', 'Apply one formula template across multiple columns using the [_CurrentField_] placeholder.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','MultiFieldFormula', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'fields', 'Columns to update with the formula template.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'expression', 'Formula template applied to each selected field.', 'expression', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'update_in_place', 'When true, overwrite each selected field. When false, write to a suffixed column.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'target_suffix', 'Suffix appended to field names when update_in_place is false.', 'str', NULL, '_new', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: MultiRowFormula
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'MultiRowFormula') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'MultiRowFormula';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'multiRowFormula', description = 'Create or update a column using values from prior or subsequent rows within a group.', output_suffix = NULL, search_tags = NULL WHERE tool = 'MultiRowFormula';
        RAISE NOTICE 'Existing Tool [%]: id=%','MultiRowFormula', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'MultiRowFormula', 'multiRowFormula', 'Create or update a column using values from prior or subsequent rows within a group.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','MultiRowFormula', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'expression', 'Formula expression referencing adjacent rows with [Row±N:Field] syntax.', 'expression', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'target_field', 'Output column to create or update.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'update_existing', 'When true, overwrite target_field if it already exists.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'num_rows', 'Maximum absolute row offset allowed in [Row±N:Field] references.', 'int', NULL, 1, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'group_by', 'Columns that define row groups for offset lookups.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'other_rows', 'How to fill target values when the referenced row is outside the group or offset range.', 'dropdown', '["empty", "copy"]', 'empty', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: OutputDelimitedFormat
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'OutputDelimitedFormat') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'OutputDelimitedFormat';
        UPDATE public.smartflow_tool SET action = 'output', content = 'text', name = 'outputDelimitedFormat', description = 'Serialize dataset to delimited text (CSV, TSV, pipe, etc.).', output_suffix = NULL, search_tags = '["Output CSV", "Output Delimited"]' WHERE tool = 'OutputDelimitedFormat';
        RAISE NOTICE 'Existing Tool [%]: id=%','OutputDelimitedFormat', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'text', 'OutputDelimitedFormat', 'outputDelimitedFormat', 'Serialize dataset to delimited text (CSV, TSV, pipe, etc.).', 'active', NULL, False, False, user_id, user_id, '["Output CSV", "Output Delimited"]');
        RAISE NOTICE 'New Tool [%]: id=%','OutputDelimitedFormat', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'delimiter', 'The delimiter to use.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'quote_char', 'Quote character used when quoting delimited fields.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'apply_quote', 'When true, wrap every header and field value with quote_char.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: OutputJSONFormat
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'OutputJSONFormat') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'OutputJSONFormat';
        UPDATE public.smartflow_tool SET action = 'output', content = 'json', name = 'outputJSONFormat', description = 'Build JSON text from rows using a template; field references use one-element string arrays.', output_suffix = NULL, search_tags = NULL WHERE tool = 'OutputJSONFormat';
        RAISE NOTICE 'Existing Tool [%]: id=%','OutputJSONFormat', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'json', 'OutputJSONFormat', 'outputJSONFormat', 'Build JSON text from rows using a template; field references use one-element string arrays.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','OutputJSONFormat', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'columns', 'The columns to select from the dataset.', 'select_table', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: OutputMarkdownFormat
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'OutputMarkdownFormat') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'OutputMarkdownFormat';
        UPDATE public.smartflow_tool SET action = 'output', content = 'text', name = 'outputMarkdownFormat', description = 'Render a dataset as a Markdown pipe table string.', output_suffix = NULL, search_tags = '["Output md"]' WHERE tool = 'OutputMarkdownFormat';
        RAISE NOTICE 'Existing Tool [%]: id=%','OutputMarkdownFormat', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'text', 'OutputMarkdownFormat', 'outputMarkdownFormat', 'Render a dataset as a Markdown pipe table string.', 'active', NULL, False, False, user_id, user_id, '["Output md"]');
        RAISE NOTICE 'New Tool [%]: id=%','OutputMarkdownFormat', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ProcessKnowledgeBaseFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseFiles';
        UPDATE public.smartflow_tool SET action = 'knowledge_base', content = 'file', name = 'processKnowledgeBaseFiles', description = 'Process knowledge base files whose status matches the selection and whose filename is in the input dataset.', output_suffix = NULL, search_tags = '["RAG", "Refresh KB"]' WHERE tool = 'ProcessKnowledgeBaseFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ProcessKnowledgeBaseFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'knowledge_base', 'file', 'ProcessKnowledgeBaseFiles', 'processKnowledgeBaseFiles', 'Process knowledge base files whose status matches the selection and whose filename is in the input dataset.', 'active', NULL, False, False, user_id, user_id, '["RAG", "Refresh KB"]');
        RAISE NOTICE 'New Tool [%]: id=%','ProcessKnowledgeBaseFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Optional dataset from SaveToKnowledgeBase. When connected, rows must include knowledge_base_id and filename.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'knowledge_base_id', 'Knowledge base whose files should be processed. Used when data does not include knowledge_base_id.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'knowledge_base_file_id', 'Optional knowledge base files to process. The list shows filenames and the value is the asset id.', 'knowledge_base_file_id', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'status', 'Process only files whose knowledge base asset status is one of these values.', 'multi_dropdown', '["new", "completed", "cancelled", "outdated", "error"]', '["new", "outdated"]', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: Rank
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'Rank') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'Rank';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'rank', description = 'Rank rows using ordinal, dense, standard, modified competition, or fractional ranking.', output_suffix = NULL, search_tags = NULL WHERE tool = 'Rank';
        RAISE NOTICE 'Existing Tool [%]: id=%','Rank', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'Rank', 'rank', 'Rank rows using ordinal, dense, standard, modified competition, or fractional ranking.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','Rank', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'modes', 'One or more ranking methods to compute.', 'multi_dropdown', '["ordinal", "dense", "standard", "modified_competition", "fractional"]', '["dense"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'sort', 'Columns and directions that define rank order.', 'sort_table', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'group_by', 'Optional columns that partition ranking.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'output_columns', 'Optional output column names aligned to modes. Defaults to Alteryx-style names such as DenseRanking.', 'list', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadDatabase
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadDatabase') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadDatabase';
        UPDATE public.smartflow_tool SET action = 'read', content = 'database', name = 'readDatabase', description = 'Read data from an external database table, view, or custom SQL query.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadDatabase';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadDatabase', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'database', 'ReadDatabase', 'readDatabase', 'Read data from an external database table, view, or custom SQL query.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadDatabase', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'database_id', 'The database connection identifier to read from.', 'database_id', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'table_view', 'The table or view name to read from when custom SQL is not provided.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'columns', 'The columns to read. Leave empty to read all columns.', 'list', NULL, '[]', TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'sql', 'Custom SQL query to execute. If provided, this overrides table_view and columns.', 'multi_line', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'limit', 'Maximum number of rows to read.', 'int', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadDocument
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadDocument') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadDocument';
        UPDATE public.smartflow_tool SET action = 'read', content = 'document', name = 'readDocument', description = 'Read PDF, DOCX, PPTX, Markdown, and image documents from a file-list dataset and return Markdown content columns (and optional structured document JSON) per file.', output_suffix = NULL, search_tags = '["Read PDF", "Read DOCX", "Read PPTX", "Read PowerPoint", "Read Markdown", "Read md", "Read Image", "Read JPG", "Read JPEG", "Read PNG"]' WHERE tool = 'ReadDocument';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadDocument', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'document', 'ReadDocument', 'readDocument', 'Read PDF, DOCX, PPTX, Markdown, and image documents from a file-list dataset and return Markdown content columns (and optional structured document JSON) per file.', 'active', NULL, False, False, user_id, user_id, '["Read PDF", "Read DOCX", "Read PPTX", "Read PowerPoint", "Read Markdown", "Read md", "Read Image", "Read JPG", "Read JPEG", "Read PNG"]');
        RAISE NOTICE 'New Tool [%]: id=%','ReadDocument', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'File-list dataset from ListOneDriveFiles, ListSharePointFiles, ListLocalFiles, or ListDropboxFiles.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'extensions', 'The extensions of the documents to read.', 'multi_dropdown', '[".pdf", ".png", ".jpg", ".jpeg", ".docx", ".pptx", ".md", ".markdown"]', '[".pdf", ".docx", ".pptx", ".md", ".png", ".jpg"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_report*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'lang', 'OCR language profile. auto=mixed EN+Simplified+Traditional; en=English; cs=Simplified Chinese; ct=Traditional Chinese.', 'dropdown', '["auto", "en", "cs", "ct"]', 'auto', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'ocr_retry_passes', 'Additional OCR retries beyond the baseline pass (0 = baseline only; 1 = baseline + 1 retry).', 'str', NULL, '1', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'include_structured_output', 'Include full document JSON structure', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadDuckDBInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadDuckDBInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadDuckDBInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'database', name = 'readDuckDBInput', description = 'Read DuckDB database files from a file-list dataset via table name or SQL query, merged to base schema.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadDuckDBInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadDuckDBInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'database', 'ReadDuckDBInput', 'readDuckDBInput', 'Read DuckDB database files from a file-list dataset via table name or SQL query, merged to base schema.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadDuckDBInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the DuckDB database files to read.', 'multi_dropdown', '[".duckdb", ".db"]', '[".duckdb", ".db"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'table_name', 'The name of the table to read.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'limit', 'The maximum number of rows to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'sql', 'The SQL query to read the data from.', 'multi_line', NULL, NULL, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, NULL, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadExcelInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadExcelInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadExcelInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'excel', name = 'readExcelInput', description = 'Read Excel files from a file-list dataset, selected sheet, merged and aligned to a base schema.', output_suffix = NULL, search_tags = '["Read XLSX"]' WHERE tool = 'ReadExcelInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadExcelInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'excel', 'ReadExcelInput', 'readExcelInput', 'Read Excel files from a file-list dataset, selected sheet, merged and aligned to a base schema.', 'active', NULL, False, False, user_id, user_id, '["Read XLSX"]');
        RAISE NOTICE 'New Tool [%]: id=%','ReadExcelInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the Excel files to read.', 'multi_dropdown', '[".xlsx", ".xls"]', '[".xlsx", ".xls"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'sheet_name', 'The name of the sheet to read.', 'list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'header_row', 'The row number of the header row.', 'int', NULL, 0, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'skip_rows', 'The number of rows to skip.', 'int', NULL, 0, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'max_rows', 'The maximum number of rows to read.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'use_file_as_baseFormat_sheet', 'The name of the sheet to read.', 'list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadJSONInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadJSONInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadJSONInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'json', name = 'readJSONInput', description = 'Read JSON or JSONL files from a file-list dataset, normalize to rows, merge with base-schema alignment.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadJSONInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadJSONInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'json', 'ReadJSONInput', 'readJSONInput', 'Read JSON or JSONL files from a file-list dataset, normalize to rows, merge with base-schema alignment.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadJSONInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the JSON or JSONL files to read.', 'multi_dropdown', '[".json", ".jsonl"]', '[".json", ".jsonl"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'record_path', 'The path to the record to read.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'encoding', 'The encoding to use.', 'dropdown', '["Auto", "UTF-8", "ANSI", "Unicode", "Latin-1", "ASCII", "GBK", "GB2312", "Big5", "UTF-8 with BOM"]', 'Auto', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'max_rows', 'The maximum number of rows to read.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadParquetFile
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadParquetFile') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadParquetFile';
        UPDATE public.smartflow_tool SET action = 'read', content = 'parquet', name = 'readParquetFile', description = 'Read Parquet files from a file-list dataset and merge them into a unified dataset using a base schema.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadParquetFile';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadParquetFile', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'parquet', 'ReadParquetFile', 'readParquetFile', 'Read Parquet files from a file-list dataset and merge them into a unified dataset using a base schema.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadParquetFile', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the Parquet files to read.', 'multi_dropdown', '[".parquet"]', '[".parquet"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadTextInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadTextInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadTextInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'text', name = 'readTextInput', description = 'Read delimited text files from a file-list dataset and merge into one dataset aligned to a base schema.', output_suffix = NULL, search_tags = '["Read CSV", "Read TXT", "Read Delimited"]' WHERE tool = 'ReadTextInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadTextInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'text', 'ReadTextInput', 'readTextInput', 'Read delimited text files from a file-list dataset and merge into one dataset aligned to a base schema.', 'active', NULL, False, False, user_id, user_id, '["Read CSV", "Read TXT", "Read Delimited"]');
        RAISE NOTICE 'New Tool [%]: id=%','ReadTextInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();
    param_id_14 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the delimited text files to read.', 'multi_dropdown', '[".csv", ".txt"]', '[".csv", ".txt"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'delimiter', 'The delimiter to use.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'encoding', 'The encoding to use.', 'dropdown', '["Auto", "UTF-8", "ANSI", "Unicode", "Latin-1", "ASCII", "GBK", "GB2312", "Big5", "UTF-8 with BOM"]', 'Auto', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'header_row', 'The row number of the header row.', 'int', NULL, 0, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'skip_rows', 'The number of rows to skip.', 'int', NULL, 0, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'max_rows', 'The maximum number of rows to read.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'quote_char', 'The quote character to use.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_14, user_id, tool_id, 14, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadXmlAYXInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadXmlAYXInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadXmlAYXInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'workflow', name = 'readXmlAYXInput', description = 'Read Alteryx workflow XML files from a file-list dataset and convert workflow nodes into graph-ready rows.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadXmlAYXInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadXmlAYXInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'workflow', 'ReadXmlAYXInput', 'readXmlAYXInput', 'Read Alteryx workflow XML files from a file-list dataset and convert workflow nodes into graph-ready rows.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadXmlAYXInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset containing the Alteryx XML files to read.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The Alteryx XML file extensions to read.', 'multi_dropdown', '[".yxmd", ".yxmc", ".yxwz", ".xml"]', '[".yxmd", ".yxmc", ".yxwz", ".xml"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base schema format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'schema_mode', 'The schema alignment mode to use when merging workflow rows.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'add_source_columns', 'Whether to add source file metadata columns to the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadXMLInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadXMLInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadXMLInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'xml', name = 'readXMLInput', description = 'Read generic XML files from a file-list dataset and return XML either as parsed records or raw text.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReadXMLInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadXMLInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'xml', 'ReadXMLInput', 'readXMLInput', 'Read generic XML files from a file-list dataset and return XML either as parsed records or raw text.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReadXMLInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();
    param_id_14 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset containing the XML files to read.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The XML file extensions to read.', 'multi_dropdown', '[".xml"]', '[".xml"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base schema format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'output_mode', 'Whether to return XML as parsed records or raw text.', 'dropdown', '["record", "text"]', 'record', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'record_path', 'The XML element path to treat as repeated records when output_mode is record.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'flatten_nested', 'Whether to flatten nested XML elements into column paths.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'include_attributes', 'Whether to include XML attributes in the parsed output.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'attribute_prefix', 'The prefix to use for XML attribute column names.', 'str', NULL, '@', FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'text_field_name', 'The field name to use for XML element text content.', 'str', NULL, '#text', FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'schema_mode', 'The schema alignment mode to use when merging parsed XML rows.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'add_source_columns', 'Whether to add source file metadata columns to the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_14, user_id, tool_id, 14, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReadYXDBInput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReadYXDBInput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReadYXDBInput';
        UPDATE public.smartflow_tool SET action = 'read', content = 'file', name = 'readYXDBInput', description = 'Read Alteryx YXDB files from a file-list dataset and merge them into a unified dataset using a base schema.', output_suffix = NULL, search_tags = '["Alteryx"]' WHERE tool = 'ReadYXDBInput';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReadYXDBInput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'read', 'file', 'ReadYXDBInput', 'readYXDBInput', 'Read Alteryx YXDB files from a file-list dataset and merge them into a unified dataset using a base schema.', 'active', NULL, False, False, user_id, user_id, '["Alteryx"]');
        RAISE NOTICE 'New Tool [%]: id=%','ReadYXDBInput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'extensions', 'The extensions of the YXDB files to read.', 'multi_dropdown', '[".yxdb"]', '[".yxdb"]', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'filename', 'Filter input files by filename. Exact name or wildcard pattern (for example *_history*).', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'max_files', 'The maximum number of files to read.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'use_file_as_baseFormat', 'The file to use as the base format.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'schema_mode', 'The schema mode to use.', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'add_source_columns', 'Whether to add the source columns to the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'infer_types', 'Whether to infer column types (numeric and datetime) in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: RegEx
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'RegEx') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'RegEx';
        UPDATE public.smartflow_tool SET action = 'parse', content = 'data', name = 'regEx', description = 'Parse, match, replace, or tokenize text in a column using a regular expression.', output_suffix = NULL, search_tags = NULL WHERE tool = 'RegEx';
        RAISE NOTICE 'Existing Tool [%]: id=%','RegEx', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'parse', 'data', 'RegEx', 'regEx', 'Parse, match, replace, or tokenize text in a column using a regular expression.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','RegEx', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'source_column', 'Text column to apply the regular expression against.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'pattern', 'Regular expression pattern.', 'multi_line', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'mode', 'How the regular expression is applied.', 'dropdown', '["parse", "match", "replace", "tokenize"]', 'parse', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'output_columns', 'Output column names for parse or tokenize modes.', 'list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'match_column', 'Boolean output column name for match mode.', 'str', NULL, 'regex_match', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'replace_with', 'Replacement text for replace mode.', 'str', NULL, '', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'output_column', 'Destination column for replace mode.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'case_insensitive', 'Whether pattern matching is case insensitive.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'keep_source', 'Whether to keep the source column in the output dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: RemoveDuplicate
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'RemoveDuplicate') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'RemoveDuplicate';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'removeDuplicate', description = 'Remove duplicate rows by selected columns or all columns.', output_suffix = '["unique", "duplicate"]', search_tags = '["Dedupe", "Unique"]' WHERE tool = 'RemoveDuplicate';
        RAISE NOTICE 'Existing Tool [%]: id=%','RemoveDuplicate', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'RemoveDuplicate', 'removeDuplicate', 'Remove duplicate rows by selected columns or all columns.', 'active', '["unique", "duplicate"]', False, False, user_id, user_id, '["Dedupe", "Unique"]');
        RAISE NOTICE 'New Tool [%]: id=%','RemoveDuplicate', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'duplicate_columns', 'Optional comma-separated list of columns used to identify duplicates. If not provided, all columns are used.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'keep', 'Which duplicate record to keep. Supported values: first, last, remove.', 'dropdown', '["first", "last", "remove"]', 'first', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: RemoveEmptyRow
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'RemoveEmptyRow') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'RemoveEmptyRow';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'removeEmptyRow', description = 'Remove rows where checked columns are empty (all or any empty depending on mode).', output_suffix = NULL, search_tags = NULL WHERE tool = 'RemoveEmptyRow';
        RAISE NOTICE 'Existing Tool [%]: id=%','RemoveEmptyRow', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'RemoveEmptyRow', 'removeEmptyRow', 'Remove rows where checked columns are empty (all or any empty depending on mode).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','RemoveEmptyRow', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'check_columns', 'Optional comma-separated list of columns to check for empty values. If not provided, all columns are checked.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'mode', 'The mode to use.', 'dropdown', '["all_empty", "any_empty"]', 'all_empty', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ReplaceValues
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ReplaceValues') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ReplaceValues';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'replaceValues', description = 'Find and replace values in specified columns (exact or substring match).', output_suffix = NULL, search_tags = NULL WHERE tool = 'ReplaceValues';
        RAISE NOTICE 'Existing Tool [%]: id=%','ReplaceValues', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'ReplaceValues', 'replaceValues', 'Find and replace values in specified columns (exact or substring match).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ReplaceValues', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'columns', 'Columns to be used within this tool.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'find', 'The value to find.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'replace', 'The value to replace.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'match_mode', 'The match mode to use.', 'dropdown', '["exact", "contains"]', 'exact', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, TRUE, 'case_sensitive', 'Whether to match case sensitive.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ResetProjectFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ResetProjectFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ResetProjectFiles';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'resetProjectFiles', description = 'Delete project working files and file records so they can be rebuilt from input.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ResetProjectFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','ResetProjectFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'ResetProjectFiles', 'resetProjectFiles', 'Delete project working files and file records so they can be rebuilt from input.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ResetProjectFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'project_id', 'Project to use', 'project_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'delete_input', 'Also delete files in the project input folder.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: RunningTotal
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'RunningTotal') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'RunningTotal';
        UPDATE public.smartflow_tool SET action = 'transform', content = 'data', name = 'runningTotal', description = 'Compute a running aggregate over a numeric column, optionally partitioned by group columns.', output_suffix = NULL, search_tags = NULL WHERE tool = 'RunningTotal';
        RAISE NOTICE 'Existing Tool [%]: id=%','RunningTotal', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'transform', 'data', 'RunningTotal', 'runningTotal', 'Compute a running aggregate over a numeric column, optionally partitioned by group columns.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','RunningTotal', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'source_column', 'Numeric column to aggregate cumulatively.', 'column', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'output_column', 'Name of the running aggregate output column.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'aggregate', 'Running aggregate function.', 'dropdown', '["sum", "count", "min", "max", "average"]', 'sum', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'group_by', 'Optional columns that partition running totals.', 'column_list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'sort', 'Optional sort order applied before the running aggregate.', 'sort_table', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: RunSmartflow
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'RunSmartflow') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'RunSmartflow';
        UPDATE public.smartflow_tool SET action = 'developer', content = 'workflow', name = 'runSmartflow', description = 'Run a smartflow.', output_suffix = NULL, search_tags = NULL WHERE tool = 'RunSmartflow';
        RAISE NOTICE 'Existing Tool [%]: id=%','RunSmartflow', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'developer', 'workflow', 'RunSmartflow', 'runSmartflow', 'Run a smartflow.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','RunSmartflow', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'smartflow_pipeline_id', 'The id of the smartflow to run.', 'smartflow_pipeline_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'smartflow_user_query', 'Overrides for child UserData, UserList, UserDataColumn, and UserQuery steps (macro interface).', 'smartflow_user_query', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: Sample
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'Sample') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'Sample';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'sample', description = 'Select a subset of rows using first, last, skip, interval, percent, or random sampling.', output_suffix = NULL, search_tags = '["Top", "Bottom", "First", "Last", "Random"]' WHERE tool = 'Sample';
        RAISE NOTICE 'Existing Tool [%]: id=%','Sample', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'Sample', 'sample', 'Select a subset of rows using first, last, skip, interval, percent, or random sampling.', 'active', NULL, False, False, user_id, user_id, '["Top", "Bottom", "First", "Last", "Random"]');
        RAISE NOTICE 'New Tool [%]: id=%','Sample', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'mode', 'Sampling mode.', 'dropdown', '["First", "Last", "Skip", "OneInN", "FirstPercent", "LastPercent", "Random"]', 'First', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'n', 'Row count, skip count, interval, percent, or random divisor depending on mode.', 'int', NULL, 1, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'group_fields', 'Optional columns to partition sampling within each group.', 'column_list', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveFileOutput
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveFileOutput') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveFileOutput';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveFileOutput', description = 'Serialize content or pass through file_bytes rows and save one or more files to a local or network folder.', output_suffix = NULL, search_tags = '["Save to Local Drive", "Save to Local Folder", "Save to Network Drive", "Save to Network Folder"]' WHERE tool = 'SaveFileOutput';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveFileOutput', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveFileOutput', 'saveFileOutput', 'Serialize content or pass through file_bytes rows and save one or more files to a local or network folder.', 'active', NULL, False, False, user_id, user_id, '["Save to Local Drive", "Save to Local Folder", "Save to Network Drive", "Save to Network Folder"]');
        RAISE NOTICE 'New Tool [%]: id=%','SaveFileOutput', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset, content, or compose output rows with file_bytes to save.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'folder_path', 'The local or network folder path to save the file to.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'output_columns', 'Optional columns to include when serializing a dataset. When set, only these columns are saved.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'content_column', 'Optional column whose cell value is the file body. When set, each row is saved as its own file, with no header. The filename pattern can still use [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'filename', 'Filename pattern. Supports [field_name], [datetime], [date], [current_datetime], and [current_date] tokens.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'output_format', 'Format when serializing content. Optional when each input row includes output_format or compose_format.', 'dropdown', '["txt", "md", "html", "csv", "json", "xlsx", "parquet", "duckdb", "db", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'delimiter', 'The delimiter to use when saving delimited text files.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'quote_char', 'Quote character used when quoting delimited fields.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'apply_quote', 'When true, wrap every header and field value with quote_char.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'infer_types', 'Whether to infer the types of the dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'sheet_name', 'The worksheet name to use when saving Excel files.', 'str', NULL, 'Sheet1', TRUE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'overwrite', 'Whether to overwrite the file if it already exists.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'create_folder', 'Whether to create the folder if it does not exist.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveOutlookAttachment
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveOutlookAttachment') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveOutlookAttachment';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'saveOutlookAttachment', description = 'Save file attachments from Outlook email records to OneDrive, SharePoint, or a network folder.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SaveOutlookAttachment';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveOutlookAttachment', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'SaveOutlookAttachment', 'saveOutlookAttachment', 'Save file attachments from Outlook email records to OneDrive, SharePoint, or a network folder.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SaveOutlookAttachment', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Outlook email records to process.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'source', 'The target storage location for saving attachments.', 'dropdown', '["onedrive", "sharepoint", "network"]', 'onedrive', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'folder_path', 'The target folder path where attachments will be saved.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'filename', 'Optional filename template for saved attachments.', 'str', NULL, '[original_filename]', TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'include_inline_image', 'If true, also save images embedded in the email body. If false, save only real file attachments.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'include_link_attachment', 'If true, also download files linked from the email body and save them to the target folder. OneDrive and SharePoint links are supported.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'library', 'The SharePoint document library name. Used only when source is sharepoint.', 'str', NULL, 'Documents', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveOutlookAttachmentToKnowledgeBase
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveOutlookAttachmentToKnowledgeBase') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveOutlookAttachmentToKnowledgeBase';
        UPDATE public.smartflow_tool SET action = 'knowledge_base', content = 'file', name = 'saveOutlookAttachmentToKnowledgeBase', description = 'Save file attachments from Outlook email records into a knowledge base.', output_suffix = NULL, search_tags = '["Save Outlook to KB"]' WHERE tool = 'SaveOutlookAttachmentToKnowledgeBase';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveOutlookAttachmentToKnowledgeBase', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'knowledge_base', 'file', 'SaveOutlookAttachmentToKnowledgeBase', 'saveOutlookAttachmentToKnowledgeBase', 'Save file attachments from Outlook email records into a knowledge base.', 'active', NULL, False, False, user_id, user_id, '["Save Outlook to KB"]');
        RAISE NOTICE 'New Tool [%]: id=%','SaveOutlookAttachmentToKnowledgeBase', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Outlook email records to process.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'knowledge_base_id', 'Knowledge base where the attachments are saved.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'include_inline_image', 'If true, also save images embedded in the email body. If false, save only real file attachments.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'include_link_attachment', 'If true, also save files linked from the email body. OneDrive and SharePoint links are supported.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'filename', 'Optional filename template for saved attachments.', 'str', NULL, '[original_filename]', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveToDropbox
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveToDropbox') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveToDropbox';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveToDropbox', description = 'Serialize content and upload a file to Dropbox using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).', output_suffix = NULL, search_tags = NULL WHERE tool = 'SaveToDropbox';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveToDropbox', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveToDropbox', 'saveToDropbox', 'Serialize content and upload a file to Dropbox using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SaveToDropbox', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be saved to Dropbox.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'connection_id', 'Registered Dropbox connection identifier from CreateDropboxConnection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'folder_path', 'Dropbox destination folder path.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'filename', 'Destination file name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'output_format', 'Serialization format for the uploaded file.', 'dropdown', '["txt", "md", "csv", "json", "xlsx", "parquet", "duckdb", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', 'csv', FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'upload_mode', 'Dropbox upload mode when the file already exists.', 'dropdown', '["overwrite", "add", "update"]', 'overwrite', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveToKnowledgeBase
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveToKnowledgeBase') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveToKnowledgeBase';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveToKnowledgeBase', description = 'Serialize content or pass through file_bytes rows and save one or more files to a knowledge base.', output_suffix = NULL, search_tags = '["Save KB"]' WHERE tool = 'SaveToKnowledgeBase';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveToKnowledgeBase', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveToKnowledgeBase', 'saveToKnowledgeBase', 'Serialize content or pass through file_bytes rows and save one or more files to a knowledge base.', 'active', NULL, False, False, user_id, user_id, '["Save KB"]');
        RAISE NOTICE 'New Tool [%]: id=%','SaveToKnowledgeBase', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset, content, or compose output rows with file_bytes to save.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'knowledge_base_id', 'The id of the knowledge base to save the file to.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'output_columns', 'Optional columns to include when serializing a dataset. When set, only these columns are saved.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'content_column', 'Optional column whose cell value is the file body. When set, each row is saved as its own file, with no header. The filename pattern can still use [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'filename', 'Filename pattern. Supports [field_name], [datetime], [date], [current_datetime], and [current_date] tokens.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'output_format', 'Format when serializing content. Optional when each input row includes output_format or compose_format.', 'dropdown', '["txt", "md", "html", "csv", "json", "xlsx", "parquet", "duckdb", "db", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'delimiter', 'The delimiter to use when saving delimited text files.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'quote_char', 'Quote character used when quoting delimited fields.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'apply_quote', 'When true, wrap every header and field value with quote_char.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'infer_types', 'Whether to infer the types of the dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'sheet_name', 'The worksheet name to use when saving Excel files.', 'str', NULL, 'Sheet1', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveToOneDrive
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveToOneDrive') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveToOneDrive';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveToOneDrive', description = 'Serialize content or pass through file_bytes rows and upload one or more files to OneDrive.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SaveToOneDrive';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveToOneDrive', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveToOneDrive', 'saveToOneDrive', 'Serialize content or pass through file_bytes rows and upload one or more files to OneDrive.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SaveToOneDrive', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset, content, or compose output rows with file_bytes to upload.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'user_id', 'The user ID to save the dataset to.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'folder_path', 'The path of the folder to save the dataset to.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'output_columns', 'Optional columns to include when serializing a dataset. When set, only these columns are saved.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'content_column', 'Optional column whose cell value is the file body. When set, each row is saved as its own file, with no header. The filename pattern can still use [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'filename', 'Filename pattern. Supports [field_name], [datetime], [date], [current_datetime], and [current_date] tokens.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'output_format', 'Format when serializing content. Optional when each input row includes output_format or compose_format.', 'dropdown', '["txt", "md", "html", "csv", "json", "xlsx", "parquet", "duckdb", "db", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'delimiter', 'The delimiter to use when saving the dataset.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'quote_char', 'Quote character used when quoting delimited fields.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'apply_quote', 'When true, wrap every header and field value with quote_char.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'infer_types', 'Whether to infer the types of the dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'sheet_name', 'The name of the sheet to save the dataset to.', 'str', NULL, 'Sheet1', TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SaveToSharePoint
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SaveToSharePoint') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SaveToSharePoint';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveToSharePoint', description = 'Serialize content or pass through file_bytes rows and upload one or more files to SharePoint.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SaveToSharePoint';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveToSharePoint', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveToSharePoint', 'saveToSharePoint', 'Serialize content or pass through file_bytes rows and upload one or more files to SharePoint.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SaveToSharePoint', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset, content, or compose output rows with file_bytes to upload.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'library_name', 'The name of the SharePoint library to save the dataset to.', 'str', NULL, 'Documents', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'folder_path', 'The path of the folder to save the dataset to.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'output_columns', 'Optional columns to include when serializing a dataset. When set, only these columns are saved.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'content_column', 'Optional column whose cell value is the file body. When set, each row is saved as its own file, with no header. The filename pattern can still use [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'filename', 'Filename pattern. Supports [field_name], [datetime], [date], [current_datetime], and [current_date] tokens.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'output_format', 'Format when serializing content. Optional when each input row includes output_format or compose_format.', 'dropdown', '["txt", "md", "html", "csv", "json", "xlsx", "parquet", "duckdb", "db", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', 'xlsx', FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'sheet_name', 'The name of the sheet to save the dataset to.', 'str', NULL, 'Sheet1', TRUE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'delimiter', 'The delimiter to use when saving the dataset.', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'quote_char', 'Quote character used when quoting delimited fields.', 'str', NULL, '"', FALSE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'apply_quote', 'When true, wrap every header and field value with quote_char.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'infer_types', 'Whether to infer the types of the dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SearchNews
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SearchNews') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SearchNews';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'web', name = 'searchNews', description = 'Search Google News via RSS; no API key required.', output_suffix = NULL, search_tags = '["Google News"]' WHERE tool = 'SearchNews';
        RAISE NOTICE 'Existing Tool [%]: id=%','SearchNews', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'web', 'SearchNews', 'searchNews', 'Search Google News via RSS; no API key required.', 'active', NULL, False, False, user_id, user_id, '["Google News"]');
        RAISE NOTICE 'New Tool [%]: id=%','SearchNews', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'query', 'The keyword or query text used to search news articles.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'when', 'this is how recent None, 7d, 1h, 30d, 14d', 'dropdown', '["1h", "24h", "7d", "14d", "30d", "all"]', '24h', TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'max_results', 'The maximum number of results to return.', 'int', NULL, 50, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SelectColumn
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SelectColumn') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SelectColumn';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'selectColumn', description = 'Select, reorder, and rename columns; include remaining columns via *Unknown.', output_suffix = NULL, search_tags = '["Rename Columns", "Reorder"]' WHERE tool = 'SelectColumn';
        RAISE NOTICE 'Existing Tool [%]: id=%','SelectColumn', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'SelectColumn', 'selectColumn', 'Select, reorder, and rename columns; include remaining columns via *Unknown.', 'active', NULL, False, False, user_id, user_id, '["Rename Columns", "Reorder"]');
        RAISE NOTICE 'New Tool [%]: id=%','SelectColumn', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'columns', 'The columns to select from the dataset.', 'select_table', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'include_unknown_fields', 'Include Unknown/remain columns', 'bool', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SendEmail
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SendEmail') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SendEmail';
        UPDATE public.smartflow_tool SET action = 'output', content = 'email', name = 'sendEmail', description = 'Send one Outlook email per input dataset row via Microsoft Graph using static values or column references for mailbox, recipients, subject, body, and attachments.', output_suffix = NULL, search_tags = '["Send Outlook"]' WHERE tool = 'SendEmail';
        RAISE NOTICE 'Existing Tool [%]: id=%','SendEmail', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'email', 'SendEmail', 'sendEmail', 'Send one Outlook email per input dataset row via Microsoft Graph using static values or column references for mailbox, recipients, subject, body, and attachments.', 'active', NULL, False, False, user_id, user_id, '["Send Outlook"]');
        RAISE NOTICE 'New Tool [%]: id=%','SendEmail', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();
    param_id_11 := uuid_generate_v7();
    param_id_12 := uuid_generate_v7();
    param_id_13 := uuid_generate_v7();
    param_id_14 := uuid_generate_v7();
    param_id_15 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Dataset containing rows used to resolve mailbox, recipients, subject, body, and attachments.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'mailbox', 'Sender mailbox UPN or email address. Use [field_name] to read from the input row.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'to', 'Recipient email address(es). Use [field_name] to read from the input row.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'cc', 'CC recipient email address(es). Use [field_name] to read from the input row.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'bcc', 'BCC recipient email address(es). Use [field_name] to read from the input row.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, TRUE, 'subject', 'Email subject. Supports [field_name] tokens and built-in [date] / [datetime] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, TRUE, 'body', 'Email body. Use [field_name] to read from the input row, for example [output] after ComposeHTML.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'body_format', 'Email body MIME type. Auto uses HTML when body column is output and the row output_format is html (ComposeHTML).', 'dropdown', '["auto", "html", "plain"]', 'auto', FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'add_attachment', 'When true, attach file bytes or a file path from the attachment column using attachment_filename.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'attachment', 'Column reference for attachment bytes (for example [file_bytes], [docx_file_bytes]) or a local file path (for example [file_path]). Cloud URLs are not supported; download to bytes first.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_11, user_id, tool_id, 11, FALSE, 'attachment_filename', 'First attachment filename pattern. Supports [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_12, user_id, tool_id, 12, FALSE, 'add_attachment_2', 'When true, attach a second file from attachment_2 using attachment_filename_2.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_13, user_id, tool_id, 13, FALSE, 'attachment_2', 'Column reference for attachment bytes (for example [file_bytes], [docx_file_bytes]) or a local file path (for example [file_path]). Cloud URLs are not supported; download to bytes first.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_14, user_id, tool_id, 14, FALSE, 'attachment_filename_2', 'Second attachment filename pattern. Supports [field_name] tokens.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_15, user_id, tool_id, 15, FALSE, 'save_as_draft', 'When true, create the message in Drafts without sending.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SendWhatsappMessage
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SendWhatsappMessage') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SendWhatsappMessage';
        UPDATE public.smartflow_tool SET action = 'output', content = 'message', name = 'sendWhatsappMessage', description = 'Send one WhatsApp message per input row using static values or dataset column references.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SendWhatsappMessage';
        RAISE NOTICE 'Existing Tool [%]: id=%','SendWhatsappMessage', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'message', 'SendWhatsappMessage', 'sendWhatsappMessage', 'Send one WhatsApp message per input row using static values or dataset column references.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SendWhatsappMessage', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Dataset containing rows used to resolve recipient and message values.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'from_number_id', 'The WhatsApp sender number ID.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'to_number', 'Recipient phone number or dataset column name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'to_is_field', 'Whether to_number is a dataset column name.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'message', 'Message text or dataset column name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'message_is_field', 'Whether message is a dataset column name.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'enabled', 'Whether the tool should send messages.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SerpAPI
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SerpAPI') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SerpAPI';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'web', name = 'serpAPI', description = 'Run a SerpAPI web search and return normalized search result rows.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SerpAPI';
        RAISE NOTICE 'Existing Tool [%]: id=%','SerpAPI', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'web', 'SerpAPI', 'serpAPI', 'Run a SerpAPI web search and return normalized search result rows.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SerpAPI', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();
    param_id_10 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'query', 'Search query (e.g., "insurance fraud 2025", "retail fashion trends").', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'api_key', 'SerpApi API key.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'num_results', 'Number of results to return (default: 10).', 'int', NULL, 10, FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'engine', 'Search engine to use.', 'dropdown', '["google", "bing"]', 'google', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'recency', 'Recency for the search (24h, 7d, 14d, 30d, 60d).', 'dropdown', '["24h", "7d", "14d", "30d", "60d"]', NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'geolocation', 'Geolocation for local results (e.g., "New York, NY").', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'include_news', 'Include Google News results if True.', 'bool', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'include_maps', 'Include Google Maps/local results if True.', 'bool', NULL, NULL, FALSE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'include_shopping', 'Include Google Shopping results if True.', 'bool', NULL, NULL, FALSE, user_id, user_id),
    (param_id_10, user_id, tool_id, 10, FALSE, 'output_file', 'File path to save JSON results (optional).', 'hidden', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SortData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SortData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SortData';
        UPDATE public.smartflow_tool SET action = 'preparation', content = 'data', name = 'sortData', description = 'Sort rows by one or more columns ascending or descending.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SortData';
        RAISE NOTICE 'Existing Tool [%]: id=%','SortData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'preparation', 'data', 'SortData', 'sortData', 'Sort rows by one or more columns ascending or descending.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SortData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'sort', 'Comma-separated list of columns to sort by, with optional sort direction (asc or desc).', 'sort_table', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SummarizeData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SummarizeData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SummarizeData';
        UPDATE public.smartflow_tool SET action = 'transform', content = 'data', name = 'summarizeData', description = 'Group by fields and compute aggregations (sum, count, min, max, average, etc.).', output_suffix = NULL, search_tags = '["Group by"]' WHERE tool = 'SummarizeData';
        RAISE NOTICE 'Existing Tool [%]: id=%','SummarizeData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'transform', 'data', 'SummarizeData', 'summarizeData', 'Group by fields and compute aggregations (sum, count, min, max, average, etc.).', 'active', NULL, False, False, user_id, user_id, '["Group by"]');
        RAISE NOTICE 'New Tool [%]: id=%','SummarizeData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be summarized.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'group_by', 'The columns to group by.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'action', 'The actions to apply to the columns.', 'summarize_table', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'concat_separator', 'The separator used when an action is concat.', 'str', NULL, '', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: SyncProjectInputFile
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'SyncProjectInputFile') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'SyncProjectInputFile';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'syncProjectInputFile', description = 'Sync project input files into the working folder using the project identifier.', output_suffix = NULL, search_tags = NULL WHERE tool = 'SyncProjectInputFile';
        RAISE NOTICE 'Existing Tool [%]: id=%','SyncProjectInputFile', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'SyncProjectInputFile', 'syncProjectInputFile', 'Sync project input files into the working folder using the project identifier.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SyncProjectInputFile', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: TagOutlookCategory
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'TagOutlookCategory') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'TagOutlookCategory';
        UPDATE public.smartflow_tool SET action = 'output', content = 'email', name = 'tagOutlookCategory', description = 'Apply Outlook category tags to emails based on values from specified dataset columns.', output_suffix = NULL, search_tags = NULL WHERE tool = 'TagOutlookCategory';
        RAISE NOTICE 'Existing Tool [%]: id=%','TagOutlookCategory', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'email', 'TagOutlookCategory', 'tagOutlookCategory', 'Apply Outlook category tags to emails based on values from specified dataset columns.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','TagOutlookCategory', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'mailbox', 'The mailbox email address or UPN where the target Outlook emails are located.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'data', 'Dataset containing Outlook email records. Each record must include an email ID.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'column_list', 'The dataset columns used to generate Outlook category labels.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'column_tag', 'An optional prefix added to each generated Outlook category label.', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: TextToColumn
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'TextToColumn') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'TextToColumn';
        UPDATE public.smartflow_tool SET action = 'parse', content = 'data', name = 'textToColumn', description = 'Split a delimited text field into multiple dataset columns.', output_suffix = NULL, search_tags = '["Split to Column"]' WHERE tool = 'TextToColumn';
        RAISE NOTICE 'Existing Tool [%]: id=%','TextToColumn', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'parse', 'data', 'TextToColumn', 'textToColumn', 'Split a delimited text field into multiple dataset columns.', 'active', NULL, False, False, user_id, user_id, '["Split to Column"]');
        RAISE NOTICE 'New Tool [%]: id=%','TextToColumn', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'source_column', 'The text column to split into multiple columns.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'delimiter', 'Delimiter character(s) used to split the text. Enter one character for a single delimiter, or multiple characters to split on any of them (e.g. "-_~ " for hyphen, underscore, tilde, and space).', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'new_columns', 'Optional list of output column names for the split values.', 'list', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'new_column_prefix', 'Column name prefix to use when output column names are not provided.', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'keep_source', 'Whether to keep the original source column in the output dataset.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'trim_values', 'Whether to remove leading and trailing spaces from each split value.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'max_columns', 'Maximum number of columns to create. Leave empty to create all detected columns.', 'int', NULL, NULL, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: TextToRow
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'TextToRow') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'TextToRow';
        UPDATE public.smartflow_tool SET action = 'parse', content = 'data', name = 'textToRow', description = 'Split a delimited text field into one output row per value.', output_suffix = NULL, search_tags = '["Split to Row"]' WHERE tool = 'TextToRow';
        RAISE NOTICE 'Existing Tool [%]: id=%','TextToRow', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'parse', 'data', 'TextToRow', 'textToRow', 'Split a delimited text field into one output row per value.', 'active', NULL, False, False, user_id, user_id, '["Split to Row"]');
        RAISE NOTICE 'New Tool [%]: id=%','TextToRow', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'source_column', 'The text column to split into multiple rows.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'delimiter', 'Delimiter character(s) used to split the text. Enter one character for a single delimiter, or multiple characters to split on any of them (e.g. "-_~ " for hyphen, underscore, tilde, and space).', 'str', NULL, ',', FALSE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'output_column', 'Column name for each split value. Defaults to source_column (replaces the original value in place).', 'str', NULL, NULL, FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'keep_source', 'When output_column differs from source_column, keep the original delimited source column in the output.', 'bool', NULL, FALSE, FALSE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'trim_values', 'Whether to remove leading and trailing spaces from each split value.', 'bool', NULL, TRUE, FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'max_rows', 'Maximum number of rows to create per input row. Leave empty to create all detected parts.', 'int', NULL, NULL, FALSE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'skip_empty', 'Whether to skip empty values after splitting.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: TransposeData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'TransposeData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'TransposeData';
        UPDATE public.smartflow_tool SET action = 'transform', content = 'data', name = 'transposeData', description = 'Unpivot: keep key fields and turn measure columns into name/value rows.', output_suffix = NULL, search_tags = '["Unpivot"]' WHERE tool = 'TransposeData';
        RAISE NOTICE 'Existing Tool [%]: id=%','TransposeData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'transform', 'data', 'TransposeData', 'transposeData', 'Unpivot: keep key fields and turn measure columns into name/value rows.', 'active', NULL, False, False, user_id, user_id, '["Unpivot"]');
        RAISE NOTICE 'New Tool [%]: id=%','TransposeData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be transposed.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'key_fields', 'The columns to keep as keys.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'data_fields', 'The columns to transpose into name/value rows.', 'column_list', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: Union
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'Union') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'Union';
        UPDATE public.smartflow_tool SET action = 'combine', content = 'data', name = 'union', description = 'Union two datasets vertically with flexible alignment by column name or position.', output_suffix = NULL, search_tags = '["stack"]' WHERE tool = 'Union';
        RAISE NOTICE 'Existing Tool [%]: id=%','Union', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'combine', 'data', 'Union', 'union', 'Union two datasets vertically with flexible alignment by column name or position.', 'active', NULL, False, False, user_id, user_id, '["stack"]');
        RAISE NOTICE 'New Tool [%]: id=%','Union', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'dataset to be unioned.', 'multi_step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'mode', 'Mode for the union. Supported values: name, position. ', 'dropdown', '["name", "position"]', 'name', FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'include_extra_columns', 'Include extra columns from the right dataset.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UpdateInstantMessage
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UpdateInstantMessage') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UpdateInstantMessage';
        UPDATE public.smartflow_tool SET action = 'output', content = 'message', name = 'updateInstantMessage', description = 'Update instant message processing status on supported messaging platforms.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UpdateInstantMessage';
        RAISE NOTICE 'Existing Tool [%]: id=%','UpdateInstantMessage', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'message', 'UpdateInstantMessage', 'updateInstantMessage', 'Update instant message processing status on supported messaging platforms.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UpdateInstantMessage', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset of instant messages to update.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'eval_column', 'Columns containing values mapped to patch fields.', 'column_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'columns', 'Target patch field names (classification, category, sensitivity).', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UpdateProjectFiles
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UpdateProjectFiles') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UpdateProjectFiles';
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'updateProjectFiles', description = 'Update project working-file records with status and optional extracted text or JSON.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UpdateProjectFiles';
        RAISE NOTICE 'Existing Tool [%]: id=%','UpdateProjectFiles', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'UpdateProjectFiles', 'updateProjectFiles', 'Update project working-file records with status and optional extracted text or JSON.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UpdateProjectFiles', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'status', 'Project file status to apply.', 'dropdown', '["new", "changed", "processed", "deleted", "failed", "pending", "approved", "not_approved", "completed"]', NULL, FALSE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'extract_text', 'Column containing extracted text to store on the project file record.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'extract_json', 'Column containing extracted JSON to store on the project file record.', 'column', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserData
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserData') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserData';
        UPDATE public.smartflow_tool SET action = 'input', content = 'text', name = 'userData', description = 'Capture user data for downstream processing.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserData';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserData', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'text', 'UserData', 'userData', 'Capture user data for downstream processing.', 'active', NULL, False, True, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserData', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'allow_updates', 'When true, allow the user to update this value at run time.', 'bool', NULL, TRUE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserDataColumn
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserDataColumn') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserDataColumn';
        UPDATE public.smartflow_tool SET action = 'input', content = 'data', name = 'userDataColumn', description = 'Capture user data column for downstream processing.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserDataColumn';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserDataColumn', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'data', 'UserDataColumn', 'userDataColumn', 'Capture user data column for downstream processing.', 'active', NULL, False, True, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserDataColumn', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be used within this tool as input.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'column', 'The column name to be captured.', 'column', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'allow_updates', 'When true, allow the user to update this value at run time.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserList
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserList') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserList';
        UPDATE public.smartflow_tool SET action = 'input', content = 'list', name = 'userList', description = 'Capture multiline user input and convert each non-empty line into a dataset row for downstream processing.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserList';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserList', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'list', 'UserList', 'userList', 'Capture multiline user input and convert each non-empty line into a dataset row for downstream processing.', 'active', NULL, False, True, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserList', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'query_list', 'User list input.', 'multi_line_list', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'allow_updates', 'When true, allow the user to update this value at run time.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserProject
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserProject') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserProject';
        UPDATE public.smartflow_tool SET action = 'input', content = 'list', name = 'userProject', description = 'Capture user project input and convert it into a dataframe for downstream processing.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserProject';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserProject', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'list', 'UserProject', 'userProject', 'Capture user project input and convert it into a dataframe for downstream processing.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserProject', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'project_id', 'User project id.', 'project_id', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'process_name', 'Process Name', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'project_file_id', 'User file id.', 'project_file_id', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserQuery
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserQuery') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserQuery';
        UPDATE public.smartflow_tool SET action = 'input', content = 'text', name = 'userQuery', description = 'Capture a natural-language query string for downstream LLM or search steps.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserQuery';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserQuery', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'text', 'UserQuery', 'userQuery', 'Capture a natural-language query string for downstream LLM or search steps.', 'active', NULL, False, True, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserQuery', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'query', 'User question or request text.', 'multi_line', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'allow_updates', 'When true, allow the user to update this value at run time.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: UserTable
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'UserTable') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'UserTable';
        UPDATE public.smartflow_tool SET action = 'input', content = 'data', name = 'userTable', description = 'Capture a user''s table input and pass it to downstream tools.', output_suffix = NULL, search_tags = NULL WHERE tool = 'UserTable';
        RAISE NOTICE 'Existing Tool [%]: id=%','UserTable', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'input', 'data', 'UserTable', 'userTable', 'Capture a user''s table input and pass it to downstream tools.', 'active', NULL, False, True, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','UserTable', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'query_table', 'User table input.', 'input_table', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'allow_updates', 'When true, allow the user to update this value at run time.', 'bool', NULL, FALSE, FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: WriteDatabase
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'WriteDatabase') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'WriteDatabase';
        UPDATE public.smartflow_tool SET action = 'output', content = 'database', name = 'writeDatabase', description = 'Write a dataset to an external database table using insert, replace, create, or update behavior.', output_suffix = NULL, search_tags = NULL WHERE tool = 'WriteDatabase';
        RAISE NOTICE 'Existing Tool [%]: id=%','WriteDatabase', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags) 
    VALUES (tool_id, user_id, TRUE, 'output', 'database', 'WriteDatabase', 'writeDatabase', 'Write a dataset to an external database table using insert, replace, create, or update behavior.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','WriteDatabase', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to write to the database.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'database_id', 'The database connection identifier to write to.', 'database_id', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, TRUE, 'table_name', 'The target database table name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, TRUE, 'output_mode', 'Controls how records are written to the target table.', 'dropdown', '["add_to_existing", "replace_existing_data", "replace_table", "create_new_only", "update_existing_records"]', 'add_to_existing', FALSE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'key_columns', 'Columns used to match existing records for update mode.', 'list', NULL, '[]', TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'update_columns', 'Columns to update. Leave empty to update all non-key matching columns.', 'list', NULL, '[]', TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'batch_size', 'Number of records to write per batch.', 'int', NULL, 2000, FALSE, user_id, user_id);



    ---------------------------------
    -- TOOL NAME: ProcessKnowledgeBaseAssets
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseAssets') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ProcessKnowledgeBaseAssets';
        UPDATE public.smartflow_tool SET action = 'process', content = 'file', name = 'processKnowledgeBaseAssets', description = 'Re-process knowledge base assets (chunk and embed) for refresh or reindex schedules.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ProcessKnowledgeBaseAssets';
        RAISE NOTICE 'Existing Tool [%]: id=%','ProcessKnowledgeBaseAssets', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags)
    VALUES (tool_id, user_id, TRUE, 'process', 'file', 'ProcessKnowledgeBaseAssets', 'processKnowledgeBaseAssets', 'Re-process knowledge base assets (chunk and embed) for refresh or reindex schedules.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ProcessKnowledgeBaseAssets', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'knowledge_base_id', 'The knowledge base whose assets should be processed.', 'knowledge_base_id', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, FALSE, 'scope', 'Which assets to process: outdated (new/outdated/error) or all processable assets.', 'dropdown', '["outdated", "all"]', 'outdated', FALSE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: CreateS3Connection
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'CreateS3Connection') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'CreateS3Connection';
        UPDATE public.smartflow_tool SET action = 'platform', content = 'file', name = 'createS3Connection', description = 'Create a cloud storage setting. Creates cloud_connection_credential when keys are provided, or reuses cloud_connection_credential_id.', output_suffix = NULL, search_tags = NULL WHERE tool = 'CreateS3Connection';
        RAISE NOTICE 'Existing Tool [%]: id=%','CreateS3Connection', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags)
    VALUES (tool_id, user_id, TRUE, 'platform', 'file', 'CreateS3Connection', 'createS3Connection', 'Create a cloud storage setting. Creates cloud_connection_credential when keys are provided, or reuses cloud_connection_credential_id.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','CreateS3Connection', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();
    param_id_8 := uuid_generate_v7();
    param_id_9 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, FALSE, 'id', 'Optional setting id. If omitted, a new id is generated.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'name', 'Display name for the cloud storage setting.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'cloud_connection_credential_id', 'Existing cloud_connection_credential id. When set, provider/keys are not required.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'provider', 'Cloud provider key from cloud_provider (e.g. aws, azure). Required when creating a new credential.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, FALSE, 'access_key_id', 'Access key for a new credential. Required when cloud_connection_credential_id is omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, FALSE, 'secret_access_key', 'Secret key for a new credential. Required when cloud_connection_credential_id is omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, TRUE, 'region', 'Region for the storage setting.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_8, user_id, tool_id, 8, FALSE, 'bucket', 'Optional default bucket or container name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_9, user_id, tool_id, 9, FALSE, 'prefix', 'Optional default key prefix (folder).', 'str', NULL, NULL, TRUE, user_id, user_id);


    ---------------------------------
    -- TOOL NAME: ListS3Files
    ---------------------------------
    IF EXISTS (SELECT 1 FROM public.smartflow_tool WHERE tool = 'ListS3Files') THEN
        SELECT id INTO STRICT tool_id FROM public.smartflow_tool WHERE tool = 'ListS3Files';
        UPDATE public.smartflow_tool SET action = 'list_source', content = 'file', name = 'listS3Files', description = 'List S3 objects using a registered connection with optional bucket, prefix, filename pattern, and subfolder search criteria.', output_suffix = NULL, search_tags = NULL WHERE tool = 'ListS3Files';
        RAISE NOTICE 'Existing Tool [%]: id=%','ListS3Files', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags)
    VALUES (tool_id, user_id, TRUE, 'list_source', 'file', 'ListS3Files', 'listS3Files', 'List S3 objects using a registered connection with optional bucket, prefix, filename pattern, and subfolder search criteria.', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','ListS3Files', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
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
        UPDATE public.smartflow_tool SET action = 'output', content = 'file', name = 'saveToS3', description = 'Serialize content and upload a file to AWS S3 using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).', output_suffix = NULL, search_tags = NULL WHERE tool = 'SaveToS3';
        RAISE NOTICE 'Existing Tool [%]: id=%','SaveToS3', tool_id;
        DELETE from public.smartflow_tool_param where smartflow_tool_id = tool_id;
    ELSE
        tool_id := uuid_generate_v7();
        INSERT INTO public.smartflow_tool (id, user_id, is_system, action, content, tool, name, description, status, output_suffix, is_input, is_variable, created_by, updated_by, search_tags)
    VALUES (tool_id, user_id, TRUE, 'output', 'file', 'SaveToS3', 'saveToS3', 'Serialize content and upload a file to AWS S3 using a registered connection (txt, md, csv, json, xlsx, parquet, duckdb, docx, pptx).', 'active', NULL, False, False, user_id, user_id, NULL);
        RAISE NOTICE 'New Tool [%]: id=%','SaveToS3', tool_id;
    END IF;

    param_id_1 := uuid_generate_v7();
    param_id_2 := uuid_generate_v7();
    param_id_3 := uuid_generate_v7();
    param_id_4 := uuid_generate_v7();
    param_id_5 := uuid_generate_v7();
    param_id_6 := uuid_generate_v7();
    param_id_7 := uuid_generate_v7();

    INSERT INTO public.smartflow_tool_param (id, user_id, smartflow_tool_id, seq_no, is_required, name, description, type, options, default_value, allow_variable, created_by, updated_by)
    VALUES
    (param_id_1, user_id, tool_id, 1, TRUE, 'data', 'Dataset to be saved to S3.', 'step_output', NULL, NULL, FALSE, user_id, user_id),
    (param_id_2, user_id, tool_id, 2, TRUE, 'connection_id', 'Registered S3 connection identifier from CreateS3Connection.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_3, user_id, tool_id, 3, FALSE, 'bucket', 'Destination S3 bucket. Defaults to the connection bucket when omitted.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_4, user_id, tool_id, 4, FALSE, 'folder_path', 'S3 key prefix (folder) for the uploaded file.', 'str', NULL, '', TRUE, user_id, user_id),
    (param_id_5, user_id, tool_id, 5, TRUE, 'filename', 'Destination file name.', 'str', NULL, NULL, TRUE, user_id, user_id),
    (param_id_6, user_id, tool_id, 6, TRUE, 'output_format', 'Serialization format for the uploaded file.', 'dropdown', '["txt", "md", "csv", "json", "xlsx", "parquet", "duckdb", "docx", "pptx", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tif", "tiff"]', 'csv', FALSE, user_id, user_id),
    (param_id_7, user_id, tool_id, 7, FALSE, 'upload_mode', 'S3 upload mode when the object already exists.', 'dropdown', '["overwrite", "add", "update"]', 'overwrite', FALSE, user_id, user_id);

END;
$$
LANGUAGE plpgsql;
