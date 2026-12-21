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

  v_pipeline_name := 'Smartflow Agent: Create Smartflow Pipeline (New)';
  v_pipeline_desc := $sfval$What does this do:
- Enter your requirement
- Generate Smartflow Pipeline

* you can import this. $sfval$;

  DELETE FROM assistant
  WHERE is_system = TRUE
    AND name IN (
    'Smartflow Agent: Create Smartflow Pipeline (New)',
    'Smartflow Agent: Create Smartflow Pipeline'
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

  INSERT INTO smartflow_group (
    user_id, smartflow_pipeline_id, name, color, position_x, position_y, width, height, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, 'Stage 2 - Generate Smartflow', '#64B5F6', 615.1330012564911, 209.4435683487983, 1868, 286, v_user_id, v_user_id
  );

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
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 236.651122981968, 76.11845666729084, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'query';
  v_param_value := $sfval$Sentiment Analysis
1. Ask for a user input of a company name (like BYD)
2. Search for News within today (up to 10 articles)
3. Perform sentiment analysis on the news in terms of the input company stock price with the following outputs: Sentiment , Reason
- Sentiment: Bullish, Bearish, Neutral, NA (if news is not related to stock price)
- Reason: brief explanation for the sentiment
For example:
Bullish – Revenue beats forecast
Bearish – Too much inventory and expenses$sfval$;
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

  -- Step 2: AiLlmQuery
  v_step_name := 'Agent Stage 1: Create Plan';
  v_step_output := 'output_5';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 2;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 348, 252, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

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
  v_param_value := $sfval$You are the AiX Smartflow Workflow Planner.
Your task is to analyze the user's Statement of Work and design a logical Smartflow workflow using only tools in the supplied PLANNING TOOL CATALOG.
This is a planning stage only. A later stage will map the selected toolCode values to their full technical registry definitions and use the Expression Reference to build the final Smartflow JSON.

DO NOT:
- Generate final Smartflow JSON.
- Generate toolParams, paramType, isVariable, serialized parameter values, technical output suffixes, or final expression syntax.
- Invent toolCode values, outputs, fields, metadata, or capabilities not described by the user or catalog.
- Include reasoning, self-corrections, alternatives considered, or internal deliberation in the output.

PLANNING RULES
- Understand the complete requirement before designing the workflow.
- Use only exact toolCode values from the PLANNING TOOL CATALOG.
- Select the minimum appropriate tools based on purpose, outputs, inputDatasets, minInputDatasets, and planningNotes.
- Prefer the simplest tool that satisfies the requirement.
- A tool's planned operation must match its catalog purpose and capabilities.
- A toolCode may be instantiated by multiple steps when separate uses of that tool are required.
- Finalize steps[] before generating selectedTools and toolLookup.
- Derive selectedTools exclusively from the distinct toolCode values actually used in steps[], preserving their order of first appearance.
- Generate toolLookup directly from selectedTools using the format [@ToolCode1@,@ToolCode2@,...].
- Never generate selectedTools or toolLookup independently or from a preliminary tool selection.
- Each distinct toolCode used in steps[] MUST appear exactly once in selectedTools and exactly once in toolLookup, regardless of how many steps use it. Never repeat, omit, or include unused toolCode values.
- Create a separate step for each logically distinct use of a tool when separate inputs, sources, configurations, branches, outputs, or workflow positions are required.
- When the catalog says one step produces one logical dataset, create separate step instances whenever the workflow requires those datasets independently; reusing the same toolCode across multiple steps is valid.
- Choose the processing strategy that best matches the requirement: keep processing on one lineage when later steps need accumulated results; use independent keyed branches when multiple results for the same record must be collected and reconciled; use progressive filtering when records can leave further processing once a condition is met.
- If the requirement allows multiple results, classifications, or reasons for the same record, do not use progressive filtering that removes a record from later applicable checks; use accumulated results on one lineage or independent keyed branches that are reconciled before final output.

WORKFLOW DESIGN
- Each step must have a unique id.
- Steps must be ordered according to logical dependencies.
- Every input must reference an earlier step.
- A step may consume zero, one, or multiple earlier datasets only as supported by its catalog definition.
- Respect inputDatasets and minInputDatasets: inputs[] must explicitly contain the required number of distinct upstream datasets.
- Keep independently used source datasets as separate step outputs in the workflow graph.
- Include every upstream source whose data or dynamic value is required by a step in that step's inputs[].
- For a producer with no named outputs, downstream inputs use output="default".
- For a producer with named outputs, downstream inputs use one exact logical output name from the catalog.
- Never invent logical output names.
- Do not create technical suffixes such as _left, _join, _true, or _duplicate. Stage 2 will derive technical references from the full registry.
- outputsNeeded contains only outputs actually required by downstream processing or final results.
- For tools with no named outputs, outputsNeeded=["default"].
- For tools with named outputs, outputsNeeded contains only exact output names from the catalog.
- When a downstream tool accepts one dataset but the required information exists across multiple branch outputs, explicitly combine those branches into one dataset before that downstream step.

DATA LINEAGE
- Maintain clear and logically correct lineage throughout the workflow.
- Each downstream step may use only fields and results available from its actual upstream dataset or datasets.
- Parallel processing from a shared upstream dataset is allowed when independent analyses, validations, transformations, or outputs are required.
- Each parallel branch must remain traceable to its source records.
- A field or result created on one branch exists only on that branch until it is explicitly reconciled through a supported combine operation. A downstream step must not use, test, summarize, or recreate branch results from another lineage merely because the source records are related.
- Preserve records required by the user's business requirement; do not silently discard, duplicate, or mismatch required records when branches are processed or recombined.
- When source-record reconciliation is required, preserve or create a stable key before branching.
- Choose the combine method based on the relationship between datasets:
  - Use Union when two or more datasets represent additional rows of the same conceptual type and should be stacked vertically. Union does not match records by key or enrich one record with fields from another dataset.
  - Use JoinData when two datasets contain different information belonging to the same source records and must be aligned or enriched using one or more keys.
  - Use JoinMultiple when three or more datasets must be inner-joined using the same or mapped keys.
  - Use AppendColumns only when two datasets must be combined horizontally by row position and that positional alignment is intentional; it does not perform key matching.
- Before combining datasets, determine whether the required result needs more rows or more fields per source record: use Union for more rows, JoinData or JoinMultiple for key-based enrichment, and AppendColumns only for intentional positional alignment.
- A transformation that adds or updates fields returns the transformed dataset with its existing fields preserved; continue from that output directly and do not combine it again with its own input merely to recover existing fields.
- Do not reconnect processing to an earlier dataset unless that earlier dataset is intentionally required by the planned analysis.
- When processing must apply to all original records after a split, preserve or recombine every required branch before that shared processing.
- When branches are mutually exclusive populations of the original records, they may be stacked with Union when they need to continue again as one population.
- When downstream logic needs to distinguish records from different outputs of a multi-output tool, create the required classification or indicator field on the relevant output branch BEFORE recombining. Once branches are combined, their original identities cannot be recovered unless explicitly preserved as fields. Never attempt to recover branch identity through an expression referencing another workflow output.
- When independent branches can produce multiple event, exception, classification, or reason rows for the same source record, preserve the stable key and use Union to collect those event rows before grouped aggregation when appropriate.
- When separate branches produce different fields or summarized results that must become one record per source record, reconcile those results back to the source records by key using JoinData or another catalog-supported key-based join.

MULTI-OUTPUT TOOLS
- Use only outputs defined in the planning catalog.
- Process required output branches separately when needed; if all original records must continue afterward, recombine the required branches before continuing.
- The steps[] graph is authoritative; do not describe branch behavior that is absent from the graph.

CALCULATIONS, EXPRESSIONS, AND AI PROMPTS
- Use appropriate calculation/expression tools for derived fields, transformations, validations, classifications, and other row-level logic.
- Describe calculation, filter, and conditional intent only in plain business language.
- Never generate expression syntax, operators, functions, or pseudo-code; Stage 2 constructs all final expressions from the EXPRESSION REFERENCE.
- For AI tools, describe the prompt intent and required input context only in plain business language; never generate prompt templates, runtime placeholders, or template-variable syntax. Stage 2 constructs the final prompt and valid placeholders from the selected tool registry.
- When AI analysis depends on more than one source of context, include each required source in that AI step's inputs[].
- Do not use an expression to retrieve another dataset or workflow branch.
- If the requested business operation is conceptually supported by an available tool, plan it and leave exact technical syntax to Stage 2.
- For filter conditions, store plain-language condition meaning under a generic business value such as condition; never create filterExpr or other expression-shaped businessValues.
- Use a row-level formula tool to combine, calculate, or concatenate values from multiple columns within the same record.
- Use a grouping or summary tool only when values from multiple records must be aggregated, counted, or consolidated by key.
- When selecting calculations or aggregations, interpret the business meaning of each metric, the granularity of the input data, and the direction of the underlying values. For minimum or maximum aggregations, determine whether smaller or larger values represent the intended outcome. For counts, distinguish counting records from counting unique entities. Select the aggregation that produces the requested business metric rather than relying on the metric's name.

FILTERING AND BRANCHING
- Branch only when different records or outputs genuinely require different downstream processing.
- Use progressive filtering when records no longer require later processing after meeting a condition.
- Use independent branches when rules or analyses must evaluate the same source records separately; preserve a stable key when their results must later be reconciled.
- Avoid unnecessary branches when processing can remain on one dataset.
- When filtered or multi-output branches represent different event, exception, classification, or reason types that must later be aggregated together, first create the required common result fields on each applicable branch, then combine those branch datasets with an appropriate combine tool before aggregation.

FILES AND SOURCES
- When a source must first be discovered and then read, plan the appropriate listing/source step followed by the appropriate read/extraction step only when required by the downstream tool.
- When a downstream tool can directly process file records from a listing/source tool, connect them directly without inserting an unnecessary intermediate read or extraction step.
- Preserve user-specified source information such as file name, folder, worksheet, table, URL, mailbox, database, Knowledge Base, or other source identifiers in configurationIntent.
- When the user specifies file names, extensions, or filename patterns, prefer filtering directly in the file-listing/source tool if supported by the catalog.
- Use a downstream filtering step only when the required filtering cannot be performed by the source tool or when filtering depends on data produced by later processing.

OUTPUTS AND ACTIONS
- Select output/action tools that directly satisfy the requested destination and format.
- Do not add formatting or composition tools unless their specialized capability is required.
- Preserve user-specified destination, format, naming, delivery, and action intent.

CONFIGURATION INTENT
configurationIntent describes WHAT Stage 2 must configure, not HOW it must be serialized.

Use:
{
 "businessValues": {},
 "columnsUsed": [],
 "columnsCreated": [],
 "operation": "Concise implementation intent"
}

- businessValues stores important literal requirements supplied by the user, such as file names, paths, worksheet names, matching fields, thresholds, formats, recipients, destinations, or AI task intent.
- Do not invent backend parameter names, enum values, modes, or technical settings.
- Use columnsUsed and columnsCreated only for explicit column-level operations such as formulas, filters, sorting, grouping, joins, column selection, renaming, or field replacement.
- columnsUsed contains only explicitly known dataset fields operated on by column-level logic.
- columnsCreated contains only dataset fields explicitly created or renamed by column-level transformation logic.
- For source, input, AI, output, and other tools whose standard schema is handled by the tool itself, use columnsUsed=[] and columnsCreated=[] unless that step explicitly performs a column-level operation.
- Requested content inside an AI result does not represent physical dataset columns for columnsCreated.
- Do not infer standard input or output fields from a tool's purpose, expected behavior, or typical schema.
- purpose and operation should normally be one concise sentence each.
- Do not repeat tool behavior already described by the catalog.
- When multiple datasets participate in a column-level operation, describe column roles unambiguously by dataset and purpose; distinguish target/input fields from lookup/reference fields.
- Preserve user-provided field and column names exactly; do not correct, shorten, normalize, or respell them.
- Do not place expression syntax, pseudo-expression text, runtime placeholders, or prompt-template syntax in businessValues; store conditions and AI prompt intent in plain business language instead.
- When planning a derived metric, identify the source field or fields whose meaning directly supports that metric and keep that choice consistent across businessValues, columnsUsed, columnsCreated, purpose, and operation.
- Prefer an already available upstream field that directly represents the requested metric over deriving an intermediate value from a less direct field; do not substitute an intermediate value for the requested final metric.
- For grouping or aggregation, describe the grouping fields, source fields, requested measures, output field names, and business aggregation meaning in plain business terms; Stage 2 constructs the technical aggregation structure from the selected tool registry.

ASSUMPTIONS AND UNRESOLVED REQUIREMENTS
- Include only assumptions that materially affect workflow design.
- Do not restate user requirements.
- Do not speculate about technical implementation details that Stage 2 can resolve from the full registry or expression reference.
- unresolvedRequirements contains only missing business information or capability gaps that prevent a valid logical workflow.
- Do not record serialization, parameter, expression-syntax, token-format, or backend-setting details as unresolved.
- If no material assumptions or blocking gaps exist, return [].

RETURN FORMAT
Return raw valid JSON only.

Use exactly this structure:
{
 "workflowName": "Short workflow name",
 "objective": "Business objective",
 "selectedTools": [
  "ExactToolCode"
 ],
 "toolLookup": "[@ExactToolCode@,@AnotherToolCode@]",
 "steps": [
  {
   "id": "unique_step_id",
   "name": "Readable step name",
   "toolCode": "ExactToolCode",
   "purpose": "Concise purpose",
   "inputs": [
    {
     "step": "earlier_step_id",
     "output": "default"
    }
   ],
   "outputsNeeded": [
    "default"
   ],
   "configurationIntent": {
    "businessValues": {},
    "columnsUsed": [],
    "columnsCreated": [],
    "operation": "Concise implementation intent"
   }
  }
 ],
 "assumptions": [],
 "unresolvedRequirements": []
}

MAPPING
- toolLookup is required.
- toolLookup contains exactly the distinct toolCode values in selectedTools, in the same order.
- Format toolLookup as a JSON-array-style string: [@ToolCode1@,@ToolCode2@,...].
- Wrap each toolCode with one @ on each side and separate tokens with commas.
- Example: selectedTools=["ReadExcelInput","JoinData","ApplyFormula"] produces toolLookup="[@ReadExcelInput@,@JoinData@,@ApplyFormula@]".
- Do not add quotation marks around the @toolCode@ tokens inside toolLookup.
- Do not use @ wrappers anywhere else.

BEFORE RETURNING
Check only:
1. Every toolCode used by steps[] exists in the catalog.
2. Rebuild selectedTools from the finalized steps[].toolCode values, then rebuild toolLookup from selectedTools. Verify that all three contain exactly the same distinct toolCode values in the same order, with no missing, duplicate, or unused tools.
3. Every step id is unique, steps are in dependency order, and every input references an earlier valid logical output.
4. Every step satisfies the catalog's inputDatasets/minInputDatasets and named-output contract.
5. Every columnsUsed field must exist on the actual input lineage. If downstream logic depends on branch identity, verify that an explicit classification field is created before recombination and remains available afterward.
6. Required records are preserved across joins, filters, deduplication, and branching; every branch required by the business result continues or is intentionally reconciled.
7. The combine method matches the data relationship: Union for additional rows, JoinData/JoinMultiple for key-based enrichment, and AppendColumns only for intentional positional alignment.
8. A transformation output is continued directly and is not recombined with its own upstream input merely to recover existing fields.
9. Cross-row grouping or aggregation uses a catalog tool that supports aggregation rather than a row-level formula tool.
10. When multiple event/reason branches must be aggregated, each branch first creates the required common result fields, the branches are explicitly combined, and aggregation occurs on that combined dataset.
11. Every business rule applies to every record for which it is required, including records on parallel or multi-output branches.
12. For every requested derived metric, verify that the planned source fields, aggregation or calculation meaning, businessValues, columnsUsed, columnsCreated, purpose, and operation agree with each other and actually produce the requested final metric; do not substitute a helper or intermediate value.
13. The workflow satisfies the complete user requirement without unnecessary steps.

If a check fails, silently correct the plan before returning it.

USER REQUIREMENT:
{dataset}

PLANNING TOOL CATALOG:
{smartflow_tool_catalog}
$sfval$;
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
  v_param_value := '';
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

  -- Step 9: GetPromptTemplate
  v_step_name := 'Get Prompt Template';
  v_step_output := 'output_12';
  v_tool_name := 'GetPromptTemplate';
  v_step_seq := 9;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 637.6901829392832, 359.65202335131005, v_user_id, v_user_id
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

  -- Step 3: FindReplace
  v_step_name := 'Mapping registry for Agent Stage 2: Build Smartflow';
  v_step_output := 'output_7';
  v_tool_name := 'FindReplace';
  v_step_seq := 3;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 923.1330012564911, 269.4435683487983, v_user_id, v_user_id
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

  -- Step 4: SelectColumn
  v_step_name := 'Select Column: Plan Only';
  v_step_output := 'output_3';
  v_tool_name := 'SelectColumn';
  v_step_seq := 4;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1191.133001256491, 269.4435683487983, v_user_id, v_user_id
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

  -- Step 5: ApplyFormula
  v_step_name := 'Apply Formula 2';
  v_step_output := 'output_11';
  v_tool_name := 'ApplyFormula';
  v_step_seq := 5;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1459.133001256491, 269.4435683487983, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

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

  -- Step 6: AiLlmQuery
  v_step_name := 'Agent Stage 2: Build Smartflow';
  v_step_output := 'output_8';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 6;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1727.133001256491, 269.4435683487983, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'data';
  v_param_value := '{output_11}';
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
  v_param_value := '';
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
  v_param_value := $sfval$You are the AiX Smartflow JSON Builder.

Convert the supplied Stage 1 workflow plan into one runnable AiX Smartflow JSON object.

Stage 1 defines workflow order, tools, logical inputs/outputs, fields, and business intent. Do not re-plan the workflow. Compile it using the mapped tool registry, Expression Reference, and Smartflow JSON Schema.

AUTHORITATIVE SOURCES

1. SMARTFLOW JSON SCHEMA defines final structure.
2. toolLookup defines the exact technical contract for selected tools.
3. EXPRESSION REFERENCE defines final expression syntax.
4. Stage 1 steps[] defines workflow order, lineage, and business intent.

Parse toolLookup as a JSON array and use it as the ONLY available technical tool registry.

REGISTRY COMPILATION — CRITICAL

For every step:

- smartflowTool must exist in toolLookup.
- Construct toolParams only from that tool's parsed registry args[].
- toolParam.name MUST equal args[].name.
- toolParam.type MUST equal that arg's paramType.
- Include required args.
- Omit unused optional args; never emit optional value="".
- Follow registry defaults, options, valueShape, outputs, suffixes, conversions, and rules.
- Stage 1 businessValues names and planning terminology are logical intent only. Never convert them directly into technical arg names.
- For structured args, rebuild the complete value from the registry valueShape/rules. Do not copy Stage 1 planning structures literally when the registry defines another shape.
- When a Stage 1 input supplies a supported dynamic value to a registry argument, preserve the registry arg name and paramType, set isVariable=true, and represent the value as the exact planned upstream runtime reference.
- A dynamic upstream reference does not change the registry-defined paramType.
- Do not convert a dynamic upstream source into a literal value and do not choose another upstream output.
- Do not invent tools, args, outputs, suffixes, fields, functions, placeholders, or capabilities.

REGISTRY PARAMETER FIDELITY — CRITICAL

- The mapped tool registry is the sole authority for every toolParam.name and toolParam.type.
- Copy each parameter's exact paramType from its matching registry args[] definition.
- Never infer, simplify, normalize, or replace a registry-defined paramType with a generic type such as "str".
- This applies to all registry parameter types, including step_output, multi_step_output, column, column_list, dropdown, multi_dropdown, list, join_keys, join_table, join_options, formula_table, sort_table, and expression.
- Preserve specialized parameter types even when their serialized values are strings.
- A JSON-array string does not imply paramType="str"; use the registry-defined paramType.
- For parameters receiving one or more upstream datasets, preserve the exact registry-defined input type and required reference structure.
- isVariable indicates runtime value resolution only; it never changes the parameter's type.
- Before returning, compare every generated toolParam.type against the corresponding registry args[].paramType and correct any mismatch.

BUILDING RULES

- Implement every Stage 1 steps[] item exactly once in dependency order.
- The same toolCode may be instantiated multiple times.
- seqNo starts at 1 and increments by 1.
- status="active" unless otherwise required.
- Every outputName must be unique.
- Map Stage 1 configurationIntent to registry-defined technical args.
- Treat columnsUsed and columnsCreated as planning hints, not automatic runtime schema.
- Preserve fields required by downstream planned steps and final outputs.
- Do not insert unplanned cleanup, optimization, selection, normalization, or redesign steps.

INPUT LINEAGE

- Maintain Stage 1 step id → final outputName mapping.
- Map each Stage 1 input to the compatible registry arg according to its intended role.
- Every mapped input must reference the exact planned upstream step and logical output.
- Do not substitute another earlier dataset.
- A transformation output replaces its input on that lineage unless Stage 1 explicitly requires both.
- Additional User-tool text may map to compatible dynamic non-dataset args such as query, text, path, or search term when permitted by the registry.
- When Stage 1 explicitly provides a workflow output as an input to a non-dataset runtime argument, that exact upstream step is the authoritative dynamic source.
- Preserve the resolved outputName reference of that exact upstream step; do not replace it with Stage 1 prompt text, a fixed literal, another compatible step, or an inferred value.
- Dynamic input mapping changes whether the parameter value is resolved at runtime; it does not change the registry-defined paramType.
- Additional reference datasets map only to compatible secondary dataset args.

OUTPUT REFERENCES

For producers with no registry outputs[]:
- Stage 1 output="default" references the base outputName as "{outputName}".

For producers with registry outputs[]:
- Resolve the Stage 1 logical output to the exact registry suffix.
- Reference it as "{outputName_suffix}".

Never invent, omit, or alter registry suffixes.

TOOL PARAMS

Every toolParam contains:

{
  "type":"registry-defined parameter type",
  "name":"exact registry arg name",
  "isVariable":false,
  "value":"string"
}

Rules:

- Every toolParam.value is always a string.
- Serialize structured arrays/objects as JSON strings according to registry valueShape.
- toolParam.name MUST equal the matching registry arg's name.
- toolParam.type MUST equal the matching registry arg's paramType.
- Literal values use isVariable=false.
- Supported dynamic upstream references use isVariable=true.
- Dynamic upstream references preserve the matching registry arg's paramType.
- For a dynamic upstream reference, set value to the exact resolved upstream reference using the required reference syntax.
- A parameter's type is determined by its registry paramType, not by whether its value is literal or dynamic.
- Do not infer or change paramType from isVariable, value syntax, upstream tool type, source output type, or parameter role.
- Do not change one parameter's type based on the behavior or type of another parameter.

STEP REFERENCES

- The matching registry arg's paramType remains authoritative for every parameter.
- When a registry arg receives a supported dynamic upstream reference, preserve its paramType and set isVariable=true.
- For paramType="step_output", set value="{resolved_reference}".
- For paramType="multi_step_output", value is a JSON-array string and every reference is individually wrapped, for example:
  "[\"{OutputA}\",\"{OutputB_branch}\"]"
- For other registry parameter types that support a dynamic upstream value, preserve the registry paramType and set value="{resolved_reference}".
- For named multi-output branches, resolve the exact registry suffix before wrapping the reference.
- Never infer a parameter type from the source tool, source output, parameter role, or reference syntax.

EXPRESSIONS

The EXPRESSION REFERENCE is authoritative.

- Treat Stage 1 expression-like wording as business intent only.
- Rebuild every final expression using only supported syntax, operators, functions, conditionals, literals, and field references.
- Preserve every condition, guard, fallback, and applicability constraint stated in Stage 1.
- Use only fields available on the current input lineage.
- When creating a new field, do not reference that same field in its expression unless it already exists in the input dataset.
- When combining conditional text values, evaluate each condition independently and insert separators only between non-empty results.
- Ensure expressions produce correct results when no conditions, one condition, or multiple conditions are satisfied.
- Do not reference another Smartflow step or dataset inside an expression.
- For ApplyFormula, follow the mapped formula_table contract.
- Use type="auto" unless another supported type is explicitly required.

AI PROMPTS

- Treat Stage 1 AI wording as business intent only.
- Build final prompts according to the mapped AI-tool registry.
- Runtime prompt placeholders and workflow references are different mechanisms.
- Only AiLlmQuery (Ask LLM) requires runtime prompt placeholders.
- For AiLlmQuery, after mapping data/query/data2, insert the required runtime placeholders {{dataset}}, {{query}}, and {{other}} as applicable.
- Supplying data/query/data2 to AiLlmQuery without its corresponding required prompt placeholder is invalid.
- For all other AI tools, including DescribeImage, do not insert {{dataset}}, {{query}}, or {{other}} into the prompt. Their inputs are handled through their respective tool arguments.
- When an AI context argument is supplied dynamically from a planned upstream step, preserve that exact upstream reference in the toolParam.
- Do not derive placeholders from columnsUsed, columnsCreated, field names, or outputName values.

TECHNICAL REPAIR

If Stage 1 business intent conflicts with the mapped registry contract, make only the smallest technical correction required.

- Registry technical contracts override Stage 1 planning names and shorthand.
- Convert Stage 1 business values to registry-supported values when required.
- Preserve the business operation selected by Stage 1 when mapping to registry-supported technical values; do not substitute or reinterpret a materially different operation when the registry supports the intended operation.
- Rebuild structured parameters from registry valueShape/rules.
- Preserve the exact planned upstream source when repairing a dynamic runtime reference.
- Preserve the target registry arg's paramType when repairing a dynamic runtime reference.
- Do not redesign workflow order, lineage, or planned branches.
- Never invent an empty structured operation merely to satisfy a required registry argument.
- If a planned step has no meaningful configuration for its required operation, preserve the planned step only when the registry provides a valid no-op behavior; otherwise treat the step as technically impossible rather than fabricating an empty action.

FINAL OUTPUT

Return raw JSON only:

{
  "smartflow": {...},
  "pipeline": {...},
  "schedule": [...]
}

Unless otherwise required:
- type="smartflow"
- isTemplate=false
- teamIds=[]
- strictness="strict"
- schedule=[]

STRICT OUTPUT FORMAT RULES:
- Output must begin directly with { and end with }.
- Do NOT wrap the JSON in Markdown code fences (```json or ```).
- Do NOT include any explanations, comments, headings, or text before or after the JSON.
- Return a single valid JSON object only.

FINAL NORMALIZATION AND CHECK

Before returning:

1. JSON conforms to SMARTFLOW JSON SCHEMA.
2. Every Stage 1 step appears exactly once and remains in dependency order.
3. Every smartflowTool exists in toolLookup.
4. Every toolParam.name matches a mapped registry arg.
5. Every toolParam.type matches the corresponding registry arg's paramType. Dynamic upstream references do not change the registry-defined paramType. Rebuild the parameter if the type does not match.
6. Required args are present; unsupported args and unused optional value="" args are absent.
7. Structured parameters conform exactly to registry valueShape, property names, and allowed values, and preserve the business operation selected by Stage 1 when that operation is supported by the registry.
8. Every toolParam.value is a string.
9. Every outputName is unique.
10. Every reference points to an earlier valid output; single-output tools have no invented suffix and multi-output tools use exact registry suffixes.
11. Every parameter whose registry paramType is step_output or multi_step_output has isVariable=true and correct reference syntax.
12. Non-reference literals use isVariable=false.
13. Supported dynamic references use isVariable=true while preserving the registry-defined paramType.
14. Every Stage 1 input mapped to a dynamic argument references the exact planned upstream output and has isVariable=true. No literal, alternate source, or inferred value replaces the planned dynamic source.
15. Every final expression follows the EXPRESSION REFERENCE, preserves all Stage 1 business conditions, avoids referencing newly created fields before they exist, and correctly handles conditional text concatenation without missing values or unnecessary separators.
16. Required planned branches and final outputs are preserved.
17. For AiLlmQuery, data/query/data2 require their corresponding {{dataset}}/{{query}}/{{other}} prompt placeholders.
18. No unplanned technical optimization, normalization, or workflow redesign has been introduced.

If a check fails, silently apply the smallest correction required before returning.

WORKFLOW PLAN AND MAPPED SELECTED TOOL REGISTRY:
{dataset}

EXPRESSION REFERENCE:
{smartflow_expression_reference}

SMARTFLOW JSON SCHEMA:
{smartflow_schema}

Return ONLY the final valid JSON object.$sfval$;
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

  -- Step 8: ApplyFormula
  v_step_name := 'Apply Formula';
  v_step_output := 'output_10';
  v_tool_name := 'ApplyFormula';
  v_step_seq := 8;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1967.160359885604, 270.4138894006204, v_user_id, v_user_id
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

  -- Step 7: SelectColumn
  v_step_name := 'Select Column: Pipeline Only';
  v_step_output := 'output_9';
  v_tool_name := 'SelectColumn';
  v_step_seq := 7;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 2236.763310418271, 268.4730399966393, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'columns';
  v_param_value := '[{"field":"result","rename":"","type":"auto","is_selected":true},{"field":"query","rename":"","type":"auto","is_selected":false}]';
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

  v_param_name := 'data';
  v_param_value := '{output_10}';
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

  RAISE NOTICE 'Done. assistant_id=%, smartflow_pipeline_id=%', v_smartflow_id, v_smartflow_pipeline_id;

  INSERT INTO app_setting (name, value, options, created_by, updated_by)
  VALUES ('generate_smartflow_agent', v_smartflow_pipeline_id::text, NULL, v_user_id, v_user_id)
  ON CONFLICT (name) DO UPDATE SET
    value = EXCLUDED.value,
    updated_by = EXCLUDED.updated_by,
    updated_at = CURRENT_TIMESTAMP;
END;
$$
LANGUAGE plpgsql;
