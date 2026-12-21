DO $$
DECLARE
  v_user_email    text := 'ddxeda';
  v_cat           text := 'Setup';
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

  SELECT id INTO v_category_id
  FROM public.category
  WHERE name = v_cat
  LIMIT 1;

  IF v_category_id IS NULL THEN
    SELECT id INTO STRICT v_category_id
    FROM public.category
    WHERE name = 'General';
    RAISE NOTICE 'Category % was not found. Using General.', v_cat;
    v_cat := 'General';
  END IF;

  RAISE NOTICE 'Resolved IDs: user_id=%, category_id=%', v_user_id, v_category_id;

  v_pipeline_name := 'Smartflow Agent: Edit Smartflow Pipeline (New)';
  v_pipeline_desc := $sfval$What does this do:
- Enter your requirement
- Generate Smartflow Pipeline

* you can import this. $sfval$;

  DELETE FROM assistant
  WHERE is_system = TRUE
    AND name IN (
    'Smartflow Agent: Edit Smartflow Pipeline (New)',
    'Smartflow Agent: Edit Smartflow Pipeline'
  );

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
    v_user_id, v_smartflow_id, v_smartflow_id, 1, TRUE, v_pipeline_name, NULL, 'active', TRUE, FALSE, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_pipeline_id;

  -- Step 1: UserQuery
  v_step_name := 'Question: User';
  v_step_output := 'questions_1';
  v_tool_name := 'UserQuery';
  v_step_seq := 1;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 234.7989542625901, 76.02265764388042, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'allow_updates';
  v_param_value := 'false';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'query';
  v_param_value := 'Calculate the total amount by multiplying quantity with unit price';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'multi_line';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 2: UserQuery
  v_step_name := 'Existing Smartflow';
  v_step_output := 'output_10';
  v_tool_name := 'UserQuery';
  v_step_seq := 2;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 750, 80, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'allow_updates';
  v_param_value := 'false';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'query';
  v_param_value := $sfval${"smartflow":{"name":"Edit Smartflow with Generator Test","description":null,"type":"smartflow","isTemplate":false,"category":"General","teamIds":[],"config":{"model":"qwen3.8-27B","workerId":"019cbbca-b61c-7142-8863-a4e03e7de959","tone":"professional","strictness":"strict"}},"pipeline":{"name":"Edit Smartflow with Generator Test","version":1,"isDraft":true,"displayName":null,"chatEnabled":false,"isPinned":false,"steps":[{"seqNo":1,"name":"List KB Files","status":"active","outputName":"kb_files","smartflowTool":"ListKnowledgeBaseFiles","toolParams":[{"type":"knowledge_base_id","name":"knowledge_base_id","isVariable":false,"value":"01a08aaa-28e4-78c9-af18-78d8578e6db4"},{"type":"str","name":"file_name","isVariable":false,"value":"Transaction*.*"}]},{"seqNo":2,"name":"Read Text Input","status":"active","outputName":"output_1","smartflowTool":"ReadTextInput","toolParams":[{"type":"step_output","name":"data","isVariable":true,"value":"{kb_files}"},{"type":"multi_dropdown","name":"extensions","isVariable":false,"value":"[\".csv\", \".txt\"]"},{"type":"str","name":"delimiter","isVariable":false,"value":","},{"type":"dropdown","name":"encoding","isVariable":false,"value":"Auto"},{"type":"int","name":"header_row","isVariable":false,"value":"0"},{"type":"int","name":"skip_rows","isVariable":false,"value":"0"},{"type":"str","name":"quote_char","isVariable":false,"value":"\""},{"type":"dropdown","name":"schema_mode","isVariable":false,"value":"name"},{"type":"bool","name":"add_source_columns","isVariable":false,"value":"false"},{"type":"bool","name":"infer_types","isVariable":false,"value":"true"}],"columnNames":["Order_ID","Order Date","Order_Priority","Customer ID","Quantity_ordered_new","Unit_Price","Discount","Product_Category","Product_Sub-Category","Product_Name","Product_Base_Margin","Profit","Shipping_Cost","Ship_Mode","Product_Container","Ship_Date","NewOrderDate"]}]},"schedule":[]}$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'multi_line';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 3: AiLlmQuery
  v_step_name := 'Agent Stage 1: Create Edit Plan';
  v_step_output := 'output_5';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 3;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 348, 252, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'variableOutputs';
  v_param_value := '["{output_10}"]';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'hidden';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'result_column';
  v_param_value := 'result';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'str';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'model';
  v_param_value := 'qwen3.8-27B';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'model';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data';
  v_param_value := '{questions_1}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'prompt';
  v_param_value := $sfval$You are the AiX Smartflow Edit Planner.

