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
    v_user_id, v_smartflow_pipeline_id, 'Stage 2 - Generate Smartflow', '#64B5F6', 1374.4034292640563, 135.6205684540147, 1375.3780507754263, 480.6564616826458, v_user_id, v_user_id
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
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 681.4487398184111, -162.69617087512864, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'query';
  v_param_value := 'I want to create a smartflow that reads outlook and then perform classification';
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

  -- Step 2: CreateJsonInput
  v_step_name := 'Tools Cataglog';
  v_step_output := 'output_4';
  v_tool_name := 'CreateJsonInput';
  v_step_seq := 2;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 732.421696943435, 482.41800348464676, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'json_input';
  v_param_value := $sfval$[
  {
    "toolCode": "AddDatabaseConnection",
    "category": "platform",
    "purpose": "Add a new reusable database connection for downstream database tools."
  },
  {
    "toolCode": "AddRecordID",
    "category": "preparation",
    "purpose": "Add sequential or UUID row identifiers to an existing dataset."
  },
  {
    "toolCode": "AIImageFusion",
    "category": "ai",
    "purpose": "Edit or fuse up to five images from a file list using a text prompt."
  },
  {
    "toolCode": "AiLlmQuery",
    "category": "ai",
    "purpose": "Analyze, summarize, classify, extract, transform, or generate content from dataset rows using an LLM, with optional user input and reference data.",
    "planningNotes": [
      "Use the primary dataset as the first logical input when analyzing dataset rows.",
      "When the analysis depends on dynamic user input, include the User tool output as an additional logical input.",
      "When the analysis depends on a reference dataset, include that reference dataset as an additional logical input.",
      "Stage 2 maps each logical input to the appropriate AiLlmQuery technical argument."
    ]
  },
  {
    "toolCode": "AppendColumns",
    "category": "combine",
    "purpose": "Combine two input tables horizontally by appending columns from one table to another based on row position.",
    "planningNotes": [
      "Requires two input datasets.",
      "Rows are paired by position; no key matching is performed.",
      "Use only when row-position alignment between the two inputs is intentional and reliable.",
      "Never pair a transformation output with the dataset it was derived from; transformation outputs already retain the input fields, so continue directly from the transformation output.",
      "Do not use when records must be matched by a key; use a key-based join instead."
    ],
    "inputDatasets": 2
  },
  {
    "toolCode": "AppendRows",
    "category": "combine",
    "purpose": "Vertically concatenate two tables with the same schema.",
    "planningNotes": [
      "Requires two input datasets.",
      "Use for two tables with the same schema."
    ],
    "inputDatasets": 2
  },
  {
    "toolCode": "ApplyFormula",
    "category": "preparation",
    "purpose": "Create or overwrite columns with row-level expressions while preserving the input rows and existing columns.",
    "planningNotes": [
      "The output is the input dataset with the created or updated columns included; continue downstream from this output without appending or joining it back to its input.",
      "Use for row-level composition when multiple fields already exist on the same record and must be combined into a new field.",
      "Do not use ApplyFormula as a pass-through, preparation, schema-preservation, or no-op step; it must create or overwrite at least one field. If no field transformation is required, continue directly from the existing dataset.",
      "Row-level expressions only; cannot access another dataset or branch."
    ],
    "inputDatasets": 1
  },
  {
    "toolCode": "AskAssistant",
    "category": "ai",
    "purpose": "Retrieve relevant document chunks or dataset records from the Knowledge Base connected to a configured Assistant."
  },
  {
    "toolCode": "Block",
    "category": "developer",
    "purpose": "Stop Smartflow execution at a specific point for testing or debugging."
  },
  {
    "toolCode": "BlockUntilDone",
    "category": "developer",
    "purpose": "Convert Alteryx workflows containing Block Until Done.",
    "planningNotes": [
      "Alteryx compatibility only; not needed for normal Smartflow generation."
    ]
  },
  {
    "toolCode": "CallRestApi",
    "category": "extract",
    "purpose": "One REST endpoint with fixed URL, auth, and body (not per-row URLs)."
  },
  {
    "toolCode": "CleanText",
    "category": "preparation",
    "purpose": "Normalize messy text (spaces, line breaks, invisible characters) without value mapping tables."
  },
  {
    "toolCode": "ComposeDocX",
    "category": "format_compose",
    "purpose": "Generate DOCX reports from structured data using a prepared DOCX template."
  },
  {
    "toolCode": "ComposeExcel",
    "category": "format_compose",
    "purpose": "Generate a designed multi-sheet Excel report from an LLM-generated XLSXSchema; not for normal tabular Excel export.",
    "planningNotes": [
      "Advanced designed Excel report only; normal tabular XLSX export uses Save*."
    ]
  },
  {
    "toolCode": "ComposeHTML",
    "category": "format_compose",
    "purpose": "Generate HTML email bodies, Markdown, or plain-text content from structured data using a prepared template."
  },
  {
    "toolCode": "ComposePPTX",
    "category": "format_compose",
    "purpose": "Generate a complete PowerPoint presentation from a prepared or LLM-generated PPTXSchema; not for simply saving an existing PPTX file.",
    "planningNotes": [
      "Requires prepared/LLM-generated PPTXSchema."
    ]
  },
  {
    "toolCode": "ConvertAYXtoAIX",
    "category": "platform",
    "purpose": "Convert Alteryx workflow files (.yxmd/.yxmc) into AiX Smartflow import JSON for migration.",
    "planningNotes": [
      "Alteryx migration only."
    ]
  },
  {
    "toolCode": "ConvertDocumentToImage",
    "category": "read",
    "purpose": "Convert PDFs or image files into page-level image records for downstream visual AI processing, especially when layout, graphics, forms, or handwriting matter.",
    "planningNotes": [
      "Use before DescribeImage for visually interpreting PDFs page by page."
    ]
  },
  {
    "toolCode": "CreateDropboxConnection",
    "category": "platform",
    "purpose": "Register Dropbox credentials once and reuse connection_id in read/write steps."
  },
  {
    "toolCode": "CreateJsonInput",
    "category": "input",
    "purpose": "Create structured dataset rows from manually provided JSON without an external data source."
  },
  {
    "toolCode": "CreateProject",
    "category": "project",
    "purpose": "Create a new Project with its name, description, storage folder, and storage source.",
    "planningNotes": [
      "Creates a new Project; not for working in an existing Project."
    ]
  },
  {
    "toolCode": "CrossJoin",
    "category": "combine",
    "purpose": "Build all combinations of two datasets (scenario grids, parameter expansion).",
    "inputDatasets": 2,
    "planningNotes": [
      "Requires two input datasets."
    ]
  },
  {
    "toolCode": "CrossTabData",
    "category": "transform",
    "purpose": "Build category columns from distinct header values with aggregations."
  },
  {
    "toolCode": "DescribeImage",
    "category": "ai",
    "purpose": "Analyze, describe, transcribe, or extract information from images using a vision LLM, especially when visual layout or field-value relationships matter.",
    "planningNotes": [
      "Vision analysis/transcription; not the default for straightforward OCR."
    ]
  },
  {
    "toolCode": "Download",
    "category": "extract",
    "purpose": "Fetch a URL per dataset row into DownloadData or a file path."
  },
  {
    "toolCode": "DynamicApplyFormula",
    "category": "developer",
    "purpose": "Apply multiple formula rules stored in a secondary configuration dataset to dynamically create or update fields in the primary dataset.",
    "inputDatasets": 2,
    "planningNotes": [
      "Requires a primary dataset and a secondary formula/configuration dataset."
    ]
  },
  {
    "toolCode": "DynamicRenameColumn",
    "category": "developer",
    "purpose": "Rename columns from a lookup table, CrossTab headers, or first-row headers."
  },
  {
    "toolCode": "DynamicReplace",
    "category": "developer",
    "purpose": "Compose runtime strings or paths from macro/reusable-Smartflow input values; use only for explicitly dynamic template substitution."
  },
  {
    "toolCode": "DynamicSelectColumn",
    "category": "developer",
    "purpose": "Keep or drop columns by name/type pattern when the schema varies."
  },
  {
    "toolCode": "DynamicSelectFromList",
    "category": "developer",
    "purpose": "Project columns named in a second dataset (metadata-driven selection).",
    "inputDatasets": 2,
    "planningNotes": [
      "Requires a primary dataset and a secondary dataset containing the column names to select."
    ]
  },
  {
    "toolCode": "DynamicSQL",
    "category": "developer",
    "purpose": "Run parameterized SQL once per control row and merge result sets."
  },
  {
    "toolCode": "ExtractApiResult",
    "category": "extract",
    "purpose": "Turn one API JSON body into records after CallRestApi."
  },
  {
    "toolCode": "ExtractContent2Text",
    "category": "extract",
    "purpose": "Extract native plain text from digital PDF, DOCX, PPTX, or XLSX on a file list."
  },
  {
    "toolCode": "ExtractWebContent",
    "category": "extract",
    "purpose": "Plain text and metadata from webpage URLs in a dataset."
  },
  {
    "toolCode": "FieldInfo",
    "category": "developer",
    "purpose": "Expose column schema as rows for metadata-driven column picking."
  },
  {
    "toolCode": "FilterData",
    "category": "preparation",
    "purpose": "Split one dataset into matching and non-matching rows for parallel branches.",
    "outputs": [
      {
        "name": "true",
        "meaning": "rows matching filter_expr"
      },
      {
        "name": "false",
        "meaning": "rows not matching filter_expr"
      }
    ],
    "planningNotes": [
      "true=matching rows; false=non-matching rows.",
      "Use Union if separately processed branches must continue together.",
      "true and false are partial populations; preserve or recombine both when later processing must apply to all original records."
    ]
  },
  {
    "toolCode": "FindReplace",
    "category": "preparation",
    "purpose": "Replace text in a target column of the primary dataset using find and replacement values from a secondary lookup dataset.",
    "planningNotes": [
      "Requires two datasets: primary data and lookup data.",
      "Planning roles: targetColumn identifies the primary-data column being searched; lookupFindColumn identifies the lookup column containing values to find; lookupReplaceColumn identifies the lookup column containing replacement values.",
      "Use ReplaceValues instead for hardcoded replacements without a lookup dataset."
    ],
    "inputDatasets": 2
  },
  {
    "toolCode": "FlattenData",
    "category": "transform",
    "purpose": "Flatten nested JSON objects or expand JSON arrays/lists into tabular rows and columns."
  },
  {
    "toolCode": "GenerateImage",
    "category": "ai",
    "purpose": "Generate new images from a text prompt as file_bytes rows."
  },
  {
    "toolCode": "GenerateRows",
    "category": "preparation",
    "purpose": "Expand each input record into multiple rows driven by init/condition/loop expressions."
  },
  {
    "toolCode": "HandleMissingValues",
    "category": "preparation",
    "purpose": "Standardize nulls, blanks, and zeros with declarative fill or conversion rules."
  },
  {
    "toolCode": "ImportSmartflow",
    "category": "platform",
    "purpose": "Import converted AiX Smartflow JSON produced by ConvertAYXtoAIX into the AiX platform.",
    "planningNotes": [
      "Use only after ConvertAYXtoAIX conversion."
    ]
  },
  {
    "toolCode": "InspectPPTXTemplate",
    "category": "format_compose",
    "purpose": "Inspect a custom PPTX template to provide its available layouts and fields for template-aware PPTXSchema generation.",
    "outputs": [
      {
        "name": "templateMapping"
      },
      {
        "name": "layoutCatalog"
      }
    ],
    "planningNotes": [
      "Use only for custom/template-aware PPTX generation."
    ]
  },
  {
    "toolCode": "JoinData",
    "category": "combine",
    "purpose": "Enrich or reconcile two datasets on keys with separate matched and unmatched outputs.",
    "outputs": [
      {
        "name": "join",
        "meaning": "matched records"
      },
      {
        "name": "left",
        "meaning": "unmatched left records"
      },
      {
        "name": "right",
        "meaning": "unmatched right records"
      }
    ],
    "planningNotes": [
      "Requires left and right input datasets.",
      "join=matched; left=unmatched left/primary; right=unmatched right.",
      "Use Union when required branches must continue together.",
      "join, left, and right are partial populations; do not use one branch alone for later processing that must apply to all original records."
    ],
    "inputDatasets": 2
  },
  {
    "toolCode": "JoinMultiple",
    "category": "combine",
    "purpose": "Inner-join three or more tables on the same or mapped keys.",
    "planningNotes": [
      "Requires two or more input datasets.",
      "Inner join only; unmatched records are not returned."
    ],
    "minInputDatasets": 2
  },
  {
    "toolCode": "JSONParse",
    "category": "parse",
    "purpose": "Parse JSON object values from a column into separate top-level fields."
  },
  {
    "toolCode": "ListDropboxFiles",
    "category": "list_source",
    "purpose": "List or search Dropbox files after CreateDropboxConnection."
  },
  {
    "toolCode": "ListInstantMessages",
    "category": "list_source",
    "purpose": "List Teams, LINE, or WhatsApp messages by source and processing status."
  },
  {
    "toolCode": "ListKnowledgeBaseFiles",
    "category": "list_source",
    "purpose": "List or search files stored in a Knowledge Base for downstream processing."
  },
  {
    "toolCode": "ListLocalFiles",
    "category": "list_source",
    "purpose": "Discover files from a configured local or mounted network path before a Read* or extraction step."
  },
  {
    "toolCode": "ListOneDriveFiles",
    "category": "list_source",
    "purpose": "List or search OneDrive files by folder and filename pattern."
  },
  {
    "toolCode": "ListOutlookEmails",
    "category": "list_source",
    "purpose": "List or filter Outlook messages by folder, date range, and read/category flags."
  },
  {
    "toolCode": "ListProjectWorkingFiles",
    "category": "project",
    "purpose": "Retrieve working files applicable to the current Project process for downstream processing.",
    "planningNotes": [
      "Project-integrated Smartflows only."
    ]
  },
  {
    "toolCode": "ListSharePointFiles",
    "category": "list_source",
    "purpose": "List or search SharePoint document library files by folder and pattern."
  },
  {
    "toolCode": "MoveOutlookEmail",
    "category": "output",
    "purpose": "Archive or route emails after ListOutlookEmails using message IDs."
  },
  {
    "toolCode": "MultiFieldFormula",
    "category": "preparation",
    "purpose": "Apply the same transformation to many columns."
  },
  {
    "toolCode": "MultiRowFormula",
    "category": "preparation",
    "purpose": "Create or update values by using and comparing data from previous or next rows.",
    "planningNotes": [
      "Uses previous/next rows; sort first when logic requires a specific row order."
    ]
  },
  {
    "toolCode": "OutputDelimitedFormat",
    "category": "output",
    "purpose": "Convert a dataset into delimited text for use inside the pipeline, such as LLM prompt context or other text-based downstream processing; not for saving a delimited file.",
    "planningNotes": [
      "In-pipeline text formatting; use Save* directly for file export."
    ]
  },
  {
    "toolCode": "OutputJSONFormat",
    "category": "output",
    "purpose": "Convert dataset rows into JSON text for use inside the pipeline, such as LLM prompt context or downstream text processing; not for saving a JSON file.",
    "planningNotes": [
      "In-pipeline JSON formatting; use Save* directly for file export."
    ]
  },
  {
    "toolCode": "OutputMarkdownFormat",
    "category": "output",
    "purpose": "Convert a dataset into a Markdown table for LLM prompt context or other text-based downstream processing.",
    "planningNotes": [
      "In-pipeline Markdown formatting; use Save* directly for file export."
    ]
  },
  {
    "toolCode": "ProcessKnowledgeBaseFiles",
    "category": "platform",
    "purpose": "Process or reprocess Knowledge Base files based on their file status so their content is available for Knowledge Base retrieval.",
    "planningNotes": [
      "Use after SaveFileToKnowledgeBase or SaveOutlookAttachmentToKnowledgeBase when saved files must be processed for Knowledge Base retrieval.",
      "Can process Knowledge Base files identified by connected upstream data.",
      "Use Union to combine saved-file outputs from multiple branches when they must be processed together.",
      "Can also operate without upstream data by selecting a Knowledge Base directly.",
      "When no specific files are selected, processes all files in the Knowledge Base matching the configured statuses.",
      "Default statuses are New and Outdated.",
      "Use standalone mode when a scheduled Smartflow must periodically process applicable Knowledge Base files."
    ]
  },
  {
    "toolCode": "Rank",
    "category": "preparation",
    "purpose": "Rank records by one or more fields, optionally creating independent rankings within groups."
  },
  {
    "toolCode": "ReadDatabase",
    "category": "read",
    "purpose": "Read rows from a configured database table, view, or custom SQL."
  },
  {
    "toolCode": "ReadDocument",
    "category": "read",
    "purpose": "Extract OCR text as Markdown (and optional structured JSON) from PDF, Office, Markdown, or image files. For forms, handwriting, or documents where visual layout and field-value relationships matter, prefer ConvertDocumentToImage → DescribeImage.",
    "planningNotes": [
      "Use for OCR/text extraction; use ConvertDocumentToImage + DescribeImage when visual/layout understanding matters."
    ]
  },
  {
    "toolCode": "ReadDuckDBInput",
    "category": "read",
    "purpose": "Query tables or run SQL against .duckdb/.db files from a file list."
  },
  {
    "toolCode": "ReadExcelInput",
    "category": "read",
    "purpose": "Read an Excel worksheet as one logical dataset.",
    "planningNotes": [
      "Normally use one ReadExcelInput step per worksheet.",
      "Reuse the same upstream file-list step when reading different worksheets from the same workbook.",
      "Only read multiple worksheets in one step when the requirement explicitly indicates they are parts of the same dataset and should be combined, such as monthly sheets with the same structure."
    ]
  },
  {
    "toolCode": "ReadFile",
    "category": "read",
    "purpose": "Download raw file_bytes after a List*Files step for attachments or custom handling."
  },
  {
    "toolCode": "ReadJSONInput",
    "category": "read",
    "purpose": "Load JSON or JSONL from a file list and flatten nested objects into columns."
  },
  {
    "toolCode": "ReadParquetFile",
    "category": "read",
    "purpose": "Read .parquet files from a file list into a merged columnar dataset."
  },
  {
    "toolCode": "ReadSalesforceInput",
    "category": "read",
    "purpose": "Query Salesforce objects with SOQL and return records as a dataset."
  },
  {
    "toolCode": "ReadTextInput",
    "category": "read",
    "purpose": "Load CSV, TSV, or delimited TXT from a file list into merged dataset rows."
  },
  {
    "toolCode": "ReadXmlAYXInput",
    "category": "read",
    "purpose": "Parse Alteryx workflow files (YXMD, YXMC, YXWZ) into SmartFlow graph-ready tool rows."
  },
  {
    "toolCode": "ReadXMLInput",
    "category": "read",
    "purpose": "Parse standard XML from a file list into dataset rows or raw XML text."
  },
  {
    "toolCode": "ReadYXDBInput",
    "category": "read",
    "purpose": "Read Alteryx .yxdb files from a file list into dataset rows."
  },
  {
    "toolCode": "RegEx",
    "category": "parse",
    "purpose": "Extract, test, replace, or tokenize text with a regular expression."
  },
  {
    "toolCode": "RemoveDuplicate",
    "category": "preparation",
    "purpose": "Identify duplicate records by selected key columns, with separate outputs for retained and duplicate records.",
    "outputs": [
      {
        "name": "unique",
        "meaning": "retained records"
      },
      {
        "name": "duplicate",
        "meaning": "duplicate records"
      }
    ],
    "planningNotes": [
      "Duplicate comparison uses the selected key columns as they exist on the input dataset; do not add normalization, trimming, null conversion, or other key transformations unless the user explicitly requires them.",
      "Sort first when the retained record depends on row order.",
      "unique=retained records; duplicate=records identified as duplicates.",
      "unique and duplicate are partial populations; if all original records must continue, process required branch-specific logic then recombine both outputs before continuing."
    ]
  },
  {
    "toolCode": "RemoveEmptyRow",
    "category": "preparation",
    "purpose": "Remove rows that are entirely blank or blank in selected columns."
  },
  {
    "toolCode": "ReplaceValues",
    "category": "preparation",
    "purpose": "Replace or standardize known values with hardcoded values in selected columns without a separate mapping table.",
    "planningNotes": [
      "Use for hardcoded find/replace values, not lookup-driven replacements."
    ]
  },
  {
    "toolCode": "ResetProjectFiles",
    "category": "project",
    "purpose": "Reset Project file records and working files so the Project can be reprocessed from a clean state.",
    "planningNotes": [
      "Destructive Project reset; use only when explicitly required."
    ]
  },
  {
    "toolCode": "RunningTotal",
    "category": "transform",
    "purpose": "Cumulative sum or running min/max over ordered rows within groups."
  },
  {
    "toolCode": "RunSmartflow",
    "category": "developer",
    "purpose": "Invoke an existing reusable Smartflow as a child subflow when its input interface and mappings are known.",
    "planningNotes": [
      "Use only when the existing child Smartflow input interface/mappings are known."
    ]
  },
  {
    "toolCode": "Sample",
    "category": "preparation",
    "purpose": "Take first/last row per group, skip preamble rows, or thin data for preview."
  },
  {
    "toolCode": "SaveFileOutput",
    "category": "output",
    "purpose": "Save datasets or Smartflow output to a configured local or mounted network folder."
  },
  {
    "toolCode": "SaveFileToKnowledgeBase",
    "category": "output",
    "purpose": "Save datasets or Smartflow output as a file in a selected Knowledge Base.",
    "planningNotes": [
      "Use ProcessKnowledgeBaseFiles after saving files when they must be processed for Knowledge Base retrieval."
    ]
  },
  {
    "toolCode": "SaveOutlookAttachment",
    "category": "list_source",
    "purpose": "Save attachments from Outlook emails."
  },
  {
    "toolCode": "SaveOutlookAttachmentToKnowledgeBase",
    "category": "output",
    "purpose": "Save Outlook email attachments to a selected Knowledge Base, including optional inline images and linked OneDrive or SharePoint attachments.",
    "planningNotes": [
      "Requires Outlook email records from an upstream step.",
      "Use ProcessKnowledgeBaseFiles after saving attachments when they must be processed for Knowledge Base retrieval."
    ],
    "inputDatasets": 1
  },
  {
    "toolCode": "SaveToDropbox",
    "category": "output",
    "purpose": "Save datasets or Smartflow output to Dropbox using a registered Dropbox connection."
  },
  {
    "toolCode": "SaveToOneDrive",
    "category": "output",
    "purpose": "Save datasets or Smartflow output to a user's OneDrive folder."
  },
  {
    "toolCode": "SaveToSharePoint",
    "category": "output",
    "purpose": "Save datasets or Smartflow output to a SharePoint document library."
  },
  {
    "toolCode": "SearchNews",
    "category": "list_source",
    "purpose": "News headline dataset without a search API key."
  },
  {
    "toolCode": "SelectColumn",
    "category": "preparation",
    "purpose": "Keep, drop, rename, reorder, or change column types when names are known at design time."
  },
  {
    "toolCode": "SendEmail",
    "category": "output",
    "purpose": "Create Outlook email drafts or send emails using fixed values or values from each input row, with optional HTML body and attachments."
  },
  {
    "toolCode": "SendWhatsappMessage",
    "category": "output",
    "purpose": "Send outbound WhatsApp notifications from workflow data."
  },
  {
    "toolCode": "SerpAPI",
    "category": "list_source",
    "purpose": "Google or Bing web search results as a dataset."
  },
  {
    "toolCode": "SortData",
    "category": "preparation",
    "purpose": "Order rows before MultiRowFormula, RunningTotal, or reporting steps."
  },
  {
    "toolCode": "SummarizeData",
    "category": "transform",
    "purpose": "Group or summarize multiple rows using aggregations such as maximum, minimum, count, sum, first, last, median, mean/average, concatenation, null counts, distinct counts, and mode.",
    "planningNotes": [
      "Use when multiple input rows must be reduced into summary rows, optionally grouped by key.",
      "Use group_by when one summary row is required per key; omit it for a whole-dataset summary.",
      "Supported summary meanings include Maximum, Minimum, Count, Sum, First, Last, Median, Mean, Concat, Average, Count Non Null, Count Distinct, Count Distinct Non Null, Count Null, and Mode.",
      "Choose the aggregation meaning that matches the requested business metric: Count counts records, Count Distinct counts unique values, Count Distinct Non Null counts unique non-null values, and Count Non Null counts populated values.",
      "Text concatenation combines values from the same field across multiple rows within a group.",
      "Supports multiple summary measures in one step using different source fields and output names.",
      "Do not use to combine values from several columns already present on the same row; use a row-level formula tool instead."
    ]
  },
  {
    "toolCode": "SyncProjectInputFile",
    "category": "project",
    "purpose": "Synchronize files from a Project's configured Input / Submission folder into Project working files for subsequent processing.",
    "planningNotes": [
      "Project-integrated Smartflows only."
    ]
  },
  {
    "toolCode": "TagOutlookCategory",
    "category": "output",
    "purpose": "Tag Outlook messages using values from dataset columns (optionally with column_tag prefix)."
  },
  {
    "toolCode": "TextToColumn",
    "category": "parse",
    "purpose": "Split one delimited text field into several columns on each row."
  },
  {
    "toolCode": "TextToRow",
    "category": "parse",
    "purpose": "Explode a delimited list in one column into one row per value."
  },
  {
    "toolCode": "TransposeData",
    "category": "transform",
    "purpose": "Convert wide measure columns to long name/value rows."
  },
  {
    "toolCode": "Union",
    "category": "combine",
    "purpose": "Stack two or more datasets vertically with columns aligned by name or position.",
    "planningNotes": [
      "Stacks two or more datasets; align by name or position."
    ]
  },
  {
    "toolCode": "UpdateInstantMessage",
    "category": "output",
    "purpose": "Write back classification or status on instant messages from ListInstantMessages."
  },
  {
    "toolCode": "UpdateProjectFiles",
    "category": "project",
    "purpose": "Write processing results and status back to Project file records after Project file processing.",
    "planningNotes": [
      "Project-integrated Smartflows only."
    ]
  },
  {
    "toolCode": "UserData",
    "category": "input",
    "purpose": "Receive or define a complete dataset as an input interface for a reusable Smartflow (macro/subflow)."
  },
  {
    "toolCode": "UserDataColumn",
    "category": "input",
    "purpose": "Receive or define a single selected column as an input interface for a reusable Smartflow (macro/subflow)."
  },
  {
    "toolCode": "UserList",
    "category": "input",
    "purpose": "User-provided list turned into one row per element (JSON array in query_list)."
  },
  {
    "toolCode": "UserProject",
    "category": "project",
    "purpose": "Provide Project and process context at the beginning of a Project-integrated Smartflow.",
    "planningNotes": [
      "Project-integrated Smartflows only."
    ]
  },
  {
    "toolCode": "UserQuery",
    "category": "input",
    "purpose": "Capture dynamic free-text user input for downstream AI, search, or query-driven tools."
  },
  {
    "toolCode": "UserTable",
    "category": "input",
    "purpose": "Create a small structured dataset manually for mapping, lookup, category, or reference data; or define the expected tabular input structure for a reusable Smartflow (macro/subflow)."
  },
  {
    "toolCode": "WriteDatabase",
    "category": "output",
    "purpose": "Write, replace, create, or update dataset records in a configured database table."
  }
]$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'json_input';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 3: AiLlmQuery
  v_step_name := 'Agent Stage 1: Create Plan';
  v_step_output := 'output_5';
  v_tool_name := 'AiLlmQuery';
  v_step_seq := 3;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1074.7070005480182, 203.79501955512734, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'model';
  v_param_value := 'qwen3.7-plus';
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

  v_param_name := 'data2';
  v_param_value := '{output_4}';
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
- selectedTools is the distinct set of toolCode values used by the workflow.
- A toolCode may be instantiated by multiple steps when separate uses of that tool are required.
- Include each distinct toolCode only once in selectedTools and toolLookup, regardless of how many steps use it.
- toolLookup must use the mapping format [@ToolCode1@,@ToolCode2@,...] so the mapping stage can replace each token with its full registry JSON.
- Create a separate step for each logically distinct use of a tool when separate inputs, sources, configurations, branches, outputs, or workflow positions are required.
- When the catalog says one step produces one logical dataset, create separate step instances whenever the workflow requires those datasets independently; reusing the same toolCode across multiple steps is valid.
- Do not include unused toolCode values.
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
- Use a grouping or summary tool, not a row-level formula tool, when values from multiple rows must be grouped, aggregated, counted, or consolidated into one row per key.
- When selecting calculations or aggregations, interpret the business meaning of each metric, the granularity of the input data, and the direction of the underlying values. For minimum or maximum aggregations, determine whether smaller or larger values represent the intended outcome. For counts, distinguish counting records from counting unique entities. Select the aggregation that produces the requested business metric rather than relying on the metric's name.

