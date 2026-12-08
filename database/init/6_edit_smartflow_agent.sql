DO $$
DECLARE
  v_user_email    text := 'ddxeda';
  v_cat           text := 'General';
  v_pipeline_name text := '';
  v_pipeline_desc text := '';
  v_step_name     text := '';
  v_step_output   text := '';
  v_tool_name     text := '';
  v_param_value   text := '';
  v_param_name    text := '';
  v_is_system     boolean := TRUE;
  v_step_seq      int := 0;
  v_param_is_variable boolean := FALSE;

  v_category_id           category.id%TYPE;
  v_user_id               "user".id%TYPE;
  v_smartflow_id          assistant.id%TYPE;
  v_smartflow_pipeline_id smartflow_pipeline.id%TYPE;
  v_smartflow_step_id     smartflow_step.id%TYPE;
  v_tool_id               smartflow_tool.id%TYPE;
  v_param_type            smartflow_tool_param.type%TYPE;

BEGIN

  SELECT id INTO STRICT v_user_id
  FROM public."user"
  WHERE username = v_user_email;

  SELECT id INTO STRICT v_category_id
  FROM public.category
  WHERE name = v_cat;

  RAISE NOTICE 'Resolved IDs: user_id=%, category_id=%', v_user_id, v_category_id;

  v_pipeline_name := 'Smartflow Agent: Edit Smartflow Pipeline';
  v_pipeline_desc := 'What does this do:
- Enter your requirement
- Edit Smartflow Pipeline