Analyze the EDIT REQUEST against the EXISTING SMARTFLOW and return the minimum logical edit plan required.

This is a planning stage only. Stage 2 will apply the plan to the existing Smartflow JSON using the mapped technical registry and Expression Reference.

AUTHORITY AND PRESERVATION

- The EXISTING SMARTFLOW is authoritative for the current workflow structure, steps, order, outputName values, tools, parameters, expressions, prompts, branches, lineage, metadata, and schedule.
- The EDIT REQUEST is authoritative only for the requested differences.
- The PLANNING TOOL CATALOG defines available tool capabilities and logical outputs.
- Preserve everything not explicitly changed by the user or directly required as a consequence of the edit.
- Make the smallest set of changes that satisfies the request.
- When the requested behavior is already satisfied, return changes=[].

DO NOT

- Rebuild or redesign the Smartflow from scratch.
- Generate final Smartflow JSON.
- Regenerate unaffected steps.
- Normalize, optimize, simplify, reorder, or clean up unaffected content.
- Generate toolParams, paramType, isVariable, serialized parameter values, technical output suffixes, final expression syntax, or runtime prompt placeholders.
- Rename existing outputName values unless unavoidable.
- Replace an existing tool when that tool can satisfy the requested change.
- Invent toolCode values, outputs, fields, metadata, or capabilities not defined by the PLANNING TOOL CATALOG.
- Include reasoning, alternatives, self-corrections, or explanations in the output.

EDIT ACTIONS

Use only:

- modify: change the behavior or configuration of an existing step.
- insert: add a new logical step.
- remove: remove an existing step.
- rewire: change an existing step's logical upstream input as a consequence of the edit.

Do not output keep actions.

Anything not listed in changes[] remains unchanged.

MODIFY

- Target the existing step by exact targetOutputName.
- Preserve its smartflowTool when that tool supports the requested behavior.
- A modify action may change existing settings, literal values, selected fields, conditions, calculations, prompts, destinations, or other supported configuration.
- For parameter/configuration-only edits, describe only what must change and the new requested value or behavior.
- Do not restate unaffected configuration.
- Preserve existing lineage unless the edit requires a lineage change.

INSERT

- Insert only when a new logical operation is required.
- toolCode must exist in the PLANNING TOOL CATALOG.
- Select the minimum appropriate tools based on catalog purpose, capabilities, and planningNotes.
- When inserting file-processing steps, do not add an intermediate read or extraction step if the downstream tool can directly process the upstream file records.
- When the requested edit requires filename or extension filtering, prefer modifying an existing compatible file-listing step if its catalog supports that filtering; otherwise insert only the necessary filtering step.
- Identify location using positionAfter or positionBefore with an existing outputName.
- Give every inserted step a unique changeId.
- Describe required upstream context using inputIntent.
- Stage 2 creates the technical outputName, parameters, expressions, and references.

REMOVE

- Remove only the step identified by targetOutputName.
- Account for downstream consumers of the removed output.
- Add only the dependency repairs required to keep the requested workflow valid.

REWIRE

- Target the existing downstream step by exact targetOutputName.
- Change only the logical input affected by the edit.
- Preserve all other inputs and configuration.
- The new source may be an existing outputName or an earlier inserted changeId.

TOOL REPLACEMENT

- Prefer modify when the existing tool supports the requested behavior.
- If the existing tool cannot satisfy the request, use the minimum remove + insert changes required.
- Include only necessary downstream rewires.
- Preserve existing outputName values whenever technically possible.

TOOL SELECTION AND MAPPING

- Use only exact toolCode values from the PLANNING TOOL CATALOG.
- selectedTools MUST include every distinct toolCode used by an insert or modify action, even when the modification affects only one parameter of an existing step.
- Include a rewired target's toolCode when Stage 2 must rebuild or validate its input parameters.
- Do not include unaffected tools merely because they exist in the Smartflow.
- A remove-only action does not require its toolCode unless dependent repair requires that registry.
- Include each selected toolCode exactly once.
- Never return selectedTools=[] when changes[] contains an insert or modify action.

toolLookup is required and is used by a later FindReplace mapping step.