FILTERING AND BRANCHING
- Branch only when different records or outputs genuinely require different downstream processing.
- Use progressive filtering when records no longer require later processing after meeting a condition.
- Use independent branches when rules or analyses must evaluate the same source records separately; preserve a stable key when their results must later be reconciled.
- Avoid unnecessary branches when processing can remain on one dataset.
- When filtered or multi-output branches represent different event, exception, classification, or reason types that must later be aggregated together, first create the required common result fields on each applicable branch, then combine those branch datasets with an appropriate combine tool before aggregation.

FILES AND SOURCES
- When a source must first be discovered and then read, plan the appropriate listing/source step followed by the appropriate read/extraction step.
- Preserve user-specified source information such as file name, folder, worksheet, table, URL, mailbox, database, Knowledge Base, or other source identifiers in configurationIntent.
- Keep file-list source steps unfiltered by filename unless the requirement specifically requests List-level filtering; when supported, let downstream Read/extraction steps select their required files.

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
2. selectedTools equals the distinct toolCode values used by steps[], and toolLookup contains exactly those values once in the same order.
3. Every step id is unique, steps are in dependency order, and every input references an earlier valid logical output.
4. Every step satisfies the catalog's inputDatasets/minInputDatasets and named-output contract.
5. Every columnsUsed field exists on that step's actual lineage, and branch-created results are not used outside their branch before explicit reconciliation.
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
{other}$sfval$;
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

  -- Step 4: CreateJsonInput
  v_step_name := 'Tools Registry';
  v_step_output := 'output_6';
  v_tool_name := 'CreateJsonInput';
  v_step_seq := 4;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1407.54586502552, 414.45252701906367, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

  v_param_name := 'json_input';
  v_param_value := $sfval$[
  {
    "mappingKey": "@AddDatabaseConnection@",
    "registryContent": "{\"toolCode\":\"AddDatabaseConnection\",\"category\":\"platform\",\"args\":[{\"name\":\"id\",\"paramType\":\"str\",\"required\":false},{\"name\":\"name\",\"paramType\":\"str\",\"required\":true},{\"name\":\"description\",\"paramType\":\"str\",\"required\":false},{\"name\":\"type\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"postgresql\",\"options\":[\"mysql\",\"postgresql\",\"mssql\",\"oracle\",\"snowflake\",\"redshift\",\"databricks\"]},{\"name\":\"host\",\"paramType\":\"str\",\"required\":false},{\"name\":\"port\",\"paramType\":\"int\",\"required\":false},{\"name\":\"database_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"table_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"username\",\"paramType\":\"str\",\"required\":false},{\"name\":\"password\",\"paramType\":\"str\",\"required\":false},{\"name\":\"project\",\"paramType\":\"str\",\"required\":false},{\"name\":\"endpoint\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Add a new reusable database connection for downstream database tools.\"],\"rules\":[\"name and type are required; additional connection fields depend on the selected database type.\",\"Missing id generates a database_id automatically.\",\"Existing id is idempotent: duplicate=true, created=false.\",\"Returned database_id is used by downstream database tools.\",\"Never expose passwords, access keys, or other secrets in user-facing output.\"]}"
  },
  {
    "mappingKey": "@AddRecordID@",
    "registryContent": "{\"toolCode\":\"AddRecordID\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"new_column_name\",\"paramType\":\"str\",\"required\":true,\"default\":\"id\"},{\"name\":\"starting_value\",\"paramType\":\"int\",\"required\":false,\"default\":1},{\"name\":\"column_position\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"first\",\"options\":[\"first\",\"last\"]},{\"name\":\"id_type\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"sequence\",\"options\":[\"sequence\",\"uuid\"]},{\"name\":\"partition_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"order_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"sort_output\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Add sequential or UUID row identifiers to an existing dataset.\"],\"rules\":[\"id_type sequence assigns ordered IDs; uuid assigns unique IDs per row.\",\"partition_by and order_by restart or order sequence within groups; sort_output reorders rows before assigning sequence IDs.\"]}"
  },
  {
    "mappingKey": "@AIImageFusion@",
    "registryContent": "{\"toolCode\":\"AIImageFusion\",\"category\":\"ai\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"default\":[\".png\",\".jpg\",\".jpeg\",\".bmp\",\".tif\",\".tiff\",\".webp\"],\"options\":[\".png\",\".jpg\",\".jpeg\",\".bmp\",\".tif\",\".tiff\",\".webp\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false,\"default\":5},{\"name\":\"prompt\",\"paramType\":\"prompt\",\"required\":true,\"valueShape\":\"Prompt template string\"},{\"name\":\"negative_prompt\",\"paramType\":\"str\",\"required\":false,\"default\":\"text, words, letters, numbers, captions, labels, logos, watermark, subtitles, typography, characters\"},{\"name\":\"model\",\"paramType\":\"image_model\",\"required\":false,\"default\":\"qwen-image-edit-plus\"},{\"name\":\"size\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"1024*1024\",\"options\":[\"1024*1024\",\"1328*1328\",\"1664*928\",\"1472*1140\",\"1140*1472\",\"928*1664\"]},{\"name\":\"no_of_image\",\"paramType\":\"int\",\"required\":false,\"default\":1},{\"name\":\"filename_out\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"png\",\"options\":[\"png\",\"jpg\",\"webp\"]}],\"useWhen\":[\"Edit or fuse up to five images from a file list using a text prompt.\"],\"rules\":[\"Input must be a file-list dataset from a listing tool.\",\"Uses up to five matched image rows as fusion inputs.\",\"Does not save files itself — returns file_bytes rows for SaveFileOutput / SaveToOneDrive / SaveToSharePoint / SaveToDropbox.\",\"prompt is required.\",\"filename_out is optional; when omitted a timestamped fusion_image_*.png name is generated.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@AiLlmQuery@",
    "registryContent": "{\"toolCode\":\"AiLlmQuery\",\"category\":\"ai\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"prompt\",\"paramType\":\"prompt\",\"required\":true,\"valueShape\":\"Prompt template string\"},{\"name\":\"model\",\"paramType\":\"model\",\"required\":false},{\"name\":\"query\",\"paramType\":\"str\",\"required\":false},{\"name\":\"result_column\",\"paramType\":\"str\",\"required\":false,\"default\":\"result\"},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"variableOutputs\",\"paramType\":\"hidden\",\"required\":false,\"valueShape\":\"JSON string array of upstream variable output references\"}],\"useWhen\":[\"Analyze, summarize, classify, extract, transform, or generate content from dataset rows using an LLM, with optional dynamic user input and reference data.\"],\"rules\":[\"Input mapping: primary dataset to data; dynamic text from a User tool to query; additional reference dataset to data2.\",\"data and data2 use paramType=step_output and must reference compatible upstream dataset outputs.\",\"query always uses paramType=str.\",\"For a literal query, set isVariable=false and use the literal text as value.\",\"When query is supplied dynamically by an upstream UserQuery or another compatible workflow output, keep paramType=str, set isVariable=true, and set value to the exact upstream output reference, such as {UserQueryOutput}.\",\"A dynamic query reference does not change query to paramType=step_output.\",\"When query references an upstream User-tool output, include variableOutputs with that exact output reference.\",\"variableOutputs uses paramType=hidden, isVariable=false, and a JSON-array string value, for example [\\\"{UserQueryOutput}\\\"].\",\"If multiple User-tool outputs are referenced, include each unique reference once in variableOutputs.\",\"Omit variableOutputs when no User-tool variable connection is required.\",\"Do not include ordinary dataset references from data or data2 in variableOutputs.\",\"Build prompt in this order with blank lines between sections: Task, Rules or constraints, Output requirements, Runtime context.\",\"Runtime context MUST be the final prompt section. When data is set, include a separate line containing exactly Data: {dataset}. When query is set, include a separate line containing exactly Query: {query}. When data2 is set, include a separate line containing exactly Reference data: {other}.\",\"The only valid prompt placeholders are the exact tokens {dataset}, {query}, and {other}; never invent, rename, qualify, derive, or replace them with field names or workflow output references.\",\"Supplying data, query, or data2 as a tool parameter does not expose its content to the AI model unless the corresponding placeholder is also present in prompt.\",\"Treat Stage 1 prompt wording, columnsUsed, and columnsCreated as business intent only; do not turn them into placeholders, field references, or inferred schema.\",\"Preserve requested response fields, allowed values, fallback behavior, length constraints, and output format explicitly in the Output requirements section.\",\"When multiple named structured values are required and no conflicting format is specified, prefer valid JSON with the requested field names and instruct the model to return only valid JSON without Markdown fences or additional commentary.\",\"Processes each data row separately and adds result_column; use different result_column names when chaining AiLlmQuery steps.\"]}"
  },
  {
    "mappingKey": "@AppendColumns@",
    "registryContent": "{\"toolCode\":\"AppendColumns\",\"category\":\"combine\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Widen rows by appending columns when row order already aligns.\"],\"rules\":[\"definitions empty; pairs rows by position (row 1 with row 1); both inputs must have the same row count.\",\"No key matching — duplicate names from data2 are renamed automatically.\"]}"
  },
  {
    "mappingKey": "@AppendRows@",
    "registryContent": "{\"toolCode\":\"AppendRows\",\"category\":\"combine\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Vertically concatenate two tables with the same schema.\"],\"rules\":[\"definitions empty; stacks data2 rows below data with identical column names and order.\",\"Primary dataset must be non-empty when secondary has rows.\"]}"
  },
  {
    "mappingKey": "@ApplyFormula@",
    "registryContent": "{\"toolCode\":\"ApplyFormula\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"formula\",\"paramType\":\"formula_table\",\"required\":true,\"valueShape\":\"JSON string, e.g. \\\"[{{\\\\\\\"field\\\\\\\":\\\\\\\"x\\\\\\\",\\\\\\\"expression\\\\\\\":\\\\\\\"\\\\\\\\\\\\\\\"value\\\\\\\\\\\\\\\"\\\\\\\",\\\\\\\"type\\\\\\\":\\\\\\\"auto\\\\\\\"}}]\\\"\"}],\"useWhen\":[\"Create or overwrite columns with row-level expressions on one dataset.\"],\"rules\":[\"data is optional; without upstream rows, formulas evaluate once and emit a single output record.\",\"Same field name overwrites; status disabled skips a rule.\",\"One identical expression across many columns — use MultiFieldFormula; prior/next row references — use MultiRowFormula; rules driven by a lookup table — use DynamicApplyFormula.\",\"Reference exact column headers from prior step; no alias inference.\",\"Supports multiple formulas executed in order; later formulas can reference fields created or updated by earlier formulas.\",\"Expressions can reference only columns available in the current input dataset; they cannot invoke Smartflow tools or access another step or output branch.\",\"To use values from another dataset or branch, combine the datasets with the appropriate Smartflow tool first, then reference the resulting columns.\",\"formula[] JSON requires field, expression, and type; use type=auto by default, and use a specific type only when explicitly required and supported; expression syntax and literal quoting must follow the EXPRESSION REFERENCE.\"]}"
  },
  {
    "mappingKey": "@AskAssistant@",
    "registryContent": "{\"toolCode\":\"AskAssistant\",\"category\":\"ai\",\"args\":[{\"name\":\"assistant_id\",\"paramType\":\"assistant_id\",\"required\":true},{\"name\":\"model\",\"paramType\":\"model\",\"required\":true},{\"name\":\"query\",\"paramType\":\"str\",\"required\":true},{\"name\":\"variableOutputs\",\"paramType\":\"hidden\",\"required\":false,\"valueShape\":\"JSON string array of upstream variable output references\"}],\"useWhen\":[\"Retrieve relevant document chunks or dataset records from the Knowledge Base connected to a configured Assistant.\"],\"rules\":[\"assistant_id, model, and query are required.\",\"query must come from a preceding User tool such as UserQuery or UserDataColumn.\",\"When query is supplied dynamically by an upstream UserQuery or UserDataColumn, keep paramType=str, set isVariable=true, and set value to the exact upstream output reference, such as {UserQueryOutput}.\",\"A dynamic query reference does not change query to paramType=step_output.\",\"When query references an upstream User-tool output, include variableOutputs with that exact output reference.\",\"variableOutputs uses paramType=hidden, isVariable=false, and a JSON-array string value, for example [\\\"{UserQueryOutput}\\\"].\",\"If multiple User-tool outputs are referenced, include each unique reference once in variableOutputs.\",\"Omit variableOutputs when no User-tool variable connection is required.\",\"For a Document Knowledge Base, returns relevant document chunks ranked against the query.\",\"For a Dataset Knowledge Base, the model generates a data query and returns the retrieved records in JSON format.\",\"Output is retrieved Knowledge Base content, not necessarily a user-presentable answer; use AiLlmQuery afterward when interpretation, summarization, explanation, comparison, or presentation is required.\"]}"
  },
  {
    "mappingKey": "@Block@",
    "registryContent": "{\"toolCode\":\"Block\",\"category\":\"developer\",\"args\":[],\"useWhen\":[\"Stop Smartflow execution at a specific point for testing or debugging.\"],\"rules\":[\"Stops execution when reached; all subsequent steps are not executed.\",\"Returns no data output.\"]}"
  },
  {
    "mappingKey": "@BlockUntilDone@",
    "registryContent": "{\"toolCode\":\"BlockUntilDone\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Convert Alteryx workflows containing Block Until Done.\"],\"rules\":[\"This tool does not modify data.\",\"The output dataset is the same as the input dataset.\",\"In Smartflow, execution is already sequential, so this tool acts as a pass-through compatibility tool.\",\"For Alteryx conversion, output anchor ordering should be handled by workflow dependency resolution.\"]}"
  },
  {
    "mappingKey": "@CallRestApi@",
    "registryContent": "{\"toolCode\":\"CallRestApi\",\"category\":\"extract\",\"args\":[{\"name\":\"endpoint_url\",\"paramType\":\"str\",\"required\":true},{\"name\":\"method\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"GET\",\"options\":[\"GET\",\"POST\",\"PUT\",\"PATCH\",\"DELETE\"]},{\"name\":\"auth_type\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"bearer\",\"options\":[\"none\",\"bearer\",\"basic\",\"api_key\"]},{\"name\":\"auth_token\",\"paramType\":\"str\",\"required\":false},{\"name\":\"username\",\"paramType\":\"str\",\"required\":false},{\"name\":\"password\",\"paramType\":\"str\",\"required\":false},{\"name\":\"api_key\",\"paramType\":\"str\",\"required\":false},{\"name\":\"api_key_header\",\"paramType\":\"str\",\"required\":false,\"default\":\"x-api-key\"},{\"name\":\"headers\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"query_params\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"payload\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"timeout\",\"paramType\":\"int\",\"required\":false,\"default\":60},{\"name\":\"verify_ssl\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"One REST endpoint with fixed URL, auth, and body (not per-row URLs).\"],\"rules\":[\"Single HTTP call to endpoint_url; pair with ExtractApiResult to pull nested JSON into rows.\",\"auth_type none|bearer|basic|api_key drives which credential fields apply; payload for POST/PUT/PATCH bodies.\",\"Returns status, success flag, and parsed response body for downstream extraction or JSONParse.\"]}"
  },
  {
    "mappingKey": "@CleanText@",
    "registryContent": "{\"toolCode\":\"CleanText\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"columns\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"trim\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"normalize_whitespace\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"remove_line_breaks\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"remove_tabs\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"remove_invisible\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"remove_punctuation\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"remove_special_chars\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Normalize messy text (spaces, line breaks, invisible characters) without value mapping tables.\"],\"rules\":[\"Empty definitions clean all string columns; otherwise only listed columns.\",\"Toggle trim, whitespace normalization, invisible-character removal, and optional punctuation stripping per definition block.\"]}"
  },
  {
    "mappingKey": "@ComposeDocX@",
    "registryContent": "{\"toolCode\":\"ComposeDocX\",\"category\":\"format_compose\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"template_input\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"group_by\",\"paramType\":\"column\",\"required\":false}],\"useWhen\":[\"Generate DOCX reports from structured data using a prepared DOCX template.\"],\"rules\":[\"template_input must provide a DOCX template from a file-listing tool.\",\"Template placeholders include [field], [table:field], [table:field:Col1,Col2], [image:field], [current_date], and [current_datetime].\",\"Dataset field names used in placeholders must exactly match input column names.\",\"group_by generates one DOCX per group; when omitted, one DOCX is generated per input row.\",\"Returns file_bytes with output_format=docx for downstream Save* tools.\"]}"
  },
  {
    "mappingKey": "@ComposeExcel@",
    "registryContent": "{\"toolCode\":\"ComposeExcel\",\"category\":\"format_compose\",\"args\":[{\"name\":\"data\",\"paramType\":\"multi_step_output\",\"required\":false},{\"name\":\"xlsxschema\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data_sheet_names\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"}],\"useWhen\":[\"Generate a designed multi-sheet Excel report from an LLM-generated XLSXSchema; not for normal tabular Excel export.\"],\"rules\":[\"xlsxschema is required and defines the workbook structure, sheets, tables, charts, and layout.\",\"Generate xlsxschema with AiLlmQuery before ComposeExcel.\",\"Use SaveFileOutput, SaveToOneDrive, or SaveToSharePoint with output_format=xlsx instead when only exporting a regular tabular dataset to Excel.\",\"Optional data supplies pipeline datasets used by the workbook schema; data_sheet_names can name appended dataset sheets.\",\"When dataBindings is defined in xlsxschema, automatic appending of data sheets is skipped.\",\"Returns file_bytes in xlsx format for downstream Save* tools.\"]}"
  },
  {
    "mappingKey": "@ComposeHTML@",
    "registryContent": "{\"toolCode\":\"ComposeHTML\",\"category\":\"format_compose\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"template_input\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"group_by\",\"paramType\":\"column\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"html\",\"options\":[\"html\",\"txt\",\"md\"]},{\"name\":\"encoding\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"Auto\",\"options\":[\"Auto\",\"UTF-8\",\"ANSI\",\"Unicode\",\"Latin-1\",\"ASCII\",\"GBK\",\"GB2312\",\"Big5\",\"UTF-8 with BOM\"]}],\"useWhen\":[\"Generate HTML email bodies, Markdown, or plain-text content from structured data using a prepared template.\"],\"rules\":[\"template_input must come from a file-listing tool; output_format=html requires a DOCX template, while md or txt requires a compatible text-file template.\",\"Template placeholders include [field], [table:field], [table:field:Col1,Col2], [image:field], [current_date], and [current_datetime].\",\"Dataset field names used in placeholders must exactly match input column names.\",\"group_by generates one output per group; when omitted, one output is generated per input row.\",\"The generated content is available as text in output and as file_bytes for downstream processing.\",\"For HTML email bodies, pass output directly to SendEmail.\"]}"
  },
  {
    "mappingKey": "@ComposePPTX@",
    "registryContent": "{\"toolCode\":\"ComposePPTX\",\"category\":\"format_compose\",\"args\":[{\"name\":\"data\",\"paramType\":\"multi_step_output\",\"required\":false},{\"name\":\"pptxschema\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"template_input\",\"paramType\":\"step_output\",\"required\":false}],\"useWhen\":[\"Generate a complete PowerPoint presentation from a prepared or LLM-generated PPTXSchema; not for simply saving an existing PPTX file.\"],\"rules\":[\"pptxschema is required and must contain a valid slides[] presentation structure.\",\"Generate pptxschema with AiLlmQuery before ComposePPTX; ComposePPTX does not analyze source content or decide the slide structure.\",\"For a custom PPTX template, use InspectPPTXTemplate first, pass layoutCatalog to AiLlmQuery data2 as {{other}}, and pass the same template to template_input.\",\"Without a custom template, omit template_input and use standard presentation layouts.\",\"Optional data supplies pipeline datasets referenced by pptxschema dataBindings; otherwise include chart and content data directly in pptxschema.\",\"Returns presentation file_bytes for downstream SaveFileOutput, SaveToOneDrive, SaveToSharePoint, or SaveToDropbox.\"]}"
  },
  {
    "mappingKey": "@ConvertAYXtoAIX@",
    "registryContent": "{\"toolCode\":\"ConvertAYXtoAIX\",\"category\":\"platform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"folder\",\"paramType\":\"str\",\"required\":true},{\"name\":\"user_id\",\"paramType\":\"str\",\"required\":false},{\"name\":\"source\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"local_network\",\"options\":[\"local_network\",\"onedrive\"]},{\"name\":\"batch_ref\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Convert Alteryx workflow files (.yxmd/.yxmc) into AiX Smartflow import JSON for migration.\"],\"rules\":[\"data must contain parsed Alteryx workflow records from ReadXmlAYXInput.\",\"source determines whether converted Smartflow import JSON is saved to local_network or OneDrive.\",\"folder specifies the output location for converted files.\",\"batch_ref is shared across the conversion batch; when omitted, a random 5-character reference is generated.\",\"batch_ref is prefixed to converted Smartflow and pipeline names.\",\"Pass successfully converted results to ImportSmartflow when the converted Smartflows should be created in AiX.\"]}"
  },
  {
    "mappingKey": "@ConvertDocumentToImage@",
    "registryContent": "{\"toolCode\":\"ConvertDocumentToImage\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"options\":[\".pdf\",\".png\",\".jpg\",\".jpeg\"]},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Convert PDFs or image files into page-level image records for downstream visual AI processing, especially when layout, graphics, forms, or handwriting matter.\"],\"rules\":[\"data requires prior ListLocalFiles, ListSharePointFiles, ListOneDriveFiles, or ListKnowledgeBaseFiles; not valid as step 1.\",\"filename optionally filters files by basename using an exact name or wildcard pattern (* and ?).\",\"Each PDF page is converted to a separate PNG image record; image inputs are returned as image records for downstream processing.\",\"Generated image records include source_filename and page_index for identifying the original file and page.\",\"Generated image content is returned in file_bytes and can be passed to DescribeImage.\",\"For computer-generated PDFs where only text extraction is required, use ReadDocument instead.\"]}"
  },
  {
    "mappingKey": "@CreateDropboxConnection@",
    "registryContent": "{\"toolCode\":\"CreateDropboxConnection\",\"category\":\"platform\",\"args\":[{\"name\":\"id\",\"paramType\":\"str\",\"required\":false},{\"name\":\"name\",\"paramType\":\"str\",\"required\":true},{\"name\":\"description\",\"paramType\":\"str\",\"required\":false},{\"name\":\"access_token\",\"paramType\":\"str\",\"required\":true},{\"name\":\"refresh_token\",\"paramType\":\"str\",\"required\":false},{\"name\":\"account_id\",\"paramType\":\"str\",\"required\":false},{\"name\":\"app_key\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Register Dropbox credentials once and reuse connection_id in read/write steps.\"],\"rules\":[\"Registers Dropbox connection; returns connection_id for ListDropboxFiles and SaveToDropbox.\",\"Do not pass raw access_token in SaveToDropbox definitions — reference connection_id only.\"]}"
  },
  {
    "mappingKey": "@CreateJsonInput@",
    "registryContent": "{\"toolCode\":\"CreateJsonInput\",\"category\":\"input\",\"args\":[{\"name\":\"json_input\",\"paramType\":\"json_input\",\"required\":true}],\"useWhen\":[\"Create structured dataset rows from manually provided JSON without an external data source.\"],\"rules\":[\"json_input must be valid JSON.\",\"A single object creates one row; an array of objects creates multiple rows.\",\"Top-level properties become columns; nested objects or arrays remain structured JSON values.\",\"Non-object array items are wrapped as {\\\"value\\\": item}.\",\"Invalid JSON fails with an error.\"]}"
  },
  {
    "mappingKey": "@CreateProject@",
    "registryContent": "{\"toolCode\":\"CreateProject\",\"category\":\"project\",\"args\":[{\"name\":\"project_name\",\"paramType\":\"str\",\"required\":true},{\"name\":\"project_description\",\"paramType\":\"str\",\"required\":false},{\"name\":\"project_folder\",\"paramType\":\"str\",\"required\":true},{\"name\":\"project_source\",\"paramType\":\"str\",\"required\":true}],\"useWhen\":[\"Create a new Project with its name, description, storage folder, and storage source.\"],\"rules\":[\"project_name, project_folder, and project_source are required.\",\"project_folder specifies the base storage folder used by the Project.\",\"project_source identifies the storage source for the Project.\",\"Use only when a new Project must be created; existing Project-integrated Smartflows should use UserProject for Project context.\"]}"
  },
  {
    "mappingKey": "@CrossJoin@",
    "registryContent": "{\"toolCode\":\"CrossJoin\",\"category\":\"combine\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Build all combinations of two datasets (scenario grids, parameter expansion).\"],\"rules\":[\"Output is the Cartesian product of both datasets; output row count = data rows × data2 rows.\",\"Duplicate column names from data2 are suffixed.\"]}"
  },
  {
    "mappingKey": "@CrossTabData@",
    "registryContent": "{\"toolCode\":\"CrossTabData\",\"category\":\"transform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"group_fields\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"header_field\",\"paramType\":\"str\",\"required\":true},{\"name\":\"data_field\",\"paramType\":\"column\",\"required\":true},{\"name\":\"method\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\"sum\"],\"options\":[\"sum\",\"average\",\"concat\",\"count\",\"count_null\",\"count_distinct\",\"count_distinct_non_null\",\"percent_row\",\"percent_column\",\"total_column\",\"total_row\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"concat_separator\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"}],\"useWhen\":[\"Build category columns from distinct header values with aggregations.\"],\"rules\":[\"Pivot group_fields with header_field values spread into columns; data_field aggregated per method (sum, average, concat, counts, percent/total variants).\"]}"
  },
  {
    "mappingKey": "@DescribeImage@",
    "registryContent": "{\"toolCode\":\"DescribeImage\",\"category\":\"ai\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"default\":[\".png\",\".jpg\",\".jpeg\",\".bmp\",\".tif\",\".tiff\",\".webp\"],\"options\":[\".png\",\".jpg\",\".jpeg\",\".bmp\",\".tif\",\".tiff\",\".webp\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"prompt\",\"paramType\":\"prompt\",\"required\":true,\"default\":\"Describe this image in detail.\",\"valueShape\":\"Prompt template string\"},{\"name\":\"model\",\"paramType\":\"model\",\"required\":false,\"default\":\"qwen-vl-max\"},{\"name\":\"result_column\",\"paramType\":\"str\",\"required\":false,\"default\":\"image_description\"}],\"useWhen\":[\"Analyze, describe, transcribe, or extract information from images using a vision LLM, especially when visual layout or field-value relationships matter.\"],\"rules\":[\"Input must be image files or image file_bytes from an upstream file or conversion tool.\",\"Use ReadDocument for straightforward OCR text extraction; use DescribeImage when transcription also requires visual or layout understanding.\",\"For PDFs requiring visual interpretation, use ConvertDocumentToImage first, then DescribeImage on the converted page images.\",\"For multi-page documents, process page images individually and combine page-level results by source filename when a document-level result is required.\",\"Use the prompt to specify the required task, such as transcription, field extraction, description, or visual analysis.\",\"filename filters input images by basename using an exact name or wildcard pattern (* and ?).\"]}"
  },
  {
    "mappingKey": "@Download@",
    "registryContent": "{\"toolCode\":\"Download\",\"category\":\"extract\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"url_field_name\",\"paramType\":\"column\",\"required\":true,\"default\":\"URL\"},{\"name\":\"method\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"GET\",\"options\":[\"GET\",\"POST\",\"PUT\",\"PATCH\",\"DELETE\",\"HEAD\"]},{\"name\":\"headers\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"payload\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"output_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"field\",\"options\":[\"field\",\"file\"]},{\"name\":\"encode_url\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"auth_type\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"none\",\"options\":[\"none\",\"bearer\",\"basic\",\"api_key\"]},{\"name\":\"auth_token\",\"paramType\":\"str\",\"required\":false},{\"name\":\"username\",\"paramType\":\"str\",\"required\":false},{\"name\":\"password\",\"paramType\":\"str\",\"required\":false},{\"name\":\"api_key\",\"paramType\":\"str\",\"required\":false},{\"name\":\"api_key_header\",\"paramType\":\"str\",\"required\":false,\"default\":\"x-api-key\"}],\"useWhen\":[\"Fetch a URL per dataset row into DownloadData or a file path.\"],\"rules\":[\"url_field_name required on input; one HTTP request per row from that column.\",\"output_mode field puts raw body in DownloadData; file writes bytes to output_file_field path.\",\"Does not parse responses — use JSONParse, RegEx, or ExtractApiResult after CallRestApi for API JSON.\",\"error_behaviour fail stops on first error; empty keeps row with blank DownloadData.\"]}"
  },
  {
    "mappingKey": "@DynamicApplyFormula@",
    "registryContent": "{\"toolCode\":\"DynamicApplyFormula\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"formula_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"type_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"field_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"status_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"field_prefix\",\"paramType\":\"str\",\"required\":false,\"default\":\"ofld_\"}],\"useWhen\":[\"Apply multiple formula rules stored in a secondary configuration dataset to dynamically create or update fields in the primary dataset; use ApplyFormula when formulas are fixed in the Smartflow.\"],\"rules\":[\"data is the primary dataset; data2 contains one formula rule per row.\",\"Use ApplyFormula instead when formulas are fixed and defined directly in the Smartflow.\",\"formula_column, type_column, field_column, and status_column identify the corresponding rule fields in data2 and may be auto-detected when omitted.\",\"Formula rules execute in data2 row order; later rules can reference fields created or updated by earlier rules.\",\"Disabled formula rules are skipped; when no status_column is provided, all valid formula rows are applied.\",\"Empty formula expressions are skipped; execution fails if no valid formula rules remain.\"]}"
  },
  {
    "mappingKey": "@DynamicRenameColumn@",
    "registryContent": "{\"toolCode\":\"DynamicRenameColumn\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"right_input_rows\",\"options\":[\"right_input_rows\",\"first_row\",\"right_input_metadata\"]},{\"name\":\"old_name_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"new_name_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"fields\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"include_unknown_fields\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"on_unmapped\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"ignore\",\"options\":[\"ignore\",\"error\"]}],\"useWhen\":[\"Rename columns from a lookup table, CrossTab headers, or first-row headers.\"],\"rules\":[\"Use SelectColumn instead when column renames are fixed and known when the Smartflow is built.\",\"mode=right_input_rows uses data2 mappings from old_name_column to new_name_column.\",\"mode=first_row promotes the first input row to column names and removes that row.\",\"mode=right_input_metadata renames columns by position using data2 column metadata.\",\"fields optionally limits the rename scope; include_unknown_fields controls unlisted columns.\",\"on_unmapped=ignore leaves unmapped columns unchanged; error stops execution.\"]}"
  },
  {
    "mappingKey": "@DynamicReplace@",
    "registryContent": "{\"toolCode\":\"DynamicReplace\",\"category\":\"developer\",\"args\":[{\"name\":\"value\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"template\",\"paramType\":\"str\",\"required\":true},{\"name\":\"find\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_field\",\"paramType\":\"str\",\"required\":false,\"default\":\"result\"}],\"useWhen\":[\"Compose runtime strings or paths from macro/reusable-Smartflow input values; use only for explicitly dynamic template substitution.\"],\"rules\":[\"template required; find replaces every occurrence with the resolved runtime value, or omit find to output the value alone.\",\"Emits a single-row dataset with one text field for downstream tool parameters (paths, SQL fragments, etc.).\"]}"
  },
  {
    "mappingKey": "@DynamicSelectColumn@",
    "registryContent": "{\"toolCode\":\"DynamicSelectColumn\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"select_expr\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"}],\"useWhen\":[\"Keep or drop columns by name/type pattern when the schema varies.\"],\"rules\":[\"select_expr is evaluated once per input column using [Name] and [Type]; true keeps the column and false drops it.\",\"Use when column selection must adapt to changing schemas; use SelectColumn when the column names are fixed and known when the Smartflow is built.\",\"Does not filter rows or rename selected columns.\"]}"
  },
  {
    "mappingKey": "@DynamicSelectFromList@",
    "registryContent": "{\"toolCode\":\"DynamicSelectFromList\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"name_column\",\"paramType\":\"str\",\"required\":false,\"default\":\"Name\"},{\"name\":\"preserve_order\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"data\",\"options\":[\"data\",\"list\"]},{\"name\":\"on_missing\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"ignore\",\"options\":[\"ignore\",\"error\"]}],\"useWhen\":[\"Project columns named in a second dataset (metadata-driven selection).\"],\"rules\":[\"data is primary; data2 lists column names (often FieldInfo after FilterData).\",\"preserve_order data vs list controls column order; on_missing ignore vs error for names not in data.\"]}"
  },
  {
    "mappingKey": "@DynamicSQL@",
    "registryContent": "{\"toolCode\":\"DynamicSQL\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"database_id\",\"paramType\":\"database_id\",\"required\":true},{\"name\":\"sql\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"mod_action\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"ReplaceString\",\"options\":[\"ReplaceString\"]},{\"name\":\"mod_field\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"},{\"name\":\"mod_replace_text\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"},{\"name\":\"limit\",\"paramType\":\"int\",\"required\":false},{\"name\":\"error_behaviour\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"Error\",\"options\":[\"Error\",\"Warning\"]}],\"useWhen\":[\"Run parameterized SQL once per control row and merge result sets.\"],\"rules\":[\"Requires upstream rows supplying replacement values; one SQL execution per input row, results unioned.\",\"ReplaceString substitutes mod_replace_text in sql with mod_field; error_behaviour Warning skips failed rows, Error stops.\"]}"
  },
  {
    "mappingKey": "@ExtractApiResult@",
    "registryContent": "{\"toolCode\":\"ExtractApiResult\",\"category\":\"extract\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"result_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"ensure_list\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Turn one API JSON body into records after CallRestApi.\"],\"rules\":[\"Wire exactly one response row from CallRestApi (or any JSON response row); result_path is dot notation (e.g. data.items).\",\"ensure_list wraps a single object as a one-element list for downstream table tools.\"]}"
  },
  {
    "mappingKey": "@ExtractContent2Text@",
    "registryContent": "{\"toolCode\":\"ExtractContent2Text\",\"category\":\"extract\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"default\":[\".pdf\",\".docx\",\".pptx\",\".xlsx\"],\"options\":[\".pdf\",\".docx\",\".pptx\",\".xlsx\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"content_list_by_page\",\"paramType\":\"bool\",\"required\":true,\"default\":false},{\"name\":\"result_column\",\"paramType\":\"column\",\"required\":false,\"default\":\"xdoc_content_result\"}],\"useWhen\":[\"Extract native plain text from digital PDF, DOCX, PPTX, or XLSX on a file list.\"],\"rules\":[\"filename filters files by basename (* and ? wildcards).\",\"Adds extracted native text to result_column; does not run OCR.\",\"content_list_by_page=true returns [{{page, text}}, ...]; otherwise a full_text string.\",\"Also adds page_count per row.\",\"Folder rows are skipped; unsupported extensions are marked failed.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ExtractWebContent@",
    "registryContent": "{\"toolCode\":\"ExtractWebContent\",\"category\":\"extract\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"url_field_name\",\"paramType\":\"column\",\"required\":true,\"default\":\"link\"},{\"name\":\"level\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"single\",\"options\":[\"single\",\"pages\"]},{\"name\":\"max_pages\",\"paramType\":\"int\",\"required\":false,\"default\":20}],\"useWhen\":[\"Plain text and metadata from webpage URLs in a dataset.\"],\"rules\":[\"url_field_name is required; URLs must begin with http:// or https://.\",\"level single reads one page; level pages follows discovered links up to max_pages.\",\"JavaScript-rendered, password-protected, or authenticated webpages may not be extractable.\"]}"
  },
  {
    "mappingKey": "@FieldInfo@",
    "registryContent": "{\"toolCode\":\"FieldInfo\",\"category\":\"developer\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Expose column schema as rows for metadata-driven column picking.\"],\"rules\":[\"Outputs one metadata row per input column (Name, Type, Size, etc.); does not pass through data rows.\",\"Typical chain: FieldInfo → FilterData on metadata → DynamicSelectFromList on data.\"]}"
  },
  {
    "mappingKey": "@FilterData@",
    "registryContent": "{\"toolCode\":\"FilterData\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"filter_expr\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"}],\"outputs\":[{\"name\":\"true\",\"suffix\":\"_true\",\"meaning\":\"rows matching filter_expr\"},{\"name\":\"false\",\"suffix\":\"_false\",\"meaning\":\"rows not matching filter_expr\"}],\"useWhen\":[\"Split one dataset into matching and non-matching rows for parallel branches.\"],\"rules\":[\"Both outputs are always emitted.\",\"Downstream output reference = this step's outputName + output suffix; e.g. outputName ExceptionalFilter with output true becomes ExceptionalFilter_true.\",\"Does not modify column values; use ApplyFormula to add a flag column instead.\"]}"
  },
  {
    "mappingKey": "@FindReplace@",
    "registryContent": "{\"toolCode\":\"FindReplace\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"data2\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"find_within_field\",\"paramType\":\"column\",\"required\":true},{\"name\":\"find_value_field\",\"paramType\":\"column\",\"required\":true},{\"name\":\"match_mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"entire\",\"options\":[\"beginning\",\"any\",\"entire\"]},{\"name\":\"case_insensitive\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"match_whole_word\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"action\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"replace\",\"options\":[\"replace\",\"append\"]},{\"name\":\"replace_value_field\",\"paramType\":\"column\",\"required\":false},{\"name\":\"replace_multiple\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"append_fields\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"}],\"useWhen\":[\"Find values in a primary dataset using a secondary lookup table, then replace matched text or append related lookup fields.\"],\"rules\":[\"data is the primary dataset; data2 is the lookup table.\",\"find_within_field is the target column in primary data; find_value_field is the lookup column in data2 containing values to find; replace_value_field is the lookup column in data2 containing replacement values.\",\"match_mode=beginning matches at the start, any matches anywhere, and entire requires the full field value to match.\",\"action=replace requires replace_value_field; replace_multiple controls whether multiple occurrences within the same value are replaced.\",\"action=append uses append_fields from data2 and retains their original field names.\",\"Use ReplaceValues instead when find and replacement values are hardcoded directly in the Smartflow rather than supplied by a lookup dataset.\"]}"
  },
  {
    "mappingKey": "@FlattenData@",
    "registryContent": "{\"toolCode\":\"FlattenData\",\"category\":\"transform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"explode_columns\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"exclude_columns\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"separator\",\"paramType\":\"str\",\"required\":false,\"default\":\"_\"}],\"useWhen\":[\"Flatten nested JSON objects or expand JSON arrays/lists into tabular rows and columns.\"],\"rules\":[\"Without explode_columns, automatically flatten eligible nested JSON; exclude_columns skips selected fields from automatic flattening.\",\"explode_columns is for JSON arrays/lists only and expands each item into a separate row; do not use it for JSON object columns.\",\"Nested JSON may require additional FlattenData steps.\"]}"
  },
  {
    "mappingKey": "@GenerateImage@",
    "registryContent": "{\"toolCode\":\"GenerateImage\",\"category\":\"ai\",\"args\":[{\"name\":\"prompt\",\"paramType\":\"prompt\",\"required\":true,\"valueShape\":\"Prompt template string\"},{\"name\":\"negative_prompt\",\"paramType\":\"str\",\"required\":false,\"default\":\"text, words, letters, numbers, captions, labels, logos, watermark, subtitles, typography, characters\"},{\"name\":\"model\",\"paramType\":\"image_model\",\"required\":false,\"default\":\"qwen-image-max\"},{\"name\":\"size\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"1024*1024\",\"options\":[\"1024*1024\",\"1328*1328\",\"1664*928\",\"1472*1140\",\"1140*1472\",\"928*1664\"]},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"png\",\"options\":[\"png\",\"jpg\",\"webp\"]}],\"useWhen\":[\"Generate new images from a text prompt as file_bytes rows.\"],\"rules\":[\"prompt is required.\",\"Does not save files — returns rows with file_bytes, filename, and output_format for Save* tools.\",\"Persist with SaveFileOutput, SaveToOneDrive, SaveToSharePoint, or SaveToDropbox.\"]}"
  },
  {
    "mappingKey": "@GenerateRows@",
    "registryContent": "{\"toolCode\":\"GenerateRows\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"output_field\",\"paramType\":\"str\",\"required\":true,\"default\":\"RowCount\"},{\"name\":\"init_expression\",\"paramType\":\"expression\",\"required\":true,\"default\":\"1\",\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"},{\"name\":\"condition_expression\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"},{\"name\":\"loop_expression\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"},{\"name\":\"max_rows\",\"paramType\":\"int\",\"required\":false,\"default\":1000000}],\"useWhen\":[\"Expand each input record into multiple rows driven by init/condition/loop expressions.\"],\"rules\":[\"data is optional; without upstream data, GenerateRows can start a flow using constant expressions.\",\"Loop mode requires output_field, init_expression, condition_expression, and loop_expression; emits rows while the condition holds.\",\"Supports generating numeric, date, and period-based rows.\",\"With upstream data, input columns are copied to each generated row.\",\"max_rows limits the number of generated rows.\"]}"
  },
  {
    "mappingKey": "@HandleMissingValues@",
    "registryContent": "{\"toolCode\":\"HandleMissingValues\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"columns\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"action\",\"paramType\":\"dropdown\",\"required\":true,\"options\":[\"null_to_empty\",\"null_to_zero\",\"empty_to_null\",\"zero_to_null\",\"missing_to_default\"]},{\"name\":\"default_value\",\"paramType\":\"str\",\"required\":true},{\"name\":\"treat_whitespace_as_empty\",\"paramType\":\"bool\",\"required\":true,\"default\":true}],\"useWhen\":[\"Standardize nulls, blanks, and zeros with declarative fill or conversion rules.\"],\"rules\":[\"At least one rule when data has columns; columns * or empty applies the action to all columns.\",\"Actions cover null/empty/zero conversions and missing_to_default with optional treat_whitespace_as_empty.\"]}"
  },
  {
    "mappingKey": "@ImportSmartflow@",
    "registryContent": "{\"toolCode\":\"ImportSmartflow\",\"category\":\"platform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"create_smartflow\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Import converted AiX Smartflow JSON produced by ConvertAYXtoAIX into the AiX platform.\"],\"rules\":[\"Input must contain successfully converted AiX Smartflow JSON from ConvertAYXtoAIX.\",\"Only rows with status=converted are eligible for import.\",\"For local_network results, read the converted import JSON from the configured mounted filesystem path.\",\"For OneDrive results, use the converted file reference returned by ConvertAYXtoAIX.\",\"create_smartflow=true creates the converted Smartflow in AiX; false only processes the import definition.\"]}"
  },
  {
    "mappingKey": "@InspectPPTXTemplate@",
    "registryContent": "{\"toolCode\":\"InspectPPTXTemplate\",\"category\":\"format_compose\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true}],\"outputs\":[\"templateMapping\",\"layoutCatalog\"],\"useWhen\":[\"Inspect a custom PPTX template to provide its available layouts and fields for template-aware PPTXSchema generation.\"],\"rules\":[\"Input must contain file_path to an existing PPTX template.\",\"Use layoutCatalog for PPTXSchema generation by passing it to AiLlmQuery data2 as {{other}}.\",\"Use the same PPTX template as ComposePPTX template_input.\",\"templateMapping provides the full template mapping for advanced inspection; layoutCatalog provides the layout and field information needed by AiLlmQuery.\",\"InspectPPTXTemplate does not generate pptxschema or presentation content.\"]}"
  },
  {
    "mappingKey": "@JoinData@",
    "registryContent": "{\"toolCode\":\"JoinData\",\"category\":\"combine\",\"args\":[{\"name\":\"left_data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"right_data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"keys\",\"paramType\":\"join_keys\",\"required\":true,\"valueShape\":\"JSON string object with left and right key arrays\"},{\"name\":\"fields\",\"paramType\":\"join_table\",\"required\":true,\"valueShape\":\"JSON string object with left and right arrays of selected field rows\"},{\"name\":\"include_unknown_fields\",\"paramType\":\"join_options\",\"required\":true,\"valueShape\":\"JSON string object with left and right booleans\"}],\"useWhen\":[\"Enrich or reconcile two datasets on keys with separate matched and unmatched outputs.\"],\"outputs\":[{\"name\":\"join\",\"suffix\":\"_join\",\"meaning\":\"matched records\"},{\"name\":\"left\",\"suffix\":\"_left\",\"meaning\":\"unmatched left records\"},{\"name\":\"right\",\"suffix\":\"_right\",\"meaning\":\"unmatched right records\"}],\"rules\":[\"Join on keys.left and keys.right; multiple keys are matched together.\",\"Downstream output reference = this step's outputName + output suffix.\",\"For left-outer behavior, continue the join and left outputs; for right-outer behavior, continue join and right; for full-outer behavior, continue join, left, and right.\",\"Never use * as a field name to represent all fields.\",\"Every explicitly selected fields.left/right row must include field and is_selected=true; use rename only when needed.\",\"include_unknown_fields.left/right=true retains runtime fields from that input that were not explicitly listed; false retains only explicitly selected fields.\",\"Use include_unknown_fields when the runtime schema is not fully known and unlisted fields must be preserved.\",\"Duplicate output column names receive _left/_right unless fields.rename is used to avoid them.\"]}"
  },
  {
    "mappingKey": "@JoinMultiple@",
    "registryContent": "{\"toolCode\":\"JoinMultiple\",\"category\":\"combine\",\"args\":[{\"name\":\"data\",\"paramType\":\"multi_step_output\",\"required\":true},{\"name\":\"keys\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"key_map\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"}],\"useWhen\":[\"Inner-join three or more tables on the same or mapped keys.\"],\"rules\":[\"data must contain two or more datasets; the first dataset is the base.\",\"Use keys when the join key names are the same across all inputs; use key_map when key names differ.\",\"key_map corresponds to datasets in data order.\",\"Inner join only; returns records matched across all input datasets.\"]}"
  },
  {
    "mappingKey": "@JSONParse@",
    "registryContent": "{\"toolCode\":\"JSONParse\",\"category\":\"parse\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source_column\",\"paramType\":\"column\",\"required\":true},{\"name\":\"keep_source\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Parse JSON object values from a column into separate top-level fields.\"],\"rules\":[\"Converts top-level JSON properties into separate columns.\",\"Nested JSON objects and arrays remain as JSON values; use FlattenData to expand them further.\",\"keep_source controls whether the original JSON column remains in the output.\"]}"
  },
  {
    "mappingKey": "@ListDropboxFiles@",
    "registryContent": "{\"toolCode\":\"ListDropboxFiles\",\"category\":\"list_source\",\"args\":[{\"name\":\"connection_id\",\"paramType\":\"str\",\"required\":true},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"},{\"name\":\"file_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"include_subfolder\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"List or search Dropbox files after CreateDropboxConnection.\"],\"rules\":[\"definitions must include connection_id from CreateDropboxConnection.\",\"Credentials resolve via connection_id; do not pass access_token in definitions.\",\"Each listed row includes source=dropbox and connection_id from definitions.\",\"Set include_subfolder to true for recursive folder search.\"]}"
  },
  {
    "mappingKey": "@ListInstantMessages@",
    "registryContent": "{\"toolCode\":\"ListInstantMessages\",\"category\":\"list_source\",\"args\":[{\"name\":\"source\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"teams\",\"options\":[\"teams\",\"line\",\"whatsapp\",\"all\"]},{\"name\":\"status\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"all\",\"options\":[\"new\",\"processed\",\"all\"]}],\"useWhen\":[\"List Teams, LINE, or WhatsApp messages by source and processing status.\"],\"rules\":[\"source must be one of teams, line, whatsapp, or all.\",\"status must be one of new, processed, or all.\",\"When source is all, retrieve messages across all supported instant messaging sources.\",\"Returns instant message metadata and text records suitable for downstream steps.\"]}"
  },
  {
    "mappingKey": "@ListKnowledgeBaseFiles@",
    "registryContent": "{\"toolCode\":\"ListKnowledgeBaseFiles\",\"category\":\"list_source\",\"args\":[{\"name\":\"knowledge_base_id\",\"paramType\":\"knowledge_base_id\",\"required\":true},{\"name\":\"file_name\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"List or search files stored in a Knowledge Base for downstream processing.\"],\"rules\":[\"knowledge_base_id is required and identifies the Knowledge Base to search.\",\"file_name is optional; use it to filter by filename, extension, keyword, or wildcard pattern (* and ?).\",\"Returns one record per matching Knowledge Base file.\"]}"
  },
  {
    "mappingKey": "@ListLocalFiles@",
    "registryContent": "{\"toolCode\":\"ListLocalFiles\",\"category\":\"list_source\",\"args\":[{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":true},{\"name\":\"file_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"browse_subfolder\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Discover files from a configured local or mounted network path before a Read* or extraction step.\"],\"rules\":[\"folder_path is required and must reference a configured local or mounted network path using / separators.\",\"folder_path and file_name may each be a string or an array.\",\"file_name supports exact name, keyword, or wildcard pattern (* and ?).\",\"Set browse_subfolder to true for recursive folder search.\",\"seqNo 1; feeds Read* data. Local/network.\"]}"
  },
  {
    "mappingKey": "@ListOneDriveFiles@",
    "registryContent": "{\"toolCode\":\"ListOneDriveFiles\",\"category\":\"list_source\",\"args\":[{\"name\":\"user_id\",\"paramType\":\"user_email\",\"required\":true},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"file_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"include_subfolder\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"List or search OneDrive files by folder and filename pattern.\"],\"rules\":[\"user_id is required and identifies the OneDrive owner.\",\"folder_path is relative to the user's OneDrive root and uses Windows-style path separators.\",\"file_name may be an exact name, keyword, or wildcard pattern.\",\"Set include_subfolder to true for recursive folder search.\",\"seqNo 1; feeds Read* data. OneDrive.\"]}"
  },
  {
    "mappingKey": "@ListOutlookEmails@",
    "registryContent": "{\"toolCode\":\"ListOutlookEmails\",\"category\":\"list_source\",\"args\":[{\"name\":\"mailbox\",\"paramType\":\"user_email\",\"required\":true},{\"name\":\"mailbox_folder\",\"paramType\":\"str\",\"required\":true,\"default\":\"inbox\"},{\"name\":\"unread_email_only\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"without_category\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"mark_as_read\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"recent\",\"paramType\":\"int\",\"required\":false,\"default\":30},{\"name\":\"date_range\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"current_day\"}],\"useWhen\":[\"List or filter Outlook messages by folder, date range, and read/category flags.\"],\"rules\":[\"If mailbox_folder is omitted, use Inbox.\",\"start_date and end_date use YYYY-MM-DD.\",\"Use unread_email_only when only unread messages are needed.\",\"Returns email metadata records suitable for downstream steps.\"]}"
  },
  {
    "mappingKey": "@ListProjectWorkingFiles@",
    "registryContent": "{\"toolCode\":\"ListProjectWorkingFiles\",\"category\":\"project\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"status\",\"paramType\":\"multi_dropdown\",\"required\":false,\"options\":[\"new\",\"changed\",\"processed\",\"deleted\",\"failed\",\"pending\",\"approved\",\"not_approved\",\"completed\"]}],\"useWhen\":[\"Retrieve working files applicable to the current Project process for downstream processing.\"],\"rules\":[\"data must contain Project and process context and is typically provided by UserProject.\",\"status optionally filters by file_status; when omitted, returns applicable files regardless of status.\",\"Only files applicable to the current Project process are returned.\",\"Returns Project file records including project_id and file_id required by downstream Project processing.\"]}"
  },
  {
    "mappingKey": "@ListSharePointFiles@",
    "registryContent": "{\"toolCode\":\"ListSharePointFiles\",\"category\":\"list_source\",\"args\":[{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"library_name\",\"paramType\":\"str\",\"required\":true,\"default\":\"Documents\"},{\"name\":\"file_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"include_subfolder\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"List or search SharePoint document library files by folder and pattern.\"],\"rules\":[\"library_name is required; use the user-specified library, otherwise default to Documents.\",\"folder_path is relative to library_name and uses Windows-style path separators; do not include the library name.\",\"file_name may be an exact name, keyword, or wildcard pattern (* and ?).\",\"Set include_subfolder to true for recursive library/folder search.\",\"seqNo 1; feeds Read* data. SharePoint.\"]}"
  },
  {
    "mappingKey": "@MoveOutlookEmail@",
    "registryContent": "{\"toolCode\":\"MoveOutlookEmail\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"mailbox\",\"paramType\":\"str\",\"required\":true},{\"name\":\"move_to\",\"paramType\":\"str\",\"required\":true},{\"name\":\"message_id_column\",\"paramType\":\"str\",\"required\":true}],\"useWhen\":[\"Archive or route emails after ListOutlookEmails using message IDs.\"],\"rules\":[\"One move per row: message_id_column identifies the message; move_to is the destination folder in mailbox.\",\"mailbox must match the folder that currently holds each message.\"]}"
  },
  {
    "mappingKey": "@MultiFieldFormula@",
    "registryContent": "{\"toolCode\":\"MultiFieldFormula\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"fields\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"expression\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"},{\"name\":\"update_in_place\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"target_suffix\",\"paramType\":\"str\",\"required\":false,\"default\":\"_new\"}],\"useWhen\":[\"Apply the same transformation to many columns.\"],\"rules\":[\"definitions must include fields and an expression containing [_CurrentField_] (or equivalent per-field logic).\",\"Fields are processed in order; update_in_place false writes new columns with target_suffix instead of overwriting.\"]}"
  },
  {
    "mappingKey": "@MultiRowFormula@",
    "registryContent": "{\"toolCode\":\"MultiRowFormula\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"expression\",\"paramType\":\"expression\",\"required\":true,\"valueShape\":\"Row expression string; reference columns as [ColumnName]\"},{\"name\":\"target_field\",\"paramType\":\"str\",\"required\":true},{\"name\":\"update_existing\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"num_rows\",\"paramType\":\"int\",\"required\":false,\"default\":1},{\"name\":\"group_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"}],\"useWhen\":[\"Create or update values by using and comparing data from previous or next rows.\"],\"rules\":[\"expression and target_field are required; use [Row±N:Field] to reference previous or next rows.\",\"group_by keeps row references within each group.\",\"num_rows sets the maximum row offset.\",\"update_existing=false requires a new target_field.\",\"Sort data first when previous/next row logic requires a specific row order.\"]}"
  },
  {
    "mappingKey": "@OutputDelimitedFormat@",
    "registryContent": "{\"toolCode\":\"OutputDelimitedFormat\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"quote_char\",\"paramType\":\"str\",\"required\":false,\"default\":\"\\\"\"},{\"name\":\"apply_quote\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Convert a dataset into delimited text for use inside the pipeline, such as LLM prompt context or other text-based downstream processing; not for saving a delimited file.\"],\"rules\":[\"Preserves input column and row order; column names are included as the first row.\",\"apply_quote=false quotes headers or values only when required; apply_quote=true quotes all column names and values.\",\"Returns delimited text for downstream processing; use a Save* tool directly when exporting CSV, TSV, or other delimited files.\"]}"
  },
  {
    "mappingKey": "@OutputJSONFormat@",
    "registryContent": "{\"toolCode\":\"OutputJSONFormat\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"columns\",\"paramType\":\"select_table\",\"required\":true}],\"useWhen\":[\"Convert dataset rows into JSON text for use inside the pipeline, such as LLM prompt context or downstream text processing; not for saving a JSON file.\"],\"rules\":[\"Generates JSON text from each input row using the selected columns.\",\"columns[] JSON: {{field, rename?, type?, is_selected:true}} per included field in output order; type defaults to auto; missing/false is_selected skips the field.\",\"Original input columns are preserved and the generated JSON is added as a result column.\",\"Returns JSON text for downstream processing; use a Save* tool directly when exporting a JSON file.\"]}"
  },
  {
    "mappingKey": "@OutputMarkdownFormat@",
    "registryContent": "{\"toolCode\":\"OutputMarkdownFormat\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Convert a dataset into a Markdown table for LLM prompt context or other text-based downstream processing.\"],\"rules\":[\"Converts the dataset into a Markdown pipe table including column headers.\",\"Escapes pipe characters and flattens multiline cell values.\",\"Returns Markdown text for downstream processing; use a Save* tool directly when exporting a Markdown file.\"]}"
  },
  {
    "mappingKey": "@Rank@",
    "registryContent": "{\"toolCode\":\"Rank\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"modes\",\"paramType\":\"dropdown\",\"required\":true,\"options\":[\"ordinal\",\"dense\",\"standard\",\"modified_competition\",\"fractional\"]},{\"name\":\"sort\",\"paramType\":\"sort_table\",\"required\":true},{\"name\":\"group_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"output_columns\",\"paramType\":\"str\",\"required\":true}],\"useWhen\":[\"Rank records by one or more fields, optionally creating independent rankings within groups.\"],\"rules\":[\"sort[] JSON: {{field, order}}; order is ascending or descending; multiple sort rules are applied in order.\",\"Only one ranking mode can be used; the selected mode determines how tied values are ranked.\",\"group_by restarts ranking independently for each group.\",\"output_columns specifies the name of the generated ranking column.\",\"Returns all input records with the ranking column added.\"]}"
  },
  {
    "mappingKey": "@ReadDatabase@",
    "registryContent": "{\"toolCode\":\"ReadDatabase\",\"category\":\"read\",\"args\":[{\"name\":\"database_id\",\"paramType\":\"database_id\",\"required\":true},{\"name\":\"table_view\",\"paramType\":\"str\",\"required\":false},{\"name\":\"columns\",\"paramType\":\"list\",\"required\":false,\"default\":[],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"},{\"name\":\"sql\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"limit\",\"paramType\":\"int\",\"required\":false}],\"useWhen\":[\"Read rows from a configured database table, view, or custom SQL.\"],\"rules\":[\"If sql is set, run sql and ignore table_view and columns.\",\"Without sql, table_view is required.\",\"Empty columns reads all columns.\",\"columns applies only when sql is not set.\",\"limit caps the number of returned rows.\",\"Custom sql must return a tabular result set.\"]}"
  },
  {
    "mappingKey": "@ReadDocument@",
    "registryContent": "{\"toolCode\":\"ReadDocument\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"default\":[\".pdf\",\".docx\",\".pptx\",\".md\",\".png\",\".jpg\"],\"options\":[\".pdf\",\".png\",\".jpg\",\".jpeg\",\".docx\",\".pptx\",\".md\",\".markdown\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"lang\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"auto\",\"options\":[\"auto\",\"en\",\"cs\",\"ct\"]},{\"name\":\"ocr_retry_passes\",\"paramType\":\"str\",\"required\":false,\"default\":\"1\"},{\"name\":\"include_structured_output\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Extract OCR text as Markdown (and optional structured JSON) from PDF, Office, Markdown, or image files.\",\"For forms, handwriting, or documents where visual layout and field-value relationships matter, prefer ConvertDocumentToImage → DescribeImage.\"],\"rules\":[\"filename filters files by basename (* and ?); empty reads all matching extensions.\",\"Adds xdoc_content and xdoc_content_by_page Markdown columns per successful row.\",\"include_structured_output=true adds xdoc_content_structure; there is no document column.\",\"OCR extracts document text but does not interpret visual field-value relationships.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadDuckDBInput@",
    "registryContent": "{\"toolCode\":\"ReadDuckDBInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".duckdb\",\".db\"],\"options\":[\".duckdb\",\".db\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"table_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"limit\",\"paramType\":\"int\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"sql\",\"paramType\":\"multi_line\",\"required\":false,\"valueShape\":\"Multi-line text\"},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Query tables or run SQL against .duckdb/.db files from a file list.\"],\"rules\":[\"Input must be a file-list dataset from a listing tool.\",\"Without sql, table_name is required.\",\"filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).\",\"First matched file establishes base schema unless use_file_as_baseFormat is set.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadExcelInput@",
    "registryContent": "{\"toolCode\":\"ReadExcelInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".xlsx\",\".xls\"],\"options\":[\".xlsx\",\".xls\"],\"valueShape\":\"JSON string array of file extensions\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"sheet_name\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string array of worksheet names or indexes\"},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"header_row\",\"paramType\":\"int\",\"required\":false,\"default\":0},{\"name\":\"skip_rows\",\"paramType\":\"int\",\"required\":false,\"default\":0},{\"name\":\"max_rows\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"use_file_as_baseFormat_sheet\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string array of worksheet names or indexes\"},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Load XLSX/XLS worksheets from a file list into a merged dataset.\"],\"rules\":[\"sheet_name may be a sheet name or zero-based index; when omitted, the first worksheet is used.\",\"header_row is zero-based. When Stage 1 or the user provides a human-visible Excel header row N, set header_row=N-1; human row 1 becomes 0 and human row 11 becomes 10. Never copy N directly.\",\"header_row and skip_rows are independent; when only the header row is specified, set skip_rows=0 or omit it.\",\"Use skip_rows only for additional rows that must be skipped independently of the header position.\",\"filename filters files by basename (* and ? wildcards); omit filename when no additional file filter is needed.\",\"Same Excel configuration applies to all matched files.\",\"First matched file is base schema unless use_file_as_baseFormat is set.\",\"data requires a prior supported List*Files output; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadFile@",
    "registryContent": "{\"toolCode\":\"ReadFile\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":false,\"default\":[\"*\"],\"options\":[\"*\",\".pdf\",\".docx\",\".xlsx\",\".csv\",\".txt\",\".json\",\".xml\",\".png\",\".jpg\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false}],\"useWhen\":[\"Download raw file_bytes after a List*Files step for attachments or custom handling.\"],\"rules\":[\"Returns one row per matched file; preserves list columns and adds file_bytes.\",\"Supports OneDrive, SharePoint, Dropbox, and local/network sources.\",\"Folder rows are skipped; only file rows are read.\",\"Use filename and extensions to narrow the list before downloading bytes.\",\"Downstream SendEmail can attach via attachment_2=[file_bytes].\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadJSONInput@",
    "registryContent": "{\"toolCode\":\"ReadJSONInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".json\",\".jsonl\"],\"options\":[\".json\",\".jsonl\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"record_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"encoding\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"Auto\",\"options\":[\"Auto\",\"UTF-8\",\"ANSI\",\"Unicode\",\"Latin-1\",\"ASCII\",\"GBK\",\"GB2312\",\"Big5\",\"UTF-8 with BOM\"]},{\"name\":\"max_rows\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Load JSON or JSONL from a file list and flatten nested objects into columns.\"],\"rules\":[\"Only matching extensions are processed.\",\"filename filters files by basename (* and ? wildcards).\",\"Nested keys become dot-style column names.\",\"First matched file is base schema unless use_file_as_baseFormat is set.\",\"record_path selects a nested array to flatten when present.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadParquetFile@",
    "registryContent": "{\"toolCode\":\"ReadParquetFile\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".parquet\"],\"options\":[\".parquet\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Read .parquet files from a file list into a merged columnar dataset.\"],\"rules\":[\"Input must be a file-list dataset from a listing tool.\",\"Only files matching the configured extensions should be processed.\",\"filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).\",\"First matched file establishes base schema unless use_file_as_baseFormat is set.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadSalesforceInput@",
    "registryContent": "{\"toolCode\":\"ReadSalesforceInput\",\"category\":\"read\",\"args\":[{\"name\":\"connection_id\",\"paramType\":\"str\",\"required\":false},{\"name\":\"instance_url\",\"paramType\":\"str\",\"required\":false},{\"name\":\"access_token\",\"paramType\":\"str\",\"required\":false},{\"name\":\"soql\",\"paramType\":\"multi_line\",\"required\":true,\"valueShape\":\"Multi-line text\"},{\"name\":\"api_version\",\"paramType\":\"str\",\"required\":false,\"default\":\"v59.0\"},{\"name\":\"limit\",\"paramType\":\"int\",\"required\":false},{\"name\":\"paginate\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"timeout\",\"paramType\":\"int\",\"required\":false,\"default\":60},{\"name\":\"verify_ssl\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Query Salesforce objects with SOQL and return records as a dataset.\"],\"rules\":[\"soql is required.\",\"Use connection_id for platform-resolved credentials, or instance_url plus access_token when connection_id is omitted.\",\"When paginate is enabled, follows nextRecordsUrl until complete or limit is reached.\",\"limit caps total rows after pagination when set.\"]}"
  },
  {
    "mappingKey": "@ReadTextInput@",
    "registryContent": "{\"toolCode\":\"ReadTextInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".csv\",\".txt\"],\"options\":[\".csv\",\".txt\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"encoding\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"Auto\",\"options\":[\"Auto\",\"UTF-8\",\"ANSI\",\"Unicode\",\"Latin-1\",\"ASCII\",\"GBK\",\"GB2312\",\"Big5\",\"UTF-8 with BOM\"]},{\"name\":\"header_row\",\"paramType\":\"int\",\"required\":false,\"default\":0},{\"name\":\"skip_rows\",\"paramType\":\"int\",\"required\":false,\"default\":0},{\"name\":\"max_rows\",\"paramType\":\"str\",\"required\":false},{\"name\":\"quote_char\",\"paramType\":\"str\",\"required\":false,\"default\":\"\\\"\"},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Load CSV, TSV, or delimited TXT from a file list into merged dataset rows.\"],\"rules\":[\"Input must be a file-list dataset from a listing tool.\",\"filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).\",\"Empty filename reads all files that match extensions.\",\"schema_mode name aligns columns by name; position aligns by column order.\",\"First matched file establishes base schema unless use_file_as_baseFormat is set.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadXmlAYXInput@",
    "registryContent": "{\"toolCode\":\"ReadXmlAYXInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".yxmd\",\".yxmc\",\".yxwz\",\".xml\"],\"options\":[\".yxmd\",\".yxmc\",\".yxwz\",\".xml\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Parse Alteryx workflow files (YXMD, YXMC, YXWZ) into SmartFlow graph-ready tool rows.\"],\"rules\":[\"filename filters files by basename (* and ? wildcards).\",\"Only matching extensions are processed.\",\"schema_mode name aligns by column name; position aligns by order.\",\"Missing use_file_as_baseFormat uses the first matching file as base schema.\",\"Output rows are graph-ready with tool ids, connections, and configuration JSON.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadXMLInput@",
    "registryContent": "{\"toolCode\":\"ReadXMLInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".xml\"],\"options\":[\".xml\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"record\",\"options\":[\"record\",\"text\"]},{\"name\":\"record_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"flatten_nested\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"include_attributes\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"attribute_prefix\",\"paramType\":\"str\",\"required\":false,\"default\":\"@\"},{\"name\":\"text_field_name\",\"paramType\":\"str\",\"required\":false,\"default\":\"#text\"},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Parse standard XML from a file list into dataset rows or raw XML text.\"],\"rules\":[\"filename filters files by basename (* and ? wildcards).\",\"output_mode record parses XML into rows; text returns raw XML per file.\",\"record_path sets the repeated element for row mode; null means infer it.\",\"flatten_nested flattens nested XML into column paths.\",\"schema_mode name aligns by column name; position aligns by order.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@ReadYXDBInput@",
    "registryContent": "{\"toolCode\":\"ReadYXDBInput\",\"category\":\"read\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"extensions\",\"paramType\":\"multi_dropdown\",\"required\":true,\"default\":[\".yxdb\"],\"options\":[\".yxdb\"],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\".xlsx\\\\\\\",\\\\\\\".xls\\\\\\\"]\\\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"max_files\",\"paramType\":\"int\",\"required\":false},{\"name\":\"use_file_as_baseFormat\",\"paramType\":\"str\",\"required\":false},{\"name\":\"schema_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"add_source_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Read Alteryx .yxdb files from a file list into dataset rows.\"],\"rules\":[\"Input must be a file-list dataset from a listing tool.\",\"Only files matching the configured extensions should be processed.\",\"filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).\",\"First matched file establishes base schema unless use_file_as_baseFormat is set.\",\"data requires prior ListLocalFiles, ListKnowledgeBaseFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1.\"]}"
  },
  {
    "mappingKey": "@RegEx@",
    "registryContent": "{\"toolCode\":\"RegEx\",\"category\":\"parse\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source_column\",\"paramType\":\"column\",\"required\":true},{\"name\":\"pattern\",\"paramType\":\"multi_line\",\"required\":true,\"valueShape\":\"Multi-line text\"},{\"name\":\"mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"parse\",\"options\":[\"parse\",\"match\",\"replace\",\"tokenize\"]},{\"name\":\"output_columns\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"},{\"name\":\"match_column\",\"paramType\":\"str\",\"required\":false,\"default\":\"regex_match\"},{\"name\":\"replace_with\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"},{\"name\":\"output_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"case_insensitive\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"keep_source\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Extract, test, replace, or tokenize text with a regular expression.\"],\"rules\":[\"mode=parse extracts capture groups into output_columns; output column order must match capture group order.\",\"mode=match writes a boolean result to match_column.\",\"mode=replace replaces matching text using replace_with and writes to output_column.\",\"mode=tokenize splits or extracts matching portions into output_columns.\",\"case_insensitive controls case-sensitive matching; keep_source controls whether source_column remains.\"]}"
  },
  {
    "mappingKey": "@RemoveDuplicate@",
    "registryContent": "{\"toolCode\":\"RemoveDuplicate\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"duplicate_columns\",\"paramType\":\"column_list\",\"required\":true},{\"name\":\"keep\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"first\",\"last\"]}],\"outputs\":[{\"name\":\"unique\",\"suffix\":\"_unique\"},{\"name\":\"duplicate\",\"suffix\":\"_duplicate\"}],\"useWhen\":[\"Identify duplicate records using one or more key columns while separating retained and duplicate records.\"],\"rules\":[\"duplicate_columns contains the fields used together to identify duplicate groups.\",\"unique contains the retained record from each duplicate group; duplicate contains the other records identified as duplicates.\",\"When Stage 1 specifies which record must be retained and upstream sort order determines that record, set keep explicitly to first or last according to the sort order; do not rely on an unspecified default.\",\"If the desired retained record appears first after upstream sorting, use keep=first; if it appears last, use keep=last.\",\"Do not add key normalization, trimming, null conversion, or other preprocessing unless it is explicitly planned upstream.\"]}"
  },
  {
    "mappingKey": "@RemoveEmptyRow@",
    "registryContent": "{\"toolCode\":\"RemoveEmptyRow\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"check_columns\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"all_empty\",\"options\":[\"all_empty\",\"any_empty\"]}],\"useWhen\":[\"Remove rows that are entirely blank or blank in selected columns.\"],\"rules\":[\"check_columns * or empty evaluates all columns; mode all_empty vs any_empty controls which empty rows are removed.\"]}"
  },
  {
    "mappingKey": "@ReplaceValues@",
    "registryContent": "{\"toolCode\":\"ReplaceValues\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"columns\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"find\",\"paramType\":\"str\",\"required\":true},{\"name\":\"replace\",\"paramType\":\"str\",\"required\":true},{\"name\":\"match_mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"exact\",\"options\":[\"exact\",\"contains\"]},{\"name\":\"case_sensitive\",\"paramType\":\"bool\",\"required\":true,\"default\":false}],\"useWhen\":[\"Replace or standardize known values with hardcoded values in selected columns without a separate mapping table.\"],\"rules\":[\"Use for fixed find/replace values defined directly in the tool; use FindReplace when replacements come from another mapping dataset.\",\"Supports one or more column-scoped find/replace rules.\",\"match_mode exact replaces the whole value; contains replaces matching text within the value.\",\"case_sensitive controls whether matching considers letter case.\"]}"
  },
  {
    "mappingKey": "@ResetProjectFiles@",
    "registryContent": "{\"toolCode\":\"ResetProjectFiles\",\"category\":\"project\",\"args\":[{\"name\":\"project_id\",\"paramType\":\"project_id\",\"required\":true},{\"name\":\"delete_input\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Reset Project file records and working files so the Project can be reprocessed from a clean state.\"],\"rules\":[\"project_id identifies the Project to reset.\",\"Removes Project file records and corresponding files from the configured Working folder.\",\"delete_input=false keeps files in the configured Input / Submission folder; true also deletes those input files.\",\"This is a destructive reset operation; use only when the Project files are intentionally being cleared for reprocessing.\"]}"
  },
  {
    "mappingKey": "@RunningTotal@",
    "registryContent": "{\"toolCode\":\"RunningTotal\",\"category\":\"transform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source_column\",\"paramType\":\"column\",\"required\":true},{\"name\":\"output_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"aggregate\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"sum\",\"options\":[\"sum\",\"count\",\"min\",\"max\",\"average\"]},{\"name\":\"group_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"sort\",\"paramType\":\"sort_table\",\"required\":false}],\"useWhen\":[\"Cumulative sum or running min/max over ordered rows within groups.\"],\"rules\":[\"Requires source_column and aggregate (sum, count, min, max, average); adds one running column, preserves others.\",\"group_by restarts the running aggregate per partition; optional sort (same shape as SortData) orders rows first.\"]}"
  },
  {
    "mappingKey": "@RunSmartflow@",
    "registryContent": "{\"toolCode\":\"RunSmartflow\",\"category\":\"developer\",\"args\":[{\"name\":\"smartflow_id\",\"paramType\":\"smartflow_id\",\"required\":true},{\"name\":\"smartflow_user_query\",\"paramType\":\"smartflow_user_query\",\"required\":false}],\"useWhen\":[\"Invoke an existing reusable Smartflow as a child subflow when its input interface and mappings are known.\"],\"rules\":[\"smartflow_id identifies the existing child Smartflow to run.\",\"The child Smartflow input interface must be known before configuring smartflow_user_query.\",\"smartflow_user_query maps parent inputs to exposed child User-tool inputs and may require this.step or this.step_column references.\",\"Do not infer child input mappings when the required interface details are unavailable.\",\"Only the output of the child Smartflow's final step is returned to the parent Smartflow.\"]}"
  },
  {
    "mappingKey": "@Sample@",
    "registryContent": "{\"toolCode\":\"Sample\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"First\",\"options\":[\"First\",\"Last\",\"Skip\",\"OneInN\",\"FirstPercent\",\"LastPercent\",\"Random\"]},{\"name\":\"n\",\"paramType\":\"int\",\"required\":true,\"default\":1},{\"name\":\"group_fields\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"}],\"useWhen\":[\"Take first/last row per group, skip preamble rows, or thin data for preview.\"],\"rules\":[\"definitions must include mode and n; optional group_fields samples each group independently.\",\"First, Last, Skip, OneInN, FirstPercent, LastPercent, and Random modes select rows only — no new columns.\"]}"
  },
  {
    "mappingKey": "@SaveFileOutput@",
    "registryContent": "{\"toolCode\":\"SaveFileOutput\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":true},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"txt\",\"md\",\"html\",\"csv\",\"json\",\"xlsx\",\"parquet\",\"duckdb\",\"db\",\"docx\",\"pptx\",\"png\",\"jpg\",\"jpeg\",\"webp\",\"gif\",\"bmp\",\"tif\",\"tiff\"]},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"sheet_name\",\"paramType\":\"str\",\"required\":false,\"default\":\"Sheet1\"},{\"name\":\"overwrite\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"create_folder\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Save datasets or Smartflow output to a configured local or mounted network folder.\"],\"rules\":[\"folder_path must reference a configured local or mounted network path using / separators; do not invent or convert mount paths.\",\"For tabular data, filename and output_format define the saved file; use this tool directly for normal CSV, JSON, XLSX, or other supported exports without a Compose tool.\",\"For file_bytes from Compose* or image-generation tools, preserve the generated content and use filename/output_format to save it.\",\"filename supports [field_name], [date]/[current_date], [datetime]/[current_datetime], and [current_datetime_suffix]; use [datetime] or [current_datetime] for timestamped filenames, and use [current_datetime_suffix] only when an additional unique suffix is required; do not add custom formatting inside tokens.\",\"sheet_name applies to Excel output; delimiter applies to delimited text output.\",\"overwrite controls replacement of existing files; create_folder controls creation of missing folders.\"]}"
  },
  {
    "mappingKey": "@SaveFileToKnowledgeBase@",
    "registryContent": "{\"toolCode\":\"SaveFileToKnowledgeBase\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"knowledge_base_id\",\"paramType\":\"knowledge_base_id\",\"required\":true},{\"name\":\"output_columns\",\"paramType\":\"column_list\",\"required\":false},{\"name\":\"content_column\",\"paramType\":\"column\",\"required\":false},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"txt\",\"md\",\"html\",\"csv\",\"json\",\"xlsx\",\"parquet\",\"duckdb\",\"docx\",\"pptx\",\"png\",\"jpg\",\"jpeg\",\"webp\",\"gif\",\"bmp\",\"tif\",\"tiff\"]},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"quote_char\",\"paramType\":\"str\",\"required\":false,\"default\":\"\\\"\"},{\"name\":\"apply_quote\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"sheet_name\",\"paramType\":\"str\",\"required\":false,\"default\":\"Sheet1\"}],\"useWhen\":[\"Save datasets or Smartflow output as a file in a selected Knowledge Base.\"],\"rules\":[\"For tabular data, filename and output_format define the saved file; use this tool directly for normal CSV, JSON, XLSX, or other supported exports without a Compose tool.\",\"For file_bytes from Compose* or image-generation tools, preserve the generated file content when saving.\",\"Leave output_columns and content_column unset by default; do not invent upstream column names.\",\"Use output_columns only when the required column names are reliably established; otherwise use an upstream SelectColumn step when column selection is explicitly required.\",\"Use content_column only when the upstream field containing the complete file body is reliably established; otherwise leave it unset rather than guessing.\",\"When both output_columns and content_column are unset, all input columns are included in the normal generated file.\",\"When content_column is configured, each input row produces a separate file using that field value as the file body without a column header.\",\"filename supports [field_name], [date]/[current_date], [datetime]/[current_datetime], and [current_datetime_suffix]; use [datetime] or [current_datetime] for timestamped filenames, and use [current_datetime_suffix] only when an additional unique suffix is required; do not add custom formatting inside tokens.\",\"delimiter, quote_char, and apply_quote apply to delimited formats; sheet_name applies to xlsx.\",\"An existing file with the same name in the selected Knowledge Base is overwritten.\",\"Use ProcessKnowledgeBaseFiles after saving when the files must be processed for Knowledge Base retrieval.\"]}"
  },
  {
    "mappingKey": "@SaveOutlookAttachment@",
    "registryContent": "{\"toolCode\":\"SaveOutlookAttachment\",\"category\":\"list_source\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"onedrive\",\"options\":[\"onedrive\",\"sharepoint\",\"network\"]},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":true},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false,\"default\":\"[original_filename]\"},{\"name\":\"library\",\"paramType\":\"str\",\"required\":false,\"default\":\"Documents\"}],\"useWhen\":[\"Save attachments from Outlook emails.\"],\"rules\":[\"data rows need id or email_id and mailbox; skips rows where hasAttachment is false.\",\"source onedrive|sharepoint|network; folder_path required; library for SharePoint only.\",\"Saves microsoft.graph.fileAttachment only; optional filename tokens [user_id], [current_datetime], [original_filename].\"]}"
  },
  {
    "mappingKey": "@SaveToDropbox@",
    "registryContent": "{\"toolCode\":\"SaveToDropbox\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"connection_id\",\"paramType\":\"str\",\"required\":true},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":true},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"csv\",\"options\":[\"txt\",\"md\",\"csv\",\"json\",\"xlsx\",\"parquet\",\"duckdb\",\"docx\",\"pptx\",\"png\",\"jpg\",\"jpeg\",\"webp\",\"gif\",\"bmp\",\"tif\",\"tiff\"]},{\"name\":\"upload_mode\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"overwrite\",\"options\":[\"overwrite\",\"add\",\"update\"]}],\"useWhen\":[\"Save datasets or Smartflow output to Dropbox using a registered Dropbox connection.\"],\"rules\":[\"connection_id from CreateDropboxConnection is required; do not pass raw Dropbox credentials.\",\"For tabular data, filename and output_format define the saved file; use this tool directly for normal CSV, JSON, XLSX, or other supported exports without a Compose tool.\",\"For file_bytes from Compose* or image-generation tools, preserve the generated content and save it using filename and output_format.\",\"filename supports [field_name], [date]/[current_date], [datetime]/[current_datetime], and [current_datetime_suffix]; use [datetime] or [current_datetime] for timestamped filenames, and use [current_datetime_suffix] only when an additional unique suffix is required; do not add custom formatting inside tokens.\",\"upload_mode controls how an existing file is handled: overwrite, add, or update.\",\"At least one input row is required to upload.\"]}"
  },
  {
    "mappingKey": "@SaveToOneDrive@",
    "registryContent": "{\"toolCode\":\"SaveToOneDrive\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"user_id\",\"paramType\":\"str\",\"required\":true},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"txt\",\"md\",\"html\",\"csv\",\"json\",\"xlsx\",\"parquet\",\"duckdb\",\"db\",\"docx\",\"pptx\",\"png\",\"jpg\",\"jpeg\",\"webp\",\"gif\",\"bmp\",\"tif\",\"tiff\"]},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"sheet_name\",\"paramType\":\"str\",\"required\":false,\"default\":\"Sheet1\"}],\"useWhen\":[\"Save datasets or Smartflow output to a user's OneDrive folder.\"],\"rules\":[\"user_id is required and identifies the target OneDrive user.\",\"folder_path is relative to the user's OneDrive root and uses Windows-style path separators.\",\"For tabular data, filename and output_format define the saved file; use this tool directly for normal CSV, JSON, XLSX, or other supported exports without a Compose tool.\",\"For file_bytes from Compose* or image-generation tools, preserve the generated content and use filename/output_format to save it.\",\"filename supports [field_name], [date]/[current_date], [datetime]/[current_datetime], and [current_datetime_suffix]; use [datetime] or [current_datetime] for timestamped filenames, and use [current_datetime_suffix] only when an additional unique suffix is required; do not add custom formatting inside tokens.\",\"sheet_name applies to Excel output; delimiter applies to delimited text output.\"]}"
  },
  {
    "mappingKey": "@SaveToSharePoint@",
    "registryContent": "{\"toolCode\":\"SaveToSharePoint\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"library_name\",\"paramType\":\"str\",\"required\":true,\"default\":\"Documents\"},{\"name\":\"folder_path\",\"paramType\":\"str\",\"required\":false},{\"name\":\"filename\",\"paramType\":\"str\",\"required\":false},{\"name\":\"output_format\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"xlsx\",\"options\":[\"txt\",\"md\",\"html\",\"csv\",\"json\",\"xlsx\",\"parquet\",\"duckdb\",\"db\",\"docx\",\"pptx\",\"png\",\"jpg\",\"jpeg\",\"webp\",\"gif\",\"bmp\",\"tif\",\"tiff\"]},{\"name\":\"sheet_name\",\"paramType\":\"str\",\"required\":false,\"default\":\"Sheet1\"},{\"name\":\"delimiter\",\"paramType\":\"str\",\"required\":false,\"default\":\",\"},{\"name\":\"infer_types\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Save datasets or Smartflow output to a SharePoint document library.\"],\"rules\":[\"library_name is required; use the user-specified library, otherwise default to Documents.\",\"folder_path is relative to library_name and uses Windows-style path separators; do not include the library name.\",\"For tabular data, filename and output_format define the saved file; use this tool directly for normal CSV, JSON, XLSX, or other supported exports without a Compose tool.\",\"For file_bytes from Compose* or image-generation tools, preserve the generated file content when saving.\",\"filename supports [field_name], [date]/[current_date], [datetime]/[current_datetime], and [current_datetime_suffix]; use [datetime] or [current_datetime] for timestamped filenames, and use [current_datetime_suffix] only when an additional unique suffix is required; do not add custom formatting inside tokens.\",\"sheet_name applies to Excel output; delimiter applies to delimited text output.\"]}"
  },
  {
    "mappingKey": "@SearchNews@",
    "registryContent": "{\"toolCode\":\"SearchNews\",\"category\":\"list_source\",\"args\":[{\"name\":\"query\",\"paramType\":\"str\",\"required\":true},{\"name\":\"when\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"24h\",\"options\":[\"1h\",\"24h\",\"7d\",\"14d\",\"30d\",\"all\"]},{\"name\":\"max_results\",\"paramType\":\"int\",\"required\":false,\"default\":50},{\"name\":\"variableOutputs\",\"paramType\":\"hidden\",\"required\":false,\"valueShape\":\"JSON string array of upstream variable output references\"}],\"useWhen\":[\"Retrieve recent news headlines and links based on a literal search query or a dynamic query supplied by an upstream workflow output.\"],\"rules\":[\"query is required and always uses paramType=str.\",\"For a literal query, set isVariable=false and use the literal search text as value.\",\"When query is supplied dynamically by an upstream UserQuery or another compatible workflow output, keep paramType=str, set isVariable=true, and set value to the exact upstream output reference, such as {UserQueryOutput}.\",\"A dynamic query reference does not change query to paramType=step_output.\",\"When query references an upstream User-tool output, include variableOutputs with that exact output reference.\",\"variableOutputs uses paramType=hidden, isVariable=false, and a JSON-array string value, for example [\\\"{UserQueryOutput}\\\"].\",\"If multiple User-tool outputs are referenced, include each unique reference once in variableOutputs.\",\"Omit variableOutputs when no User-tool variable connection is required.\",\"when controls the news recency filter and must use one of the defined dropdown options.\",\"max_results controls the maximum number of returned results.\",\"Google News RSS provides headline- and link-oriented rows; it does not perform full article scraping.\"]}"
  },
  {
    "mappingKey": "@SelectColumn@",
    "registryContent": "{\"toolCode\":\"SelectColumn\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"columns\",\"paramType\":\"select_table\",\"required\":true},{\"name\":\"include_unknown_fields\",\"paramType\":\"bool\",\"required\":false}],\"useWhen\":[\"Keep, drop, rename, reorder, or change column types when names are known at design time.\"],\"rules\":[\"include_unknown_fields=true keeps columns not explicitly listed in columns[]; false keeps only selected columns in config order.\",\"Map Alteryx *Unknown to include_unknown_fields, not to a columns[] field name.\",\"Does not filter rows or compute values.\",\"columns[] JSON: {{field, rename?, type?, is_selected:true}} per kept column in output order; type defaults to auto; missing/false is_selected skips the column.\",\"Downstream [ColumnName] uses rename when set.\"]}"
  },
  {
    "mappingKey": "@SendEmail@",
    "registryContent": "{\"toolCode\":\"SendEmail\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"mailbox\",\"paramType\":\"str\",\"required\":true},{\"name\":\"to\",\"paramType\":\"column\",\"required\":true},{\"name\":\"cc\",\"paramType\":\"column\",\"required\":false},{\"name\":\"bcc\",\"paramType\":\"column\",\"required\":false},{\"name\":\"subject\",\"paramType\":\"column\",\"required\":true},{\"name\":\"body\",\"paramType\":\"column\",\"required\":true},{\"name\":\"body_format\",\"paramType\":\"dropdown\",\"required\":false,\"default\":\"auto\",\"options\":[\"auto\",\"html\",\"plain\"]},{\"name\":\"add_attachment\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"attachment\",\"paramType\":\"column\",\"required\":false},{\"name\":\"attachment_filename\",\"paramType\":\"column\",\"required\":false},{\"name\":\"add_attachment_2\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"attachment_2\",\"paramType\":\"column\",\"required\":false},{\"name\":\"attachment_filename_2\",\"paramType\":\"column\",\"required\":false},{\"name\":\"save_as_draft\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Create Outlook email drafts or send emails using fixed values or values from each input row, with optional HTML body and attachments.\"],\"rules\":[\"Creates one Outlook email per input row; without input data, use fixed values for the message fields.\",\"to, cc, bcc, subject, and body may use fixed values or [column] references from the input row.\",\"For HTML email bodies generated by ComposeHTML, use [output] as body and set body_format=html or auto.\",\"Attachments may reference file_bytes or file_path columns; set the corresponding attachment flag and filename when required.\",\"save_as_draft=true saves the message as a draft; false sends it immediately.\",\"Rows missing required mailbox, to, subject, or body values are skipped\"]}"
  },
  {
    "mappingKey": "@SendWhatsappMessage@",
    "registryContent": "{\"toolCode\":\"SendWhatsappMessage\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false},{\"name\":\"from_number_id\",\"paramType\":\"str\",\"required\":true},{\"name\":\"to_number\",\"paramType\":\"str\",\"required\":true},{\"name\":\"to_is_field\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"message\",\"paramType\":\"str\",\"required\":true},{\"name\":\"message_is_field\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"enabled\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Send outbound WhatsApp notifications from workflow data.\"],\"rules\":[\"One message per row when data is wired; static to_number/message when data is empty.\",\"When *_is_field is true, the value names a column; rows missing to_number or message are skipped.\"]}"
  },
  {
    "mappingKey": "@SerpAPI@",
    "registryContent": "{\"toolCode\":\"SerpAPI\",\"category\":\"list_source\",\"args\":[{\"name\":\"query\",\"paramType\":\"str\",\"required\":true},{\"name\":\"api_key\",\"paramType\":\"str\",\"required\":true},{\"name\":\"num_results\",\"paramType\":\"int\",\"required\":false,\"default\":10},{\"name\":\"engine\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"google\",\"options\":[\"google\",\"bing\"]},{\"name\":\"recency\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"24h\",\"7d\",\"14d\",\"30d\",\"60d\"]},{\"name\":\"geolocation\",\"paramType\":\"str\",\"required\":false},{\"name\":\"include_news\",\"paramType\":\"bool\",\"required\":false},{\"name\":\"include_maps\",\"paramType\":\"bool\",\"required\":false},{\"name\":\"include_shopping\",\"paramType\":\"bool\",\"required\":false}],\"useWhen\":[\"Google or Bing web search results as a dataset.\"],\"rules\":[\"query and api_key required; engine google|bing; optional recency, geolocation, include_news|maps|shopping.\",\"Returns structured search result rows (snippets and links), not full page text.\"]}"
  },
  {
    "mappingKey": "@SortData@",
    "registryContent": "{\"toolCode\":\"SortData\",\"category\":\"preparation\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"sort\",\"paramType\":\"sort_table\",\"required\":true,\"valueShape\":\"JSON string array of sort rows; each row requires field and order; order must be ascending or descending.\"}],\"useWhen\":[\"Order rows before order-dependent calculations, duplicate handling, ranking, running calculations, or reporting.\"],\"rules\":[\"sort[] JSON: each row requires {field,order}.\",\"order must be exactly ascending or descending; never use asc or desc.\",\"Convert Stage 1 planning values asc/desc to ascending/descending before serialization.\",\"Stage 1 planning names such as sortFields, sortColumns, sortOrder, field, or direction describe business intent only; always construct the final technical parameter as name=sort, paramType=sort_table, with rows using {field,order}.\",\"Sort rows are applied in array order.\",\"SortData changes row order only and preserves columns.\"]}"
  },
  {
    "mappingKey": "@SummarizeData@",
    "registryContent": "{\"toolCode\":\"SummarizeData\",\"category\":\"transform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"group_by\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"JSON string array of grouping field names, e.g. [\\\"Customer ID\\\"]\"},{\"name\":\"action\",\"paramType\":\"summarize_table\",\"required\":true,\"valueShape\":\"JSON string array of summary rows; each row uses field, action, and optional rename; preserve is_selected only when required by the configured action or supplied structure.\"},{\"name\":\"concat_separator\",\"paramType\":\"str\",\"required\":false,\"default\":\"\"}],\"useWhen\":[\"Summarize multiple rows with grouped or whole-dataset aggregations such as totals, counts, averages, minimum/maximum values, distinct metrics, first/last values, and text concatenation.\"],\"rules\":[\"group_by is optional; when used, serialize it as a JSON-array string of grouping field names; omit it for a whole-dataset summary.\",\"action[] rows use {field,action,rename} with rename optional when the default output name is acceptable; field is the source field and rename is the desired output field name.\",\"Supported actions: max, min, count, sum, first, last, median, mean, concat, average, count_non_null, count_distinct, count_distinct_non_null, count_null, mode.\",\"Multiple summary actions may be configured in one action array.\",\"For text concatenation across rows, use action=concat and concat_separator as required.\",\"If rename is omitted, the default aggregate name is action_field; set rename when a stable downstream field name is required.\",\"Stage 1 planning terms such as aggregations, aggregation, source, operation, output, groupBy, or summaryRequirements are business intent only; never create technical parameters with those names unless defined in args[].\",\"To add grouped summary values back to original rows, join the summarized result to the original data using the grouping fields.\"]}"
  },
  {
    "mappingKey": "@SyncProjectInputFile@",
    "registryContent": "{\"toolCode\":\"SyncProjectInputFile\",\"category\":\"project\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true}],\"useWhen\":[\"Synchronize files from a Project's configured Input / Submission folder into Project working files for subsequent processing.\"],\"rules\":[\"data must contain project_id and is typically provided by UserProject.\",\"Synchronizes files from the Project's configured Input / Submission folder and moves them to the configured Working folder.\",\"Creates Project file records for newly detected files; previously tracked files are identified as existing/skipped.\",\"Returns Project file records including project_id and file_id for downstream Project processing.\"]}"
  },
  {
    "mappingKey": "@TagOutlookCategory@",
    "registryContent": "{\"toolCode\":\"TagOutlookCategory\",\"category\":\"output\",\"args\":[{\"name\":\"mailbox\",\"paramType\":\"str\",\"required\":true},{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"column_list\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"column_tag\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Tag Outlook messages using values from dataset columns (optionally with column_tag prefix).\"],\"rules\":[\"data must be Outlook email records with email_id or id.\",\"column_list values become Outlook category tags.\",\"column_tag is an optional prefix for category names.\",\"Rows without a valid email ID fail and are not tagged.\",\"Returns input rows plus tag_category_status.\",\"Updates Outlook categories via Microsoft Graph (side effect).\"]}"
  },
  {
    "mappingKey": "@TextToColumn@",
    "registryContent": "{\"toolCode\":\"TextToColumn\",\"category\":\"parse\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source_column\",\"paramType\":\"column\",\"required\":true},{\"name\":\"delimiter\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"comma\",\"options\":[\"pipe\",\"comma\",\"semicolon\",\"tab\",\"newline\",\"line\",\"return\",\"colon\",\"space\",\"hyphen\",\"underscore\",\"tilde\",\"dot\",\"slash\",\"backslash\",\"asterisk\",\"plus\",\"equals\"]},{\"name\":\"new_columns\",\"paramType\":\"list\",\"required\":false,\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"},{\"name\":\"new_column_prefix\",\"paramType\":\"str\",\"required\":false},{\"name\":\"keep_source\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"trim_values\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"max_columns\",\"paramType\":\"int\",\"required\":false}],\"useWhen\":[\"Split one delimited text field into several columns on each row.\"],\"rules\":[\"Splits source_column using the selected delimiter into multiple columns on the same row.\",\"Use new_columns for explicit output names or new_column_prefix for automatically numbered output columns.\",\"When new_columns contains fewer names than split values, only the corresponding values are returned.\",\"keep_source controls whether source_column remains; trim_values removes leading/trailing whitespace.\",\"max_columns limits the number of generated columns.\"]}"
  },
  {
    "mappingKey": "@TextToRow@",
    "registryContent": "{\"toolCode\":\"TextToRow\",\"category\":\"parse\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"source_column\",\"paramType\":\"column\",\"required\":true},{\"name\":\"delimiter\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"comma\",\"options\":[\"pipe\",\"comma\",\"semicolon\",\"tab\",\"newline\",\"line\",\"return\",\"colon\",\"space\",\"hyphen\",\"underscore\",\"tilde\",\"dot\",\"slash\",\"backslash\",\"asterisk\",\"plus\",\"equals\"]},{\"name\":\"output_column\",\"paramType\":\"str\",\"required\":false},{\"name\":\"keep_source\",\"paramType\":\"bool\",\"required\":false,\"default\":false},{\"name\":\"trim_values\",\"paramType\":\"bool\",\"required\":false,\"default\":true},{\"name\":\"max_rows\",\"paramType\":\"int\",\"required\":false},{\"name\":\"skip_empty\",\"paramType\":\"bool\",\"required\":false,\"default\":false}],\"useWhen\":[\"Explode a delimited list in one column into one row per value.\"],\"rules\":[\"Splits source_column using the selected delimiter into one output row per split value; other input fields are repeated.\",\"Empty output_column replaces source_column; otherwise split values are written to output_column.\",\"keep_source controls whether source_column remains; trim_values removes leading/trailing whitespace.\",\"max_rows limits generated rows per input record; skip_empty excludes empty split values.\"]}"
  },
  {
    "mappingKey": "@TransposeData@",
    "registryContent": "{\"toolCode\":\"TransposeData\",\"category\":\"transform\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"key_fields\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"data_fields\",\"paramType\":\"column_list\",\"required\":true,\"valueShape\":\"Comma-separated column names\"}],\"useWhen\":[\"Convert wide measure columns to long name/value rows.\"],\"rules\":[\"key_fields stay fixed; each data_field becomes a Name/Value pair row (unpivot wide measures).\"]}"
  },
  {
    "mappingKey": "@Union@",
    "registryContent": "{\"toolCode\":\"Union\",\"category\":\"combine\",\"args\":[{\"name\":\"data\",\"paramType\":\"multi_step_output\",\"required\":true},{\"name\":\"mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"name\",\"options\":[\"name\",\"position\"]},{\"name\":\"include_extra_columns\",\"paramType\":\"bool\",\"required\":false,\"default\":true}],\"useWhen\":[\"Stack two or more datasets vertically with columns aligned by name or position.\"],\"rules\":[\"mode=name aligns columns by column name; mode=position aligns columns by column order.\",\"include_extra_columns=true retains unmatched columns when using mode=name.\",\"In mode=position, output column names follow the first input dataset.\",\"Use Union to combine JoinData outputs when constructing left-outer, right-outer, or full joins.\"]}"
  },
  {
    "mappingKey": "@UpdateInstantMessage@",
    "registryContent": "{\"toolCode\":\"UpdateInstantMessage\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"eval_column\",\"paramType\":\"column_list\",\"required\":false,\"valueShape\":\"Comma-separated column names\"},{\"name\":\"columns\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Write back classification or status on instant messages from ListInstantMessages.\"],\"rules\":[\"Patches IM records (Teams, Line, WhatsApp) from data using eval_column and columns (classification, category, sensitivity).\",\"Side effect: updates message metadata on the messaging platform.\"]}"
  },
  {
    "mappingKey": "@UpdateProjectFiles@",
    "registryContent": "{\"toolCode\":\"UpdateProjectFiles\",\"category\":\"project\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"status\",\"paramType\":\"dropdown\",\"required\":false,\"options\":[\"new\",\"changed\",\"processed\",\"deleted\",\"failed\",\"pending\",\"approved\",\"not_approved\",\"completed\"]},{\"name\":\"extract_text\",\"paramType\":\"column\",\"required\":false},{\"name\":\"extract_json\",\"paramType\":\"column\",\"required\":false}],\"useWhen\":[\"Write processing results and status back to Project file records after Project file processing.\"],\"rules\":[\"data must retain project_id and file_id from the Project file records being updated.\",\"status optionally updates the Project file processing status.\",\"extract_text optionally identifies the input column containing extracted text to store with each Project file.\",\"extract_json optionally identifies the input column containing valid structured JSON to store with each Project file.\",\"Use pending when processed files should proceed to Project review and approval.\"]}"
  },
  {
    "mappingKey": "@UserData@",
    "registryContent": "{\"toolCode\":\"UserData\",\"category\":\"input\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":false}],\"useWhen\":[\"Receive or define a complete dataset as an input interface for a reusable Smartflow (macro/subflow).\"],\"rules\":[\"Passes the complete input dataset, including all columns and records.\",\"In a reusable Smartflow, input may be supplied by a parent RunSmartflow through smartflow_user_query overrides.\",\"UserTable can define or provide the expected tabular input structure when needed.\",\"Use UserDataColumn instead when only one selected column is required.\"]}"
  },
  {
    "mappingKey": "@UserDataColumn@",
    "registryContent": "{\"toolCode\":\"UserDataColumn\",\"category\":\"input\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"column\",\"paramType\":\"column\",\"required\":true}],\"useWhen\":[\"Receive or define a single selected column as an input interface for a reusable Smartflow (macro/subflow).\"],\"rules\":[\"Requires upstream data and a selected column.\",\"Passes only the selected column; other input columns are excluded.\",\"In a reusable Smartflow, input may be supplied by a parent RunSmartflow through smartflow_user_query overrides.\",\"Use UserData instead when the complete input dataset is required.\"]}"
  },
  {
    "mappingKey": "@UserList@",
    "registryContent": "{\"toolCode\":\"UserList\",\"category\":\"input\",\"args\":[{\"name\":\"query_list\",\"paramType\":\"multi_line_list\",\"required\":true}],\"useWhen\":[\"User-provided list turned into one row per element (JSON array in query_list).\"],\"rules\":[\"definitions must include query_list.\",\"query_list MUST be a JSON array string, e.g. \\\"[\\\\\\\"1\\\\\\\",\\\\\\\"2\\\\\\\",\\\\\\\"3\\\\\\\"]\\\".\",\"Each array element becomes one dataset row.\",\"Do NOT use newline-separated text (e.g. \\\"1\\\\n2\\\\n3\\\").\"]}"
  },
  {
    "mappingKey": "@UserProject@",
    "registryContent": "{\"toolCode\":\"UserProject\",\"category\":\"project\",\"args\":[{\"name\":\"project_id\",\"paramType\":\"project_id\",\"required\":true},{\"name\":\"process_name\",\"paramType\":\"str\",\"required\":false},{\"name\":\"project_file_id\",\"paramType\":\"str\",\"required\":false}],\"useWhen\":[\"Provide Project and process context at the beginning of a Project-integrated Smartflow.\"],\"rules\":[\"project_id identifies the Project and is required by downstream Project tools.\",\"process_name optionally identifies the Project process; when run through the Projects module, the applicable process context is provided automatically.\",\"project_file_id optionally identifies a specific Project file; when run through the Projects module, the applicable file context can be provided automatically.\",\"Use UserProject before ProjectSyncInputFiles or ProjectListWorkingFiles to provide the required Project context.\"]}"
  },
  {
    "mappingKey": "@UserQuery@",
    "registryContent": "{\"toolCode\":\"UserQuery\",\"category\":\"input\",\"args\":[{\"name\":\"query\",\"paramType\":\"multi_line\",\"required\":true,\"valueShape\":\"Multi-line text\"}],\"useWhen\":[\"Capture dynamic free-text user input for downstream AI, search, or query-driven tools.\"],\"rules\":[\"query is required; returns user-provided text for downstream tools.\",\"The output may be passed to downstream parameters that accept dynamic text input.\",\"In a reusable Smartflow, the value may be supplied by a parent RunSmartflow through smartflow_user_query overrides.\"]}"
  },
  {
    "mappingKey": "@UserTable@",
    "registryContent": "{\"toolCode\":\"UserTable\",\"category\":\"input\",\"args\":[{\"name\":\"query_table\",\"paramType\":\"input_table\",\"required\":true,\"valueShape\":\"CSV-style text with a header row followed by data rows; columns are comma-separated and rows are newline-separated.\"}],\"useWhen\":[\"Create a small structured dataset manually for mapping, lookup, category, or reference data; or define the expected tabular input structure for a reusable Smartflow (macro/subflow).\"],\"rules\":[\"query_table must be serialized as CSV-style text.\",\"The first row contains column headers; subsequent rows contain data values in the same column order.\",\"Separate columns with commas and rows with newline characters.\",\"Do not serialize query_table as a JSON array, nested array, JSON object, or list of objects.\",\"Preserve the column names and row values provided by the workflow plan.\"]}"
  },
  {
    "mappingKey": "@WriteDatabase@",
    "registryContent": "{\"toolCode\":\"WriteDatabase\",\"category\":\"output\",\"args\":[{\"name\":\"data\",\"paramType\":\"step_output\",\"required\":true},{\"name\":\"database_id\",\"paramType\":\"database_id\",\"required\":true},{\"name\":\"table_name\",\"paramType\":\"str\",\"required\":true},{\"name\":\"output_mode\",\"paramType\":\"dropdown\",\"required\":true,\"default\":\"add_to_existing\",\"options\":[\"add_to_existing\",\"replace_existing_data\",\"replace_table\",\"create_new_only\",\"update_existing_records\"]},{\"name\":\"key_columns\",\"paramType\":\"list\",\"required\":false,\"default\":[],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"},{\"name\":\"update_columns\",\"paramType\":\"list\",\"required\":false,\"default\":[],\"valueShape\":\"JSON string, e.g. \\\"[\\\\\\\"Sheet1\\\\\\\"]\\\"\"},{\"name\":\"batch_size\",\"paramType\":\"int\",\"required\":false,\"default\":2000}],\"useWhen\":[\"Write, replace, create, or update dataset records in a configured database table.\"],\"rules\":[\"database_id and table_name are required.\",\"add_to_existing appends rows to an existing table.\",\"replace_existing_data deletes existing rows but keeps the table structure, then writes the input data.\",\"replace_table drops and recreates the table from the input dataset.\",\"create_new_only creates a new table and fails if the table already exists.\",\"update_existing_records updates existing rows matched by key_columns; key_columns is required for this mode.\",\"When update_existing_records is used, empty update_columns updates all non-key columns.\",\"For existing-table modes, only matching table columns are written; extra input columns are ignored.\",\"batch_size controls the number of records written per batch.\"]}"
  }
]$sfval$;
  v_param_is_variable := FALSE;
  SELECT type INTO v_param_type
  FROM smartflow_tool_param
  WHERE smartflow_tool_id = v_tool_id AND name = v_param_name
  LIMIT 1;
  IF v_param_type IS NULL THEN
    v_param_type := 'json_input';
  END IF;
  INSERT INTO smartflow_step_tool_param (
    user_id, smartflow_pipeline_id, smartflow_step_id, smartflow_tool_id, type, name, value, is_variable, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_smartflow_step_id, v_tool_id, v_param_type, v_param_name, v_param_value, v_param_is_variable, v_user_id, v_user_id
  );

  -- Step 5: FindReplace
  v_step_name := 'Mapping registry for Agent Stage 2: Build Smartflow';
  v_step_output := 'output_7';
  v_tool_name := 'FindReplace';
  v_step_seq := 5;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1633.2969726805957, 219.23545807954878, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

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

  v_param_name := 'replace_multiple';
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

  v_param_name := 'data2';
  v_param_value := '{output_6}';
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

  -- Step 6: SelectColumn
  v_step_name := 'Select Column: Plan Only';
  v_step_output := 'output_3';
  v_tool_name := 'SelectColumn';
  v_step_seq := 6;

  SELECT id INTO STRICT v_tool_id FROM smartflow_tool WHERE tool = v_tool_name;
  RAISE NOTICE 'Creating Step %: tool=%', v_step_seq, v_tool_name;

  INSERT INTO smartflow_step (
    user_id, smartflow_pipeline_id, smartflow_tool_id, seq_no, name, status, output_name, position_x, position_y, created_by, updated_by
  )
  VALUES (
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 1878.383343725821, 219.23545807954878, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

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
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 2177.1627546539275, 219.23545807954878, v_user_id, v_user_id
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
- Do not reference another Smartflow step or dataset inside an expression.
- For ApplyFormula, follow the mapped formula_table contract.
- Use type="auto" unless another supported type is explicitly required.

AI PROMPTS

- Treat Stage 1 AI wording as business intent only.
- Build final prompts according to the mapped AI-tool registry.
- Runtime prompt placeholders and workflow references are different mechanisms.
- Use only exact placeholders supported by the mapped registry.
- Do not derive placeholders from columnsUsed, columnsCreated, field names, or outputName values.
- For AiLlmQuery, after mapping data/query/data2, insert the registry-required runtime placeholders {{dataset}}, {{query}}, and {{other}} as applicable.
- Supplying data/query/data2 without its required prompt placeholder is invalid.
- When an AI context argument is supplied dynamically from a planned upstream step, preserve that exact upstream reference in the toolParam while also including the corresponding registry-required runtime placeholder in the AI prompt.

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
15. Every final expression is canonicalized with the EXPRESSION REFERENCE and preserves Stage 1 business conditions.
16. Required planned branches and final outputs are preserved.
17. For AiLlmQuery, data/query/data2 require their corresponding {{dataset}}/{{query}}/{{other}} prompt placeholders.
18. No unplanned technical optimization, normalization, or workflow redesign has been introduced.

If a check fails, silently apply the smallest correction required before returning.

WORKFLOW PLAN AND MAPPED SELECTED TOOL REGISTRY:
{dataset}

EXPRESSION REFERENCE:
{smartflow_expression_reference}

SMARTFLOW JSON SCHEMA:
{smartflow_pipeline_schema}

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

  v_param_name := 'model';
  v_param_value := 'qwen3.7-plus';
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
    v_user_id, v_smartflow_pipeline_id, v_tool_id, v_step_seq, v_step_name, 'active', v_step_output, 2525.2404470864276, 219.23545807954878, v_user_id, v_user_id
  )
  RETURNING id INTO v_smartflow_step_id;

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