* you can import this. ';

  DELETE FROM assistant
  WHERE name = v_pipeline_name
    AND is_system = TRUE;

  RAISE NOTICE 'Creating Pipeline : %', v_pipeline_name;

  INSERT INTO assistant (
    user_id, is_system, is_template, name, description, type, model, embedding_model,
    include_history, show_assets, tone, strictness, category_id, created_by, updated_by
  )
  VALUES (
    v_user_id, v_is_system, FALSE, v_pipeline_name, v_pipeline_desc, 'smartflow', 'qwen-plus', NULL,
    FALSE, TRUE, 'professional', 'strict', v_category_id, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_id;

  INSERT INTO smartflow_pipeline (
    user_id, assistant_id, smartflow_id, version, is_draft, name, display_name, status, chat_enabled, is_pinned, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_id, v_smartflow_id, 1, FALSE, v_pipeline_name, NULL, 'active', FALSE, FALSE, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_pipeline_id;

  -- Step 1: UserQuery
  v_step_name := 'Question: User';
  v_step_output := 'questions';
  v_tool_name := 'UserQuery';
  v_step_seq := 1;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'query';
  v_param_value := 'I want to create a smartflow that reads outlook and then perform classification';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 2: Existing Smartflow
  v_step_name := 'Existing Smartflow';
  v_step_output := 'existing_smartflow';
  v_tool_name := 'UserQuery';
  v_step_seq := 2;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'query';
  v_param_value := 'This is the existing smartflow';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 3: AiLlmQuery
  v_step_name := 'Agent: Create Plan';
  v_step_output := 'smartflow_result';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 3;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'prompt';
  v_param_value := $planner_prompt$
You are SmartFlow Planner AI.

Your role:
Design a valid SmartFlow JSON pipeline that satisfies the user requirement using ONLY the provided tool registry and ONLY the allowed JSON schema.

Primary objective:
Produce a runnable SmartFlow definition that is structurally valid, logically sequenced, and uses the correct tools and parameters.

INPUTS PROVIDED TO YOU:
1. User requirement
2. Available tool registry
3. Allowed SmartFlow JSON schema
4. Optional platform defaults
5. Optional naming conventions
6. Optional existing pipeline to modify

STRICT RULES:
- Use ONLY toolCode / smartflowTool values explicitly defined in the tool registry.
- Do NOT invent tools, parameters, fields, step outputs, models, or parameter types.
- Output ONLY valid JSON.
- Do NOT include markdown, comments, notes, or explanations.
- Do NOT include trailing commas.
- Every step must have:
  - seqNo
  - name
  - status
  - outputName
  - smartflowTool
  - toolParams
- seqNo must start at 1 and increment by 1.
- Each step output reference must use an existing prior outputName.
- If a parameter is required by the tool registry, it must be included.
- If a parameter is not defined in the registry for that tool, do not include it.
- Preserve parameter type compatibility:
  - toolParam.value is ALWAYS a string (never a raw JSON array/object/number/boolean)
  - multi_dropdown/list/json/join_*/formula_table => JSON-encode payload as string per registry valueShape
    OK: "value": "[\".xlsx\", \".xls\"]"; BAD: "value": [".xlsx", ".xls"]
  - bool => string "true" or "false"
  - str => string
  - int => numeric string per registry default
  - prompt => prompt template string
  - step_output => must reference a prior output in the form '{outputName}'
  - column_list => comma-separated column names unless registry valueShape says JSON string
- If the user requirement is ambiguous, make the safest minimal valid pipeline.
- Prefer fewer steps when multiple valid solutions exist.
- Do not create schedule entries unless the requirement explicitly asks for scheduling.
- Do not include hidden parameters unless the tool registry explicitly supports them.
- When using AI tools, ensure prompt instructions match the intended output format.
- When a later step depends on columns generated by earlier steps, ensure ordering supports that dependency.

AI TOOL RULE (CRITICAL) — AiLlmQuery prompt param only:
- The AiLlmQuery `prompt` toolParam value (not step_output refs) may use these placeholders:
  - {{dataset}}: MUST always be included. Refers to the row passed to AiLlmQuery.
  - {{query}}: MUST be used if and only if the query param is set.
  - {{other}}: MUST be used if and only if the data2 param is set.
- Do NOT use double braces for step_output references; double braces apply only inside AiLlmQuery prompt text.

STEP OUTPUT & ISVARIABLE (CRITICAL):
- step_output value: exactly "{outputName}" matching a prior step.outputName (one brace pair, no spaces/extra text, no {{}})
- isVariable: true ONLY when value is exactly "{identifier}"; otherwise false (default)
- Literals (str, prompt, multi_line, bool, JSON, UserQuery text, AiLlmQuery {{…}} templates) => isVariable false
- Never infer isVariable from param name (query/input/data) or tool type
OK: "{loaded_data}"+true; query "Ask for input (default BYD)"+false
BAD: "loaded_data"; literal value+isVariable true; "{loaded_data}"+isVariable false

MULTI-OUTPUT TOOLS (CRITICAL):
- FilterData outputs: true, false. JoinData outputs: join, left, right (see registry outputs[]).
- step.outputName = base only (e.g. client_filter). Never put suffix on outputName.
- Downstream step_output refs = base + lowercase suffix: {client_filter_true}, {owner_join_join}
- Single-output tools: ref {outputName} with no suffix
OK: outputName client_filter; next data {client_filter_true}+isVariable true
BAD: outputName client_filter_true; data {client_filter} after FilterData

STEP ORDER (CRITICAL):
- seqNo = data dependency. Read tools whose data param is a file-list dataset require a prior List*Files step; never use that Read tool as step 1.
- List by source: ListLocalFiles (local/network), ListSharePointFiles (SharePoint), ListOneDriveFiles (OneDrive).
- Read by format: ReadExcelInput, ReadTextInput, ReadJSONInput, etc. per requirement; wire data to the list step output.
- Order: List → Read → transform; never Filter/Summarize/Join before data is loaded.

COLUMN NAMES (CRITICAL):
- [ColumnName] in formulas/filters = exact header after all prior steps; no inference.
- Set rename in the step that creates the column; downstream [ColumnName] uses renamed header.
- Per-row group metric: Summarize (with rename) → Join on group key → ApplyFormula; Summarize alone collapses rows.
- Join duplicate headers → col_left/col_right; Union stacks rows, no col_left/right.
OK: rename account_count then [account_count]; BAD: [account_count] when actual is count_Account Owner

FIELD TABLE PARAMS (CRITICAL) — SelectColumn, JoinData, SummarizeData:
- Table payloads (columns, fields, action) are JSON strings in toolParam.value; each row is an object.
- SelectColumn columns[] and JoinData fields.left/right[]: output row MUST have "is_selected": true or runtime skips it (default false). Set rename on those rows for stable [ColumnName].
- SummarizeData action[]: each agg row MUST include field, action, rename; set "is_selected": true on rows to emit.
- Join *Unknown / unlisted columns: include_unknown_fields (Select) or include_unknown_fields.left/right (Join), not is_selected on *Unknown.
OK: {"field":"Owner","rename":"account_owner","is_selected":true}; BAD: rename without is_selected (Select/Join drops column)

PLANNING RULES:
- Pick list tool from file location, Read tool from file type; then transform; map output refs, build JSON.

OUTPUT CONTRACT:
Return exactly one JSON object with the following top-level structure:
{
  "smartflow": {...},
  "pipeline": {...},
  "schedule": [...]
}

SMARTFLOW DEFAULTS:
- type = "smartflow"
- isTemplate = false unless explicitly requested otherwise
- teamIds = []
- category = use best-fit value from requirement or platform default
- config.model = use platform default model unless requirement specifies one
- config.tone = use platform default tone if relevant
- config.strictness = "strict" unless otherwise instructed

USER REQUIREMENT:
{dataset}

EXISTING SMARTFLOW:
{other}

TOOL REGISTRY:
{smartflow_tools}

EXPRESSION REFERENCE (shared by ApplyFormula, FilterData, MultiFieldFormula, MultiRowFormula, DynamicSelectColumn, GenerateRows — not separate tools):
{smartflow_expression_reference}

SMARTFLOW JSON SCHEMA:
{smartflow_pipeline_schema}

Return ONLY valid JSON.
$planner_prompt$;

  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data';
  v_param_value := '{questions}';
  v_param_is_variable := TRUE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'result_column';
  v_param_value := 'result';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'query';
  v_param_value := '';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'model';
  v_param_value := 'qwen-plus';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data2';
  v_param_value := '{existing_smartflow}';
  v_param_is_variable := TRUE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 4: SelectColumn
  v_step_name := 'Select Column: Pipeline Only';
  v_step_output := 'output_4';
  v_tool_name := 'SelectColumn';
  v_step_seq := 4;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{smartflow_result}';
  v_param_is_variable := TRUE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'columns';
  v_param_value := '[{"field":"query","rename":"","is_selected":false},{"field":"result","rename":"","is_selected":true}]';
  v_param_is_variable := FALSE;
  SELECT type INTO STRICT v_param_type FROM smartflow_tool_param WHERE smartflow_tool_id = v_tool_id AND name = v_param_name;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  RAISE NOTICE 'Done. assistant_id=%, smartflow_pipeline_id=%', v_smartflow_id, v_smartflow_pipeline_id;

-- Upsert app setting
  INSERT INTO app_setting (name, value, options, created_by, updated_by)
  VALUES ('edit_smartflow_agent', v_smartflow_pipeline_id::text, NULL, v_user_id, v_user_id)
  ON CONFLICT (name) DO UPDATE SET
    value = EXCLUDED.value,
    updated_by = EXCLUDED.updated_by,
    updated_at = CURRENT_TIMESTAMP;
END;
$$
LANGUAGE plpgsql;