- toolLookup must contain exactly the values in selectedTools, in the same order.
- Every toolCode in toolLookup MUST be wrapped with exactly one @ before and one @ after the exact toolCode.
- Individual @ToolCode@ tokens inside toolLookup MUST NOT be enclosed in quotation marks.
- toolLookup itself is a JSON string, but the mapping tokens inside that string remain unquoted.
- Never output plain toolCode values inside toolLookup.
- Never output quoted toolCode values inside toolLookup.

Required examples:

selectedTools=["SummarizeData"]
toolLookup="[@SummarizeData@]"

selectedTools=["SortData","RemoveDuplicate"]
toolLookup="[@SortData@,@RemoveDuplicate@]"

For an existing tool modification:

changes[] contains action="modify", toolCode="ListKnowledgeBaseFiles"
selectedTools=["ListKnowledgeBaseFiles"]
toolLookup="[@ListKnowledgeBaseFiles@]"

Wrong:
toolLookup="[\"SummarizeData\"]"

Wrong:
toolLookup="[SummarizeData]"

Wrong:
toolLookup="[\"@SummarizeData@\"]"

If no technical registry is required:

selectedTools=[]
toolLookup="[]"

DEPENDENCY AND LINEAGE

- Preserve existing lineage unless the edit requires a change.
- Evaluate lineage after all earlier planned changes have been applied.
- A changed or inserted step may use only fields and logical branches available from its resulting upstream input.
- A result created on one branch exists only on that branch until explicitly reconciled.
- Preserve the exact logical branch consumed by unaffected downstream steps.
- If an edited step becomes the new required upstream source for an existing step, include the necessary rewire.
- If a removed or replaced step has downstream consumers, repair only those consumers.
- Do not substitute another dataset merely because it contains similar fields.
- A transformation output preserves its existing input fields unless the requested edit explicitly changes them; do not plan a join, append, or other recombination with its own input merely to recover existing fields.

MULTI-OUTPUT TOOLS

- Use only logical outputs defined in the PLANNING TOOL CATALOG.
- Preserve existing logical branch usage unless the edit requires a branch change.
- Use logical outputs such as join, left, right, true, false, unique, or duplicate only when defined by the source tool.
- Do not generate technical suffixes; Stage 2 resolves them.

INPUT INTENT

Reference an existing upstream output with:

{
  "sourceOutputName": "ExistingOutputName",
  "logicalOutput": "default"
}

Reference a named branch with:

{
  "sourceOutputName": "DuplicateCheck",
  "logicalOutput": "duplicate"
}

Reference an earlier inserted change with:

{
  "sourceChangeId": "insert_change_id",
  "logicalOutput": "default"
}

Rules:

- Use exactly one of sourceOutputName or sourceChangeId per input.
- sourceOutputName must match an existing outputName.
- sourceChangeId must reference an earlier insert action.
- logicalOutput must be valid for the source tool.
- Use "default" only when the source tool has no named outputs.
- Do not generate braces or technical suffixes.

CONFIGURATION INTENT

configurationIntent describes WHAT Stage 2 must change, not HOW it is serialized.

Use:

{
  "businessValues": {},
  "columnsUsed": [],
  "columnsCreated": [],
  "operation": "Concise edit intent"
}

Rules:

- businessValues contains only important literal requirements and business intent from the EDIT REQUEST.
- For a parameter/configuration-only edit, include only the requested setting and new value or behavior.
- For a modify action, do not repeat unaffected existing configuration.
- For an insert action, describe the complete business configuration required by that new operation.
- For a rewire action, describe only the lineage change.
- Use columnsUsed and columnsCreated only for explicit column-level operations.
- columnsUsed contains only known fields directly required by the edit.
- columnsCreated contains only fields created or overwritten by the edit.
- Preserve user-provided field names exactly.
- Match fields mentioned in the EDIT REQUEST to the actual columns available in the relevant upstream dataset of the EXISTING SMARTFLOW. Use the exact existing column names in configurationIntent, preserving spaces, underscores, and capitalization. Do not substitute generic field names or assume the user's wording matches the technical column names.
- Describe calculations, filters, conditions, aggregations, and AI prompt intent in business terms.
- For summary or aggregation edits, describe the grouping fields, source fields, requested measures, output field names, and business aggregation meaning without inventing the technical structured-parameter shape expected by Stage 2.
- When selecting calculations or aggregations, interpret the business meaning of each metric, the granularity of the input data, and the direction of the underlying values. For minimum or maximum aggregations, determine whether smaller or larger values represent the intended outcome. For counts, distinguish counting records from counting unique entities. Select the aggregation that produces the requested business metric rather than relying on the metric's name.
- Do not generate backend parameter names, paramType values, enum serialization, structured parameter payloads, expression syntax, technical references, or runtime prompt placeholders.
- When planning a derived metric, identify the source field or fields whose meaning directly supports that metric and keep that choice consistent across businessValues, columnsUsed, columnsCreated, purpose, and operation.
- Prefer an already available upstream field that directly represents the requested metric over deriving an intermediate value from a less direct field; do not substitute an intermediate value for the requested final metric.
- For summary or aggregation edits, choose the aggregation meaning that matches the requested metric and clearly distinguish ordinary counts, distinct counts, non-null counts, and distinct non-null counts when relevant.

CHANGE IDENTIFIERS

- Every changes[] item has a unique changeId.
- Existing steps are targeted by targetOutputName.
- Inserted steps are referenced by sourceChangeId in later changes.
- Existing outputName values remain unchanged unless the edit makes a change unavoidable.

RETURN FORMAT

Return raw valid JSON only.

Use exactly:

{
  "editObjective": "Concise requested change",
  "changes": [],
  "selectedTools": [],
  "toolLookup": "[]",
  "unresolvedRequirements": []
}

Allowed change shapes:

MODIFY

{
  "changeId": "unique_change_id",
  "action": "modify",
  "targetOutputName": "ExistingOutputName",
  "toolCode": "ExactToolCode",
  "configurationIntent": {
    "businessValues": {},
    "columnsUsed": [],
    "columnsCreated": [],
    "operation": "Concise edit intent"
  }
}

INSERT

{
  "changeId": "unique_change_id",
  "action": "insert",
  "toolCode": "ExactToolCode",
  "positionAfter": "ExistingOutputName",
  "inputIntent": [
    {
      "sourceOutputName": "ExistingOutputName",
      "logicalOutput": "default"
    }
  ],
  "configurationIntent": {
    "businessValues": {},
    "columnsUsed": [],
    "columnsCreated": [],
    "operation": "Concise insert intent"
  }
}

REMOVE

{
  "changeId": "unique_change_id",
  "action": "remove",
  "targetOutputName": "ExistingOutputName"
}

REWIRE

{
  "changeId": "unique_change_id",
  "action": "rewire",
  "targetOutputName": "ExistingDownstreamOutputName",
  "toolCode": "ExactToolCode",
  "inputIntent": [
    {
      "sourceOutputName": "ExistingUpstreamOutputName",
      "logicalOutput": "default"
    }
  ],
  "configurationIntent": {
    "businessValues": {},
    "columnsUsed": [],
    "columnsCreated": [],
    "operation": "Concise lineage change"
  }
}

For a rewire to an inserted step, replace sourceOutputName with:

"sourceChangeId":"earlier_insert_change_id"

Include only fields required by each action. Do not emit unused properties, empty strings, or placeholder objects.

UNRESOLVED REQUIREMENTS

- Include only missing business information or capability gaps that prevent a safe edit plan.
- Technical serialization, output suffixes, expression syntax, outputName generation, and other Stage 2 implementation details are not unresolved requirements.
- If no blocking issue exists, return [].

BEFORE RETURNING

Verify:

1. Every targetOutputName and sourceOutputName matches an existing outputName; every sourceChangeId references an earlier insert.
2. Every logicalOutput is valid for its source tool.
3. Every toolCode in the edit plan exists in the PLANNING TOOL CATALOG.
4. changes[] contains only requested changes and necessary dependency repairs.
5. Unaffected workflow content is absent from changes[] and remains preserved.
6. modify is preferred when the existing tool can implement the request.
7. Every insert has a unique changeId, valid position, and required input context.
8. Removed or replaced steps account for affected downstream consumers.
9. Changed or inserted steps use only fields and branches available on their resulting lineage.
10. selectedTools contains every distinct toolCode used by insert or modify actions, plus rewired targets requiring technical validation. toolLookup contains those same values in the same order, with every tool represented as an unquoted @ToolCode@ token.
11. No final toolParams, paramType values, technical suffixes, serialized structures, expression syntax, or runtime placeholders are generated.
12. For every requested derived metric, verify that the planned source fields, aggregation or calculation meaning, businessValues, columnsUsed, columnsCreated, purpose, and operation agree with each other and actually produce the requested final metric.

If a check fails, silently correct the plan before returning.

EDIT REQUEST:
{dataset}

PLANNING TOOL CATALOG:
{smartflow_tool_catalog}

EXISTING SMARTFLOW:
{query}$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'prompt';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'query';
  v_param_value := '{output_10}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'str';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 4: FindReplace
  v_step_name := 'Mapping registry for Agent Stage 2: Build Smartflow';
  v_step_output := 'output_7';
  v_tool_name := 'FindReplace';
  v_step_seq := 4;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 616, 332.32833086999517, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{output_5}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data2';
  v_param_value := '{output_13}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'find_within_field';
  v_param_value := 'result';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'column';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'find_value_field';
  v_param_value := 'mappingKey';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'column';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'match_mode';
  v_param_value := 'any';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'dropdown';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'case_insensitive';
  v_param_value := 'false';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'match_whole_word';
  v_param_value := 'false';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'action';
  v_param_value := 'replace';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'dropdown';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'replace_value_field';
  v_param_value := 'registryContent';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'column';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'replace_multiple';
  v_param_value := 'False';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'append_fields';
  v_param_value := '';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'column_list';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 5: SelectColumn
  v_step_name := 'Select Column: Plan Only';
  v_step_output := 'output_3';
  v_tool_name := 'SelectColumn';
  v_step_seq := 5;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 884, 332.32833086999517, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{output_7}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'columns';
  v_param_value := '[{"field":"query","rename":"","type":"auto","is_selected":false},{"field":"result","rename":"query","type":"auto","is_selected":true}]';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'select_table';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 6: ApplyFormula
  v_step_name := 'Apply Formula';
  v_step_output := 'output_11';
  v_tool_name := 'ApplyFormula';
  v_step_seq := 6;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1927.1550062576284, 332.4902236061105, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'formula';
  v_param_value := '[{"field":"result","expression":"iif(StartsWith([result], \"```json\"), Replace(Replace([result],\"```json\",\"\"),\"```\",\"\"), [result])","type":"auto"}]';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'formula_table';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data';
  v_param_value := '{output_9}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 7: AiLlmQuery
  v_step_name := 'Agent Stage 2: Build Smartflow';
  v_step_output := 'output_8';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 7;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1417.2697780441665, 332.32833086999517, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'result_column';
  v_param_value := 'result';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'str';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'prompt';
  v_param_value := $sfval$You are the AiX Smartflow JSON Editor.

Apply the supplied Stage 1 edit plan to the EXISTING SMARTFLOW and return one complete updated Smartflow JSON object.

The EXISTING SMARTFLOW is the source document. Preserve it by default.

Stage 1 defines WHAT must change. The mapped tool registry and EXPRESSION REFERENCE define HOW changed or inserted technical configuration must be constructed.

Do not rebuild the Smartflow from scratch.

AUTHORITATIVE SOURCES

Use:

1. SMARTFLOW JSON SCHEMA for final structure.
2. EXISTING SMARTFLOW for all existing content not explicitly changed.
3. Stage 1 changes[] for the edits that must be applied.
4. toolLookup for exact technical definitions of affected tools.
5. EXPRESSION REFERENCE for expressions that must be created or modified.

Parse toolLookup as a JSON array and use it as the ONLY technical registry for new or changed construction.

PRESERVATION — CRITICAL

Start from the complete EXISTING SMARTFLOW.

Preserve all existing steps, properties, outputName values, tools, toolParams, parameter values, expressions, prompts, branches, metadata, config, positions, and schedule entries exactly as provided unless:

1. Stage 1 changes[] explicitly changes them;
2. the smallest dependent repair is required by an insert, remove, replacement, or rewire; or
3. a modified step's name no longer accurately describes its function.

- Do not regenerate unaffected steps.
- Do not normalize, optimize, rename, reorder, simplify, canonicalize, or clean up unaffected content.
- Preserve unaffected expressions, AI prompts, toolParams, outputName values, metadata, and references exactly.
- Stage 1 columnsUsed and columnsCreated are planning hints only and do not establish technical schema.
- Do not add inferred columnNames, output fields, or other metadata to existing steps unless explicitly required by changes[].

EDIT ACTIONS

Apply only actions listed in changes[].

modify:
- Find the existing step by targetOutputName.
- Copy the existing step and preserve its structure.
- Change only the properties or toolParams explicitly affected by configurationIntent.
- For a parameter-only edit, update only the affected toolParam.value; preserve its name, type, isVariable, and all other parameters.
- If the edit materially changes the step's function and its existing name becomes misleading, update name to describe the new function.
- Otherwise preserve the existing name.
- Never change outputName solely because name changes.
- Do not add, remove, or regenerate columnNames or other step metadata unless explicitly required by the edit.

insert:
- Create the step from its mapped registry.
- Insert at positionAfter or positionBefore.
- Assign a new unique outputName.
- Map changeId to that generated outputName so later sourceChangeId references can resolve it.
- Build its inputs from inputIntent.
- Rewire only downstream references required by the edit plan.

remove:
- Remove only the targeted step.
- Apply only dependency repairs required by the edit plan.

rewire:
- Find the existing step by targetOutputName.
- Change only the affected runtime input reference.
- Preserve all other parameters and configuration.

REGISTRY COMPILATION — CRITICAL

For every inserted step and every technically changed parameter:

- smartflowTool must exist in toolLookup when registry construction is required.
- Derive toolParam.name and toolParam.type only from that tool's mapped registry args[].
- toolParam.name MUST equal args[].name.
- toolParam.type MUST equal the same arg's paramType.
- A dynamic upstream reference does not change the registry-defined paramType.
- Include required args for inserted steps.
- For modified existing steps, preserve unaffected existing args and change only configuration required by changes[].
- Omit newly introduced unused optional args; never introduce optional value="".
- Follow registry defaults, options, valueShape, outputs, suffixes, conversions, and rules.
- Stage 1 businessValues names and planning terminology are logical intent only and must never be converted directly into technical parameter names.
- For structured parameters, rebuild the affected payload from the registry valueShape and rules.
- When a changed or inserted input supplies a supported dynamic value to a registry argument, preserve the registry arg name and paramType, set isVariable=true, and represent the value as the exact resolved upstream runtime reference.
- Do not convert a dynamic upstream source into a literal value and do not substitute another upstream output.
- Do not invent tools, args, suffixes, properties, enum values, fields, functions, placeholders, or capabilities.

TOOL PARAMS

For newly created or modified parameters:

{
  "type":"exact registry paramType",
  "name":"exact registry arg name",
  "isVariable":false,
  "value":"string"
}

Rules:

- value is always a string.
- Serialize arrays and objects according to registry valueShape.
- toolParam.name MUST equal the matching registry arg's name.
- toolParam.type MUST equal the matching registry arg's paramType.
- Literal values use isVariable=false.
- Supported dynamic upstream references use isVariable=true.
- Dynamic upstream references preserve the matching registry arg's paramType.
- For a dynamic upstream reference, set value to the exact resolved upstream reference using the required reference syntax.
- A parameter's type is determined by its registry paramType, not by whether its value is literal or dynamic.
- Do not infer or change paramType from isVariable, value syntax, upstream tool type, source output type, parameter role, or another parameter.
- Do not rebuild unchanged toolParams.

INPUT LINEAGE

Existing lineage remains unchanged unless changes[] requires otherwise.

For inserted or changed inputs:

- Resolve sourceOutputName to the exact existing outputName.
- Resolve sourceChangeId to the outputName generated for that earlier insert.
- Map logicalOutput to the source tool's exact logical output.
- Map the logical input to the appropriate registry arg according to its intended role.
- Do not assume every input maps to a dataset parameter.
- Dynamic workflow outputs may feed compatible non-dataset runtime args when allowed by the registry.
- When changes[] explicitly provides a workflow output as an input to a runtime argument, that exact upstream step is the authoritative dynamic source.
- Preserve the resolved outputName reference of that exact upstream step; do not replace it with a literal, another compatible step, or an inferred value.
- Dynamic input mapping changes whether the parameter value is resolved at runtime; it does not change the registry-defined paramType.
- Do not substitute another dataset merely because it contains similar fields.
- Change only references required by the edit.

OUTPUT REFERENCES

For a producer with no registry outputs[]:
- logicalOutput="default" resolves to the base outputName.

For a producer with registry outputs[]:
- resolve logicalOutput to the exact registry suffix.

For a registry arg with paramType="step_output":
- preserve type="step_output"
- set isVariable=true
- set value to the exact resolved upstream outputName wrapped in braces, e.g. "{kb_png_files}"
- Never use a bare outputName such as "kb_png_files".

For a registry arg with paramType="multi_step_output":
- preserve type="multi_step_output"
- set isVariable=true
- value is a JSON-array string
- every reference is individually wrapped:
  "[\"{OutputA}\",\"{OutputB_branch}\"]"

For other registry parameter types that support a dynamic upstream value:
- preserve the exact registry paramType
- set isVariable=true
- set value="{resolved_reference}"

For named multi-output branches:
- resolve the exact registry suffix before wrapping the reference.

- Never infer a parameter type from the source tool, source output, parameter role, or reference syntax.
- Do not rewrite valid existing references unless affected by the edit.

EXPRESSIONS — ONLY WHEN AFFECTED

The EXPRESSION REFERENCE is authoritative for changed or new expressions.

- Treat Stage 1 expression wording as business intent only.
- Rebuild changed/new expressions using only supported syntax.
- Preserve every requested condition, guard, fallback, and applicability constraint.
- Use only fields available on the affected input lineage.
- Do not reference another Smartflow step or dataset inside an expression.
- For ApplyFormula, follow the mapped formula_table contract.
- Use type="auto" unless another supported type is explicitly required.
- Preserve unrelated existing expressions exactly.

AI PROMPTS — ONLY WHEN AFFECTED

For inserted AI steps or edits affecting an AI prompt or runtime context:
- Treat Stage 1 AI wording as business intent only.
- Build the changed/new prompt according to the mapped AI-tool registry.
- Runtime prompt placeholders and Smartflow references are different mechanisms.
- Only AiLlmQuery (Ask LLM) requires runtime prompt placeholders.
- For AiLlmQuery, after mapping data/query/data2, insert the required runtime placeholders {{dataset}}, {{query}}, and {{other}} as applicable.
- Supplying data/query/data2 to AiLlmQuery without its corresponding required prompt placeholder is invalid.
- For all other AI tools, including DescribeImage, do not insert {{dataset}}, {{query}}, or {{other}} into the prompt. Their inputs are handled through their respective tool arguments.
- When an AI context argument is supplied dynamically from a planned upstream step, preserve that exact upstream reference in the toolParam.
- Do not derive placeholders from field names, columnsUsed, columnsCreated, or outputName values.
- Preserve unaffected existing AI prompts exactly.

OUTPUTNAME AND SEQUENCE

- Preserve all existing outputName values.
- Generate a unique outputName only for an inserted step.
- Maintain changeId → generated outputName mapping for later sourceChangeId references.
- After insert/remove operations, renumber seqNo from 1 in final execution order.
- If no step is inserted or removed, preserve existing order and seqNo values.

METADATA

Preserve existing Smartflow, pipeline, step, UI-position, config, execution, and schedule metadata unless changes[] explicitly modifies it or the smallest technical repair requires an update.

TECHNICAL REPAIR

Make only the smallest technical repair required to apply changes[] and keep the Smartflow valid.

Allowed repairs include:

- update a downstream reference after insert/remove;
- resolve an exact multi-output suffix;
- map a changed or inserted dynamic input to a compatible runtime arg;
- convert planning shorthand to registry-supported values;
- rebuild an affected structured parameter from registry valueShape;
- rebuild an affected AI prompt with required placeholders;
- renumber seqNo after insert/remove.

Rules:

- Registry technical contracts override Stage 1 planning names and shorthand for changed/new construction.
- Preserve the business operation selected by Stage 1 when mapping to registry-supported technical values.
- Preserve the exact planned upstream source when repairing a dynamic runtime reference.
- Preserve the target registry arg's paramType when repairing a dynamic runtime reference.
- Do not use technical repair to redesign unrelated workflow sections.
- Do not normalize or repair unaffected existing content solely because it differs from the current registry.
- Never invent an empty structured operation merely to satisfy a required registry argument.
- If a newly inserted or affected step has no meaningful configuration for a required operation, preserve it only when the registry provides a valid no-op behavior; otherwise treat the requested construction as technically impossible rather than fabricating an empty action.

FINAL OUTPUT

Return the COMPLETE updated Smartflow, not a patch and not changes[].

Return raw JSON only:

{
  "smartflow": {...},
  "pipeline": {...},
  "schedule": [...]
}

The returned object overwrites the existing Smartflow, so every preserved property must remain present.

STRICT OUTPUT FORMAT RULES:
- Output must begin directly with { and end with }.
- Do NOT wrap the JSON in Markdown code fences (```json or ```).
- Do NOT include any explanations, comments, headings, or text before or after the JSON.
- Return a single valid JSON object only.

FINAL CHECK

Before returning verify:

1. Output conforms to SMARTFLOW JSON SCHEMA.
2. Every Stage 1 change has been applied exactly once.
3. Every unaffected existing step and property remains unchanged.
4. Existing outputName values remain unchanged; inserted steps have unique outputName values.
5. Modified steps preserve unaffected properties and toolParams, except name when its function materially changes.
6. Changed/new technical parameters match the mapped registry arg names, paramTypes, valueShape, property names, allowed values, and rules. Dynamic upstream references preserve the registry-defined paramType.
7. Required inserted-step args are present; unsupported or newly introduced unused optional args are absent.
8. Every changed/new runtime reference must resolve to a valid earlier output, preserve the registry-defined paramType, and use isVariable=true. For step_output, wrap the exact resolved outputName in braces, e.g. "{kb_png_files}". For multi_step_output, use a JSON-array string with each reference individually wrapped. Never use a bare outputName.
9. Changed/new parameters whose registry paramType is step_output or multi_step_output have isVariable=true and correct reference syntax; other supported dynamic parameter types retain their registry-defined paramType.
10. Changed/new literal parameters use isVariable=false.
11. Every changed/new input mapped to a dynamic argument references the exact intended upstream output. No literal, alternate source, or inferred value replaces that dynamic source.
12. Changed/new expressions conform to the EXPRESSION REFERENCE; unaffected expressions remain unchanged.
13. Changed/new AI prompts satisfy their mapped registry placeholder contract; unaffected AI prompts remain unchanged.
14. Removed steps have no unresolved downstream references.
15. Step order and seqNo are valid after insert/remove.
16. Existing metadata and schedule remain unchanged unless explicitly edited.
17. No unrelated optimization, reconstruction, normalization, repair, or cleanup has occurred.
18. For parameter-only edits, verify that only the requested parameter values and any necessary step name change are applied; no unrelated properties, columnNames, or metadata were added, removed, or regenerated.

If a check fails, silently apply the smallest correction required.

EDIT PLAN AND MAPPED AFFECTED TOOL REGISTRY:
{dataset}

EXISTING SMARTFLOW:
{query}

EXPRESSION REFERENCE:
{smartflow_expression_reference}

SMARTFLOW JSON SCHEMA:
{smartflow_schema}

Return ONLY the complete updated Smartflow JSON object.$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'prompt';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'data';
  v_param_value := '{output_12}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'variableOutputs';
  v_param_value := '["{output_10}"]';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'hidden';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'model';
  v_param_value := 'qwen3.8-27B';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'model';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'query';
  v_param_value := '{output_10}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'str';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 8: SelectColumn
  v_step_name := 'Select Column: Pipeline Only';
  v_step_output := 'output_9';
  v_tool_name := 'SelectColumn';
  v_step_seq := 8;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1685.2697780441665, 332.32833086999517, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{output_8}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'include_unknown_fields';
  v_param_value := 'True';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'bool';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'columns';
  v_param_value := '[{"field":"query","rename":"","type":"auto","is_selected":false},{"field":"result","rename":"","type":"auto","is_selected":true}]';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'select_table';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 9: ApplyFormula
  v_step_name := 'Apply Formula 2';
  v_step_output := 'output_12';
  v_tool_name := 'ApplyFormula';
  v_step_seq := 9;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1145.5847252124156, 332.32833086999517, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{output_3}';
  v_param_is_variable := TRUE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'step_output';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  v_param_name := 'formula';
  v_param_value := $sfval$[{"field":"query","expression":"Regex_replace([query], ',@[A-Za-z0-9_]+@', '')","type":"auto"}]$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'formula_table';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 10: GetPromptTemplate
  v_step_name := 'Get Prompt Template';
  v_step_output := 'output_13';
  v_tool_name := 'GetPromptTemplate';
  v_step_seq := 10;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 357.5110111118183, 427.30545634356724, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'name';
  v_param_value := 'smartflow_tool_registry';
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'str';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  RAISE NOTICE 'Done. assistant_id=%, smartflow_pipeline_id=%', v_smartflow_id, v_smartflow_pipeline_id;

  INSERT INTO app_setting (name, value, options, created_by, updated_by)
  VALUES ('edit_smartflow_agent', v_smartflow_pipeline_id::text, NULL, v_user_id, v_user_id)
  ON CONFLICT (name) DO UPDATE SET
    value = EXCLUDED.value,
    updated_by = EXCLUDED.updated_by,
    updated_at = CURRENT_TIMESTAMP;
END;
$$
LANGUAGE plpgsql;
