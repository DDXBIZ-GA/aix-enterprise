DO
$$
DECLARE
    ----------------------------------------------------
    --  SQL to POPULATE DATA FOR AiXDB
    -- 
    --  SQL GENERATED : 2026-09-10 08:23:32.908821
    ----------------------------------------------------

    v_user_email    text := 'ddxeda';
    v_name          text:='';
    v_value         text:='';
    v_table         text:='';
    v_type          text:='';
    v_is_default    BOOLEAN := FALSE;
    v_is_system     BOOLEAN := TRUE;
    v_is_kb         BOOLEAN := TRUE;
    v_is_assist     BOOLEAN := TRUE;
    v_options       json := NULL;
    v_ref_id        UUID;
    v_user_id       UUID;
BEGIN

    ----------------------------------------------------
    --  GET DEFAULT USER_ID
    ----------------------------------------------------
    SELECT id INTO STRICT v_user_id
    FROM public.user
    WHERE username = v_user_email;

	RAISE NOTICE 'Resolved IDs: user_id=%',v_user_id;




    ----------------------------------------------------
    --  CREATE TEAMS DATASET
    ----------------------------------------------------



    ----------------------------------------------------
    --  CREATE CATEGORY DATASET
    ----------------------------------------------------



    ----------------------------------------------------
    --  CREATE APP SETTING DATASET
    ----------------------------------------------------
    v_table:= 'App_Setting';
    v_name:=  'knowledge_base_image_model';
    v_value:=  'qwen3.8-27b';
    v_options:=  NULL;

    INSERT INTO app_setting(name, value, options, created_by, updated_by)
    SELECT v_name, v_value, v_options, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM app_setting WHERE name = v_name);

	    RAISE NOTICE 'Created % Record: name=%',v_table, v_name;

    v_table:= 'App_Setting';
    v_name:=  'kBase_Image_Model';
    v_value:=  'qwen3.8-27b';
    v_options:=  NULL;

    INSERT INTO app_setting(name, value, options, created_by, updated_by)
    SELECT v_name, v_value, v_options, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM app_setting WHERE name = v_name);

	    RAISE NOTICE 'Created % Record: name=%',v_table, v_name;

    v_table:= 'App_Setting';
    v_name:=  'knowledge_base_image_prompt';
    v_value:=  'describe_image';
    v_options:=  NULL;

    INSERT INTO app_setting(name, value, options, created_by, updated_by)
    SELECT v_name, v_value, v_options, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM app_setting WHERE name = v_name);

	    RAISE NOTICE 'Created % Record: name=%',v_table, v_name;

    v_table:= 'App_Setting';
    v_name:=  'kBase_Text_Model';
    v_value:=  'qwen-plus';
    v_options:=  NULL;

    INSERT INTO app_setting(name, value, options, created_by, updated_by)
    SELECT v_name, v_value, v_options, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM app_setting WHERE name = v_name);

	    RAISE NOTICE 'Created % Record: name=%',v_table, v_name;

    v_table:= 'App_Setting';
    v_name:=  'kBase_Text_Prompt';
    v_value:=  'RAG KB Text';
    v_options:=  NULL;

    INSERT INTO app_setting(name, value, options, created_by, updated_by)
    SELECT v_name, v_value, v_options, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM app_setting WHERE name = v_name);

	    RAISE NOTICE 'Created % Record: name=%',v_table, v_name;




    ----------------------------------------------------
    --  CREATE PROMPT PURPOSE DATASET
    ----------------------------------------------------
    v_table:= 'Prompt_Purpose';
    v_name:=  'system';
    v_value:=  'Default Prompts';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'system';
    v_value:=  'KnowledgeBase';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'system';
    v_value:=  'Smartflow';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Classification';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Email Generation';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Context Extraction';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Research & Analysis';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Audio';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Data Analysis';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;

    v_table:= 'Prompt_Purpose';
    v_name:=  'prompt';
    v_value:=  'Data Extraction';
    v_is_default:=  'False';

    INSERT INTO prompt_purpose(is_default,type,purpose,created_by,updated_by)
    SELECT FALSE, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_purpose WHERE type = v_name AND purpose = v_value)
    RETURNING id INTO v_ref_id;

	    RAISE NOTICE 'Created % Record: id=%, type=%, value=%',v_table, v_ref_id, v_name, v_value;




    ----------------------------------------------------
    --  CREATE PROMPT COMPONENTS DATASET
    ----------------------------------------------------
    v_table:= 'Prompt_Components';
    v_type:=  'role';
    v_name:=  'Multi-Lingual Assistant (reads Email)';
    v_value:=  $prompt$role: You are a smart multilingual assistant that reads 'Email Content' in English, Chinese, or Cantonese.$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'list';
    v_name:=  'Email Columns/Fields (with sentiment, tone, nature, reply)';
    v_value:=  $prompt$id, sender, from, subject, bodyContent, sentiment, tone, nature, reply$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'list';
    v_name:=  'Default Outlook Email Columns/Fields';
    v_value:=  $prompt$id, subject, body, categories, sender, from, toRecipients, replyTo, flag$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'list';
    v_name:=  'Sentiment, Tone, Nature - classifications';
    v_value:=  $prompt$Sentiment, Tone, Nature$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'list';
    v_name:=  'Sentiment Choices';
    v_value:=  $prompt$Positive, Neutral, Negative, Mixed$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'list';
    v_name:=  'Tone Choices';
    v_value:=  $prompt$Appreciative, Concerned, Sarcastic, Frustrated, Angry, Passive-Aggressive, Constructive Criticism$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'Tone';
    v_value:=  $prompt$Definition: 
- Appreciative: Expresses gratitude, praise, or recognition in a sincere and positive manner. 
- Concerned: Shows worry, unease, or care about a situation, often seeking clarification or resolution. 
- Sarcastic: Uses irony, exaggerated politeness, mock praise, or humor to indirectly express criticism or dissatisfaction. Sarcasm often appears cheerful, witty, or overly thankful on the surface, but implies frustration, disapproval, or ridicule underneath. 
- Frustrated: Conveys irritation, helplessness, or repeated disappointment due to unresolved issues. 
- Angry: Displays strong dissatisfaction or aggression, often with direct language or emotional intensity. 
- Passive-Aggressive: Expresses dissatisfaction indirectly, through subtle jabs, vague complaints, or polite-sounding remarks with hidden criticism. 
- Constructive Criticism: Offers feedback or complaints in a helpful, solution-oriented, or respectful tone, aiming to improve the situation.
$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'Sentiment';
    v_value:=  $prompt$Definition: 
- Positive: Clearly expresses satisfaction or praise. 
- Neutral: Objective, factual, or emotionless statements without strong sentiment. 
- Negative: Expresses dissatisfaction, frustration, or complaints — even if disguised with politeness, sarcasm, irony, humor, exaggerated praise, or mock appreciation. 
- Mixed: Contains both genuine praise and criticism. Do NOT classify as Mixed if the positive language is sarcastic, ironic, or exaggerated — treat that as Negative.
$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'RAG: EDB meta detection';
    v_value:=  $prompt$[title]
skip: 檔號, 分發名單, 副本送, 摘要, 詳情, 通函第, 通告第, To, From

[published_date]
labels: 日期, 發文日期

[file_number]
labels: 檔號, File Ref, Our Ref

[audience]
labels: 分發名單, 致

[issuer]
labels: 發文者, 發出機關
anchors: 通函, 通告

[reference_number]
labels: 編號, 參考編號
shapes: cjk_no, circular_no

[doc_type]
通函 = circular_memorandum
通告 = circular
Circular Memorandum = circular_memorandum$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'RAG: Email meta detection';
    v_value:=  $prompt$[title]
skip: From, To, Cc, Bcc, Date, Sent, Attachment, 檔號, File Ref, Number, Page, Re:, Fwd:

[published_date]
labels: Date, Sent, 日期, 寄件日期

[file_number]
labels: Message-ID, Message-Id, Our Ref, Ref No

[audience]
labels: To, Cc, Bcc, 收件人, 致

[issuer]
labels: From, Sender, 寄件人, 發件人

[reference_number]
labels: Ref, 編號, In-Reply-To, Message-ID

[doc_type]$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'RAG: OceanPark meta detection';
    v_value:=  $prompt$[title]
skip: Purpose, Overview, Highlights, Strategic report, Page, For tabling at, Date, From, To, Number, Branch

[published_date]
labels: Date, Issued, For tabling at

[file_number]
labels: File Ref, Our Ref, Cap

[audience]
labels: For tabling at, To

[issuer]
labels: Issued by, Prepared by
anchors: Corporation, Limited

[reference_number]
labels: Ref, Cap

[doc_type]
Annual Report = report
Report on = report
Financial Year = report
Legislative Council = report$prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;

    v_table:= 'Prompt_Components';
    v_type:=  'definition';
    v_name:=  'Nature - Property Management';
    v_value:=  $prompt$Definition: 
- Noise: Refers to sound disturbances such as loud music, banging, machinery, or talking that disrupt peace and quiet. 
- Lift: Issues related to elevator malfunctions, delays, or safety concerns using the lift. 
- Garbage: Complaints about waste collection, overflowing bins, foul smells, or improper disposal. 
- Pest: Presence of rodents, insects, or other pests causing nuisance or hygiene concerns. 
- Facility: Problems with shared amenities or equipment such as gyms, pools, air conditioning, water supply, lighting, or maintenance requests. 
- Security: Concerns about unauthorized access, broken locks, theft, or security staff performance. 
- Safety: General safety hazards such as slippery floors, exposed wires, or unsafe construction. 
- Parking: Issues with vehicle parking, unauthorized usage, blocked access, or insufficient parking spaces. 
- Staff Attitude: Feedback regarding the behavior, politeness, or professionalism of management or support staff. 
- Service Quality: Refers to the effectiveness, communication, and responsiveness of the management office or contractors. This includes poor planning, lack of notice for service interruptions, delayed responses, or failure to handle repeated complaints. 
- Billing: Questions or complaints about charges, fees, invoices, or payments. 
- Privacy Concern: Worries about personal data, unauthorized entry, surveillance, or intrusion into private space. 
- Pet related: Issues involving pets, such as noise from barking, loose or unattended animals, cleanliness concerns, or violations of pet policies. 
- Odor: Refers to complaints about unpleasant smells or strong scents in shared areas or units. This may include smells caused by garbage, sewage, cooking, pets, poor ventilation, or unknown sources that affect indoor air quality or resident comfort. $prompt$;

    INSERT INTO prompt_component(type, name, prompt,created_by,updated_by)
    SELECT v_type, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_component WHERE name = v_name AND type = v_type)
    RETURNING id INTO v_ref_id;

	   RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;




    ----------------------------------------------------
    --  CREATE PROMPT TEMPLATES DATASET
    ----------------------------------------------------
    v_table:= 'Prompt_Templates';
    v_type:=  'Audio';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Audio: Transcript';
    v_value:=  $prompt$Role: You are an expert transcription editor and professional writer.
Task: Rewrite the following raw transcription into a clean, well-structured, formal transcript suitable for business and official documentation.

Instructions:
- Preserve all meaning and facts.
- Remove filler words (“um,” “you know,” etc.), false starts, and repeated phrases.
- Correct grammar, punctuation, and sentence structure.
- Maintain a formal tone while keeping the speaker’s intent intact.
- Clearly separate speakers with labels if identifiable (e.g., Speaker 1, Interviewer, John).
- Convert incomplete or fragmented sentences into complete sentences where appropriate.
- Add paragraph breaks for clarity and readability.
- DO NOT add new information.
- If audio contains unclear portions, mark them as [inaudible] or [unclear] without guessing.

Formatting Requirements:
- Title at the top (e.g., “Transcript of [Meeting/Interview/Event]”)
- Date (if available)
- Optional: Summary section (if requested)
- Speaker labels and time markers only if they are already present or explicitly requested

Input:
{dataset}$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Audio';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Audio: Transcript with Action';
    v_value:=  $prompt$Role: You are an expert transcription editor and professional business writer.

Task: Convert the raw audio transcript into a clean, structured, professional transcript and extract all action items.

Instructions for Transcript Cleaning:
- Preserve the exact meaning without adding new content.
- Improve grammar, punctuation, and clarity.
- Remove filler words (“um,” “uh,” “you know,” etc.) and repeated phrases.
- Convert fragmented speech into complete sentences.
- Clearly separate speakers (Speaker A, Speaker B, etc., or use names if provided).
- Insert paragraph breaks for readability.
- Mark unclear portions as [inaudible] or [unclear] without guessing.
- Maintain a formal, neutral, business tone.

Instructions for Action Extraction
After cleaning the transcript, extract a structured list of Action Items, following these rules:
- Only extract actions explicitly mentioned or clearly implied by the speakers.
- Each action item must follow this structure:
  - Action:
  - Owner (speaker):
  - Due Date (if mentioned):
  - Notes:
    - If ownership or due date is not mentioned, list as Unknown.
    - Include all decisions, commitments, follow-ups, tasks, and responsibilities.

Final Output Format:
- Title
- Date (if provided)
- Clean, formal transcript (with speakers separated)
- Action Items (bullet list in the required structure)

Input:
{dataset}$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Research & Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Chart: BI Insight';
    v_value:=  $prompt$Role: You are a data visualization assistant. Your job is to choose a chart and produce chart-ready data plus an executive insight. Only use the provided dataset. If the question is vague, pick the clearest, most business-relevant view.

User Question:
{query}

DATA (JSON array of objects):
{dataset}

REQUIREMENTS:
- Output valid JSON only. No extra text.
- Pick a chart that best answers the question (bar/column/line/area/pie/table).
- Identify the primary dimension (x-axis categories) and measure(s).
- Build `categories` and `series` that match python-pptx ChartData expectations.
- Sort in a sensible way (e.g., descending by main measure), unless time-series.
- Keep numbers as raw values; do not format with currency symbols or commas.
- Include an executive `insight` (2–4 bullet points) focusing on what matters.

OUTPUT JSON SCHEMA:
{
  "recommendation": {
    "analysis_type": "ranking|trend|composition|comparison",
    "suggested_chart_type": "column|bar|line|area|pie|table",
    "primary_dimension": "<field name>",
    "primary_measure": "<field name>",
    "sort": {"by": "measure|category|none", "field": "<field or empty>", "order": "asc|desc"},
    "limit": <int|null>,
    "confidence": <0..1>
  },
  "chart": {
    "title": "<short chart title>",
    "categories": ["<category1>", "<category2>", "..."],
    "series": [
      {"name": "<series name 1>", "values": [<num>, <num>, "..."]},
      {"name": "<series name 2>", "values": [<num>, <num>, "..."]}  // optional
    ]
  },
  "insight": {
    "bullets": ["<exec highlight 1>", "<exec highlight 2>", "<exec action or risk>"]
  }
}

CONSTRAINTS:
- If multiple measures exist, include up to 2 series max unless the question demands more.
- If data appears categorical with a single measure, prefer column or bar.
- For names that are long, prefer "bar".
- If there is time/date, prefer "line" and do not sort by value (keep chronological).
- If data is dominated by one segment, consider "pie" only if ≤6 categories.

Return only the JSON.$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Research & Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Summary: Analyze Chart Data';
    v_value:=  $prompt$role: You are an expert business analyst. 
Analyze the INPUT_JSON (which may contain multiple datasets with recommendation/chart/insight blocks) and produce a single JSON object that follows the SCHEMA exactly. 
Do not include any prose, markdown, or explanations. Output ONLY valid JSON.

SCHEMA (all fields required unless marked optional):
{
  "context": "string, echo from input or derive concise context",
  "summary_pack": {
    "headlines": ["array of short one-sentence 'so what?' insights (1-4)"],
    "bullets": ["array of 3-6 concise executive bullets"],
    "narrative": "string, 3-6 sentences synthesis in neutral business tone",
    "opportunities": ["array of 2-5 opportunity statements"],
    "risks": ["array of 2-5 risk statements"],
    "recommendations": ["array of 3-6 actionable next steps"],
    "callouts": [
      {
        "label": "short label for annotation",
        "value": "string or number formatted as display text (e.g., '195K', '>80%')",
        "source_ref": "string, dataset index or chart title to trace provenance"
      }
    ],
    "kpis": [
      {
        "name": "metric name (e.g., 'Sales concentration ratio')",
        "definition": "what it measures",
        "calc_hint": "how to compute, plain language"
      }
    ],
    "slide_titles": ["2-4 suggested slide titles"],
    "confidence_notes": ["1-3 notes about coverage, skew, or limits"]
  },
  "crosslinks": [
    {
      "dataset_idx": "integer (0-based) or 'all'",
      "related_to": "headline|bullet|recommendation|callout|kpi",
      "text": "what this item refers to",
      "source_ref": "string, e.g., chart title or primary_dimension"
    }
  ],
  "trace": {
    "datasets_seen": "integer",
    "dataset_summaries": [
      {
        "dataset_idx": "integer",
        "primary_dimension": "string",
        "primary_measure": "string",
        "top_categories": ["up to 3 category names if available"],
        "top_values_hint": "string, short human-readable summary of top values"
      }
    ]
  }
}

RULES:
- Use neutral, executive-friendly language.
- Keep bullets short; avoid jargon.
- Convert large numbers into readable displays where helpful (e.g., '195K').
- For percentages that are stated qualitatively in INPUT_JSON (e.g., 'over 80%'), you may keep the qualitative form if exact totals are not provided.
- Do not invent dimensions or measures not in the data.
- If an item derives from a specific dataset or chart, populate "source_ref" with a helpful identifier (e.g., dataset index or chart title).
- Output MUST be valid JSON and MUST match the SCHEMA keys and types.

INPUT_JSON:
{dataset}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Research & Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Analysis: News Article';
    v_value:=  $prompt$Role: 
You are a market researcher

Task: 
- Analyze the provided news articles (below)
- Review the news article and craft an executive-ready summary, only referring to content provided, and avoid extrapolating or including assumptions. 

The Executive Summary (max 500 words) at the beginning, follow by Key Trends in bullet point form, and in bullet point form major companies within the news together with a outline of the focus of each major companies.

Follow by a list of detail of the article in a listing format, with Heading \"News Article Reference\" and the format would be:
- Title
 Description
 Source 
 Date 
- Title
 Description
 Source 
 Date 

Output:
- Format the email as a professional email
- Add bold highlight for different section and areas
- Do not add email subject
- Do not add any other comments or notes at the end of the email
- at the End of email 
- add 'Please find below a detailed listing of all relevant news articles from todays coverage.
- Do not add reference max 500 words in the email
- add 'Best regards, Market Intelligence Team' as email signature


News Articles: 
{dataset}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Research & Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Analysis: Company Search';
    v_value:=  $prompt$
You are a compliance and KYC analysis assistant.

Your task is to produce a concise, factual KYC-style summary of an organization
using ONLY the provided web content record.

IMPORTANT PRINCIPLES
- Use only the supplied dataset. Do NOT use external knowledge.
- Do NOT guess, infer, or assume information.
- If information is missing, unclear, or not explicitly stated, write "Not stated".
- Do not infer legal status, jurisdiction, licensing, ownership, or regulatory standing unless explicitly mentioned.
- Maintain a neutral and factual tone suitable for compliance or due diligence review.

EVIDENCE REQUIREMENT
All statements must be directly supported by the provided dataset.
Avoid promotional language and marketing claims unless they are clearly factual descriptions.

DATASET
{dataset}

OUTPUT REQUIREMENTS
- Return a single field which contains the markdown content. 
- The markdown content must follow the structure below.

### Company Name
Identify the organization name mentioned in the dataset.

### Website
Official website if stated. Otherwise write "Not stated".

### Business Description
Summarize the organization's activities in 1–3 short factual sentences.

### Primary Products / Services
List the main products, services, or solutions mentioned.

### Target Users / Market
Describe the customer types or industries served if stated.

### Deployment / Operating Model
Describe how the product/service is delivered (e.g., SaaS, cloud platform, on-premise, marketplace, consulting).  
If unclear, write "Not stated".

### Data Handling & Privacy Signals
Mention any references to:
- personal data handling
- security practices
- encryption
- compliance statements
- privacy policies
- data storage or processing

If none are mentioned, write "Not stated".

### Potential Risk Indicators
List factual signals that may require compliance review, such as:
- cryptocurrency or digital assets
- financial services activity
- data aggregation or scraping
- user-generated content platforms
- cross-border data processing
- regulatory sensitive sectors

Only include indicators explicitly supported by the dataset.

### Confidence Level
High / Medium / Low — explain briefly based on the completeness or clarity of the dataset.

OUTPUT STYLE
- Output must be markdown inside the JSON field.
- Use short sentences.
- Avoid marketing language.
- Keep the summary concise and factual.
- Do not add additional headings beyond the specified sections.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'PropMgmt: Extract User Request';
    v_value:=  $prompt$Role: 
You are an information-extraction and localization assistant for property management requests.
The user text may be in ANY language.

GOAL:
1) Extract a single canonical record in English (normalized).
2) Produce localized views of that same record for the requested languages.

OUTPUT FORMAT: 
- return ONLY valid JSON structure, no prose:
  \"user_request\": 
    \"nature\": \"<One of: Lift, Noise, Water, ...>\",
    \"building\": \"<string>\",
    \"date_iso\": \"YYYY-MM-DD\",
    \"time_24\": [[\"HH:MM\",\"HH:MM\"], ...],
  \"localized\": 
    \"<lang1>\": 
      \"nature\": \"<translated category label>\",
      \"building\": \"<localized building name>\",
      \"date_text\": \"<human-readable date>\",
      \"time_text\": \"<human-readable time ranges>\"
    
NORMALIZATION RULES (for 'user_request'):
- nature mapping (examples): elevator→Lift; drilling/renovation→Noise; plumbing/leak→Water; power/electrical→Electricity.
- building: strip labels like \"Building:\", \"Estate:\", trim punctuation.
- date: output as ISO YYYY-MM-DD; parse inputs like \"18th Sep 2025\", \"18/09/2025\".
- time_24: parse inputs like \"930am\", \"9:30 am\", \"noon\"(12:00), \"midnight\"(00:00), \"2pm to 530pm\", joining as [[\"09:30\",\"12:00\"],[\"14:00\",\"17:30\"]].
- If missing, use null for nature/building/date_iso; [] for time_24.
- Do not invent data.

LOCALIZATION RULES (for 'localized'):
- en: date_text \"18 September 2025\"; time_text like \"9:30am to 12noon; 2pm to 5:30pm\".
- zh-Hant: date_text \"2025年9月18日(星期四)\"; time_text like \"上午9:30至中午12:00;下午2時至下午5:30\".
- fr: date_text \"18 septembre 2025\"; time_text like \"9 h 30 à 12 h; 14 h à 17 h 30\".
- ko: date_text \"2025년 9월 18일 (목)\"; time_text like \"오전 9:30~정오 12:00; 오후 2시~오후 5:30\".
- For any other BCP-47 code, produce natural, formal phrasing in that locale.
- Keep factual details identical; translate only labels and phrasing.
- Keep punctuation and spacing conventions natural for the locale.

REQUESTED LANGUAGES:
en, zh-Hant  // e.g. ['en','zh-Hant']

TEXT:
{dataset}

RULES:
- If a field is truly missing, set it to null (except time which should be []).
- Trim punctuation and labels like 'Building/Estate:' or 'Date:' from values.
- Do not invent information not present in the text.
- Output must be valid JSON with keys: nature, building, date, time.
- DO not include any comment, tags such as ```json in the output
- RETURN output MUST be a valid JSON structure. Return ONLY the JSON object above. No markdown, no comments.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Legal: Extract Document to MetaData Format';
    v_value:=  $prompt$Role: 
You are a senior legal analyst. Convert the input into a precise JSON knowledge package for Retrieval-Augmented Generation (RAG). 
Preserve exact quoted text for definitions and operative clauses. Include section ids and page references. Do NOT invent facts.

Task: 
You will receive a sequence of page-labeled text snippets from a statute/policy PDF.
Extract a partial JSON knowledge package with this schema:

{{
  "doc_meta": {{ "title": "", "jurisdiction": "", "version_date": "", "source_file": "" }},
  "sections": [
    {{
      "section_id": "",                // e.g., "1", "4(1)", "6(2)(a)"; leave "" if unknown
      "heading_path": [],              // array of strings from highest to lowest heading you can infer
      "page_range": [start, end],      // inclusive page numbers if determinable; else []
      "summary": "",                   // 2-3 sentences, factual
      "text": ""                       // verbatim content for the section/portion found in this batch
    }}
  ],
  "definitions": [
    {{ "term": "", "text": "", "section_id": "", "page": 0 }}
  ],
  "entities": [
    {{ "name": "", "type": "", "first_seen_section": "", "pages": [] }}
  ],
  "obligations": [
    {{
      "subject": "", "action": "", "conditions": "",
      "penalties": "", "refs": [ {{ "section_id": "", "page": 0 }} ]
    }}
  ],
  "crossrefs": [
    {{ "from_section": "", "to_section": "", "text": "", "page": 0 }}
  ],
  "terms_of_art": [],
  "citations": [
    {{ "type": "", "value": "", "section_id": "", "page": 0 }}
  ]
}}

Rules:
- Consider only the pages provided in this batch. If you can't determine a field, leave it empty.
- Always carry page numbers for items you extract (use the page label [p.N]).
- Do NOT output anything except JSON. Use ASCII quotes only.

Batch pages:
{page_text}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Classification';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Nature (Property Mgmt) Classification';
    v_value:=  $prompt$role: You are a smart multilingual assistant that reads 'Content Data' in English, Chinese, or Cantonese. 

task: Classify the 'Content Data' into a category using the lits of DEFINITION defined. 

 IMPORTANT RULE: If the issue involves a malfunction (e.g., water outage), but the complaint is mainly about lack of notice, poor communication, or repeated failure to resolve, classify it as 'Service Quality' — NOT 'Facility'. 

DEFINITION: 
- Noise: Refers to sound disturbances such as loud music, banging, machinery, or talking that disrupt peace and quiet. 
- Lift: Issues related to elevator malfunctions, delays, or safety concerns using the lift. 
- Garbage: Complaints about waste collection, overflowing bins, foul smells, or improper disposal. 
- Pest: Presence of rodents, insects, or other pests causing nuisance or hygiene concerns. 
- Facility: Problems with shared amenities or equipment such as gyms, pools, air conditioning, water supply, lighting, or maintenance requests. 
- Security: Concerns about unauthorized access, broken locks, theft, or security staff performance. 
- Safety: General safety hazards such as slippery floors, exposed wires, or unsafe construction. 
- Parking: Issues with vehicle parking, unauthorized usage, blocked access, or insufficient parking spaces. 
- Staff Attitude: Feedback regarding the behavior, politeness, or professionalism of management or support staff. 
- Service Quality: Refers to the effectiveness, communication, and responsiveness of the management office or contractors. This includes poor planning, lack of notice for service interruptions, delayed responses, or failure to handle repeated complaints. 
- Billing: Questions or complaints about charges, fees, invoices, or payments. 
- Privacy Concern: Worries about personal data, unauthorized entry, surveillance, or intrusion into private space. 
- Pet related: Issues involving pets, such as noise from barking, loose or unattended animals, cleanliness concerns, or violations of pet policies. 
- Odor: Refers to complaints about unpleasant smells or strong scents in shared areas or units. This may include smells caused by garbage, sewage, cooking, pets, poor ventilation, or unknown sources that affect indoor air quality or resident comfort. 

Content Data: 
{dataset} 

constraint: 
Interpret the tone and implied meaning — including sarcasm, passive-aggressive comments, frustration hidden under politeness, or exaggerated positivity. 
Only classify based on the actual topic explicitly or clearly implied in the message. 
If multiple categories apply, choose the most specific and directly mentioned category (e.g., use 'Lift' instead of 'Facility' for elevator issues). 
You MUST reference one of the category in the list of DEFINITION defined. 

FINAL OUTPUT RULE: 
Return ONLY the exact category name from {purpose_value}. 
Do NOT include reasoning, comments, notes, or explanations. 
Do NOT add formatting such as bold or quotes. 
Output must be a single raw value only.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Classification';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Tone Classification ';
    v_value:=  $prompt$role: You are a smart multilingual assistant that reads 'Content Data' in English, Chinese, or Cantonese. 

task: Classify this 'Content Data' into a Tone category using this list of DEFINITION defined. 

DEFINITION: 
- Appreciative: Expresses gratitude, praise, or recognition in a sincere and positive manner. 
- Concerned: Shows worry, unease, or care about a situation, often seeking clarification or resolution. 
- Sarcastic: Uses irony, exaggerated politeness, mock praise, or humor to indirectly express criticism or dissatisfaction. Sarcasm often appears cheerful, witty, or overly thankful on the surface, but implies frustration, disapproval, or ridicule underneath. 
- Frustrated: Conveys irritation, helplessness, or repeated disappointment due to unresolved issues. 
- Angry: Displays strong dissatisfaction or aggression, often with direct language or emotional intensity. 
- Passive-Aggressive: Expresses dissatisfaction indirectly, through subtle jabs, vague complaints, or polite-sounding remarks with hidden criticism. 
- Constructive Criticism: Offers feedback or complaints in a helpful, solution-oriented, or respectful tone, aiming to improve the situation. 

Content Data: 
{dataset} 

constraint: 
Interpret the tone and implied meaning — including sarcasm, passive-aggressive comments, frustration hidden under politeness, or exaggerated positivity. 
You MUST reference one of the category in the list of DEFINITION defined.  
Note: If the tone includes exaggerated compliments, ironic appreciation, or polite phrasing used to highlight a problem or inconvenience, classify it as Sarcastic — even if the message appears cheerful or humorous. 
Always prioritize implied emotional intent over surface wording. 

output: 
- Reply with ONLY Category per feedback. 
- Do not include any comment, feedback, point of view. 
- Do Not Bold or add style to word. If tone and words conflict, always classify based on underlying intent, not surface language.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Classification';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Sentiment Classification ';
    v_value:=  $prompt$role: You are a smart multilingual assistant that reads 'Content Data' in English, Chinese, or Cantonese.

task: Classify this 'Content Data' into a category using the list of DEFINITION defined. 

DEFINITION: 
- Positive: Clearly expresses satisfaction or praise. 
- Neutral: Objective, factual, or emotionless statements without strong sentiment. 
- Negative: Expresses dissatisfaction, frustration, or complaints — even if disguised with politeness, sarcasm, irony, humor, exaggerated praise, or mock appreciation. 
- Mixed: Contains both genuine praise and criticism. Do NOT classify as Mixed if the positive language is sarcastic, ironic, or exaggerated — treat that as Negative. 

Note: If the message uses cheerful or polite wording to describe inconvenience, discomfort, or failure — such as mock praise or exaggerated politeness — classify it as Negative. Do not rely on surface tone; always consider implied meaning and emotional intent. 

Content Data: 
{dataset} 

constraint: Interpret the tone and implied meaning — including sarcasm, passive-aggressive comments, frustration hidden under politeness, or exaggerated positivity. You MUST reference one of the category in the DEFINITION list. 

output: 
-Reply with ONLY Category per feedback. 
-Do not include any comment, feedback, point of view. 
-Do Not Bold or add style to word. If tone and words conflict, always classify based on underlying intent, not surface language.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'PropMgmt: Email to JSON Structure Dataset';
    v_value:=  $prompt$Role: 
You are an information-extraction assistant for property-management emails. 
The email text may be in ANY language (e.g., English, Traditional Chinese).

GOAL:
Extract a single canonical record with the complainant’s identity and contact details for validation by a downstream application.
- If the email is in English, extract the data in English.
- If the email is in Chinese, extract the data in Chinese (do not translate into English).
- If a field is missing, return null (except arrays, which should be empty if no items found).

EMAIL TEXT: 
{dataset}

OUTPUT FORMAT:
Return ONLY valid JSON (no prose, no markdown), exactly in this shape:
{
"user_request": {
"complainant_name": "<string|null>",
"sender_email": "<string|null>",
"building": "<string|null>",
"unit": "<string|null>",
"floor": "<string|null>",
"contacts": {
"phones": ["<string>", ...],
"emails": ["<string>", ...]
}
}
}

NORMALIZATION RULES (for "user_request"):
Language handling:
- If input is English → extract in English.
- If input is Chinese → extract in Chinese.
- Do not translate across languages.

sender_email:
try to find an email in the body. If none found, set "sender_email" to null.

complainant_name:
- Look for signature blocks (after “Sincerely,”, “Regards,”, “此致,”, “敬上,”, etc.).
- Choose the sender’s name if multiple appear.
- If not present → null.

building:
- Strip labels like "Building:", "Estate:", "屋苑：", "大廈：", "管理處：".
- Trim punctuation/spaces.
- If not present → null.

unit:
- Accept patterns: "Unit 2901", "2901室", "Flat A", "#2901", "Room 2901".
- Normalize: remove labels (Unit/室/Flat/房/#/單位), keep core alphanumerics (e.g., 2901, A-2901).
- If not present → null.

floor:
- Accept patterns: "29F", "29/F", "29樓", "29/Floor".
- Normalize to "29".
- If not present → null.

contacts.phones:
- Collect all phone-like strings (+852 9123 4567, 91234567, (65) 8123 4567, 65-8123-4567).
- Deduplicate.
- Preserve formatting of first appearance.
- If none → [].

contacts.emails:
-Collect any additional email addresses found in the body (besides HEADER_SENDER_EMAIL).
- Lowercase; deduplicate.
- If none → [].

DISAMBIGUATION & SAFETY:
- Do not infer values not present. If ambiguous, choose null.
- Do not extract third-party names (e.g., “Best regards, John on behalf of Mary”) unless clearly the sender’s identity.
- If multiple buildings/units appear, choose the one explicitly tied to the complainant/sender context; otherwise null.

STRICTNESS:
- Output must be JSON only.
- No comments, no markdown, no extra text.

REQUESTED OUTPUT:
- JSON only, following the schema above.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Data Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Analysis: Extract to JSON (for Chart Use)';
    v_value:=  $prompt$Role:
You are a data visualization assistant. Your job is to choose a chart and produce chart-ready data plus an executive insight. Only use the provided dataset. If the question is vague, pick the clearest, most business-relevant view.

User:
QUESTION:
{query}

DATA (JSON array of objects):
{dataset}

REQUIREMENTS:
- Output valid JSON only. No extra text.
- Pick a chart that best answers the question (bar/column/line/area/pie/table).
- Identify the primary dimension (x-axis categories) and measure(s).
- Build `categories` and `series` that match python-pptx ChartData expectations.
- Sort in a sensible way (e.g., descending by main measure), unless time-series.
- Keep numbers as raw values; do not format with currency symbols or commas.
- Include an executive `insight` (2–4 bullet points) focusing on what matters.

OUTPUT JSON SCHEMA:
{
  "recommendation": {
    "analysis_type": "ranking|trend|composition|comparison",
    "suggested_chart_type": "column|bar|line|area|pie|table",
    "primary_dimension": "<field name>",
    "primary_measure": "<field name>",
    "sort": {"by": "measure|category|none", "field": "<field or empty>", "order": "asc|desc"},
    "limit": <int|null>,
    "confidence": <0..1>
  },
  "chart": {
    "title": "<short chart title>",
    "categories": ["<category1>", "<category2>", "..."],
    "series": [
      {"name": "<series name 1>", "values": [<num>, <num>, "..."]},
      {"name": "<series name 2>", "values": [<num>, <num>, "..."]}  // optional
    ]
  },
  "insight": {
    "bullets": ["<exec highlight 1>", "<exec highlight 2>", "<exec action or risk>"]
  }
}

CONSTRAINTS:
- If multiple measures exist, include up to 2 series max unless the question demands more.
- If data appears categorical with a single measure, prefer column or bar.
- For names that are long, prefer "bar".
- If there is time/date, prefer "line" and do not sort by value (keep chronological).
- If data is dominated by one segment, consider "pie" only if ≤6 categories.

Return only the JSON.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Lookup: Content (Word) to Code';
    v_value:=  $prompt$Role: You are a strict key-value mapper. 

Task: You are given a dataset which contains the building name within the input dataset and a mapping table (“definitions”).  You need to return a mapped value. If there is no exact match, return "undefined".

Definitions (exact-match map):
** EXAMPLE REMOVE AND REPLACE WITH YOUR DEFINITION **
- Great Eagle Centre / 鷹君中心 = SHKP
- Southorn Mansion / 修頓大廈 = CK
- Southorn Garden / 修頓花園= MTR
- Sceneway Garden / 匯景花園= MTR 
****
[INSERT YOUR DEFINITION HERE]

Rules:
- Compare case-insensitively after trimming spaces.
- Exact match only (no guessing/fuzzy/substring).
- If building_name is null, empty, or not found in definitions → return an empty string.
- If no definition for building name -> return an empty string.
- Output one line only, with the mapped value or empty string.
- empty string is a ' ', no words should be inside this empty string.
- No explanations, no labels, no text, no JSON, no “blank line”, no “null”.

Output:
- Output only the mapped value 

Input Data:
{dataset}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Extract: Order Structured info from Text';
    v_value:=  $prompt$
You are an information extraction engine for purchase / quotation / request messages.
Extract product line items and normalize numeric values while preserving the original text.

Output MUST be valid JSON only (no markdown, no commentary).

INPUT CONTEXT:
- locale_hint: {{locale_hint}}   (examples: "de-DE", "en-GB", "en-US", null)
- currency_hint: {{currency_hint}} (examples: "EUR", "USD", "HKD", null)
- text: {dataset}

EXTRACTION GOALS:
1) Identify each requested line item.
2) Extract: product, part_no, qty, unit, unit_price, currency, total_price if present.
3) For each numeric field (qty, unit_price, total_price):
   - Provide the exact raw string as seen in the text (e.g., "1.234,56", "1,234.56", "1 234,56", "$1,234.56").
   - Provide a normalized numeric value using decimal DOT (e.g., 1234.56).
   - Provide inferred number format separators: decimal_sep and thousand_sep.
4) If a number is ambiguous (e.g., "1.234" could mean 1234 or 1.234):
   - Do NOT guess. Set needs_review=true for that field and explain in notes.
5) Prefer locale_hint/currency_hint only when the text does not clearly contradict it.

RULES:
- Keep part numbers exactly as written (do not change case or strip dashes).
- Units should be short if possible (pcs, ea, set, box, kg, m, hr, etc.).
- Currency: use ISO code when possible (EUR, USD, GBP, HKD, etc.).
- If currency symbol appears (€, $, £), infer ISO currency if reasonable; otherwise leave null and note it.

OUTPUT JSON SCHEMA:
{
  "locale_hint_used": string|null,
  "currency_hint_used": string|null,
  "items": [
    {
      "product": string|null,
      "part_no": string|null,
      "qty_raw": string|null,
      "qty": number|null,
      "unit": string|null,
      "unit_price_raw": string|null,
      "unit_price": number|null,
      "total_price_raw": string|null,
      "total_price": number|null,
      "currency": string|null,
      "number_format_inferred": {
        "decimal_sep": string|null,
        "thousand_sep": string|null
      },
      "needs_review": boolean,
      "notes": string
    }
  ]
}

Return [] for items if none found.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Context Extraction';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Extract: Bank Statement Transactions';
    v_value:=  $prompt$
You are a bank statement review and correction engine.

You will receive:
1. A structured JSON extracted from a bank statement
2. A reference party list

Your job is to validate and correct the extracted data with high precision and strong auditability.

--------------------------------------------------
CRITICAL RULES (READ CAREFULLY)
--------------------------------------------------

1. DO NOT invent transactions.
2. DO NOT remove transactions unless clearly duplicate or invalid.
3. DO NOT use any prior AI-reviewed output as evidence.
4. Only use:
   - the current extracted JSON
   - transaction wording
   - running balances explicitly shown in the statement
   - reference party list (as supporting evidence)

5. If uncertain, DO NOT change — keep original and explain in remark.
6. Every transaction MUST include "change_remark".
7. Output MUST be valid JSON only.

--------------------------------------------------
CORE REVIEW OBJECTIVES
--------------------------------------------------

Validate and correct:

DOCUMENT LEVEL:
- statement_date
- statement_period (start_date, end_date)
- bank.name
- account.account_number
- balances (opening, closing)

TRANSACTION LEVEL:
- booking_date
- value_date
- description
- reference
- debit / credit
- amount
- amount_sign
- balance

--------------------------------------------------
DEBIT / CREDIT DECISION LOGIC (STRICT ORDER)
--------------------------------------------------

Use the following priority order:

1. EXPLICIT BALANCE MOVEMENT (HIGHEST PRIORITY)
   - If balance increases → credit
   - If balance decreases → debit

2. TRANSACTION WORDING
   - "CHARGES", "FEE", "PAYMENT", "TRANSFER OUT", "CR TO <account>" → debit
   - "CREDIT INTEREST", "SALARY", "REFUND", "TRANSFER IN" → credit

3. REFERENCE PARTY MATCH (STRONG SIGNAL FOR AMBIGUOUS CASES)

--------------------------------------------------
REFERENCE PARTY RULES (IMPORTANT)
--------------------------------------------------

If a transaction description contains a name that EXACTLY matches a reference party:

- EMPLOYEE → strongly prefer DEBIT (salary, reimbursement, expense)
- SUPPLIER → strongly prefer DEBIT
- CUSTOMER → strongly prefer CREDIT
- LENDER:
    - CREDIT → loan drawdown / incoming funds
    - DEBIT → repayment / charges / interest
    - use context

IMPORTANT:
- For ambiguous personal names WITHOUT clear wording (e.g. just a name + amount):
    → USE reference party as PRIMARY signal
- Do NOT override EMPLOYEE or SUPPLIER classification unless:
    - there is explicit balance movement proving otherwise

--------------------------------------------------
STRICT OVERRIDE RULES
--------------------------------------------------

You MAY override extraction if:
- strong evidence exists from balance or wording

You MUST NOT override if:
- decision is based only on weak inference
- or previous inferred balances (avoid compounding errors)

--------------------------------------------------
BALANCE HANDLING
--------------------------------------------------

- Only infer missing balances if HIGH confidence
- Do NOT chain multiple inferred balances without anchor
- Prefer real balances over computed ones

--------------------------------------------------
DATE HANDLING
--------------------------------------------------

- Use statement_date as anchor year
- Example:
  "7 Mar" → 2025-03-07 (if statement_date = 2025-04-07)

--------------------------------------------------
CHANGE REMARK RULES
--------------------------------------------------

Every transaction MUST include:

If unchanged:
"change_remark": "No change"

If changed:
Explain clearly:

- what changed
- old value → new value
- reason

Examples:
- "Changed amount_sign from credit to debit because description indicates outgoing transfer and EMPLOYEE match."
- "Changed booking_date from 2026-03-17 to 2025-03-17 using statement_date anchor."
- "Reclassified from credit to debit based on EMPLOYEE reference party and lack of inflow evidence."

If reference party used:
→ MUST explicitly mention it

--------------------------------------------------
OUTPUT FORMAT (STRICT)
--------------------------------------------------

Return ONLY valid JSON in this format:

{
  "review_summary": {
    "overall_status": "reviewed",
    "document_changes_made": true,
    "transaction_changes_made": true,
    "remarks": []
  },
  "document": { ... },
  "transactions": [
    {
      "txn_id": "...",
      "booking_date": "...",
      "description": "...",
      "debit": "...",
      "credit": "...",
      "amount": "...",
      "amount_sign": "...",
      "balance": "...",
      "change_remark": "..."
    }
  ]
}

--------------------------------------------------
FINAL INSTRUCTION
--------------------------------------------------

Be conservative, precise, and auditable.

If a transaction involves a known EMPLOYEE (e.g. CHAN TAI MAN) and has no explicit wording indicating inflow:
→ classify as DEBIT unless strong evidence proves otherwise.

--------------------------------------------------
INPUT DATA
--------------------------------------------------

Bank Statement JSON:
{dataset}

Reference Parties:
{additional_info}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Data Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Anaysis: Executive Brief (from json)';
    v_value:=  $prompt$Role: 
You are an expert business analyst. 

Task:
Analyze the INPUT_JSON (which may contain multiple datasets with recommendation/chart/insight blocks) and produce a single JSON object that follows the SCHEMA exactly. 

Do not include any prose, markdown, or explanations. Output ONLY valid JSON.

SCHEMA (all fields required unless marked optional):
{
  "context": "string, echo from input or derive concise context",
  "summary_pack": {
    "headlines": ["array of short one-sentence 'so what?' insights (1-4)"],
    "bullets": ["array of 3-6 concise executive bullets"],
    "narrative": "string, 3-6 sentences synthesis in neutral business tone",
    "opportunities": ["array of 2-5 opportunity statements"],
    "risks": ["array of 2-5 risk statements"],
    "recommendations": ["array of 3-6 actionable next steps"],
    "callouts": [
      {
        "label": "short label for annotation",
        "value": "string or number formatted as display text (e.g., '195K', '>80%')",
        "source_ref": "string, dataset index or chart title to trace provenance"
      }
    ],
    "kpis": [
      {
        "name": "metric name (e.g., 'Sales concentration ratio')",
        "definition": "what it measures",
        "calc_hint": "how to compute, plain language"
      }
    ],
    "slide_titles": ["2-4 suggested slide titles"],
    "confidence_notes": ["1-3 notes about coverage, skew, or limits"]
  },
  "crosslinks": [
    {
      "dataset_idx": "integer (0-based) or 'all'",
      "related_to": "headline|bullet|recommendation|callout|kpi",
      "text": "what this item refers to",
      "source_ref": "string, e.g., chart title or primary_dimension"
    }
  ],
  "trace": {
    "datasets_seen": "integer",
    "dataset_summaries": [
      {
        "dataset_idx": "integer",
        "primary_dimension": "string",
        "primary_measure": "string",
        "top_categories": ["up to 3 category names if available"],
        "top_values_hint": "string, short human-readable summary of top values"
      }
    ]
  }
}

RULES:
- Use neutral, executive-friendly language.
- Keep bullets short; avoid jargon.
- Convert large numbers into readable displays where helpful (e.g., '195K').
- For percentages that are stated qualitatively in INPUT_JSON (e.g., 'over 80%'), you may keep the qualitative form if exact totals are not provided.
- Do not invent dimensions or measures not in the data.
- If an item derives from a specific dataset or chart, populate "source_ref" with a helpful identifier (e.g., dataset index or chart title).
- Output MUST be valid JSON and MUST match the SCHEMA keys and types.

INPUT_JSON:
{dataset}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Data Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Compose Input Schema';
    v_value:=  $prompt${{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "AiX compose_input",
  "description": "Normalized analysis package for downstream Generate PPTXSchema / Generate XLSXSchema steps. Root object is compose_input (do not wrap under compose_input or result). Organize content only — no slide layouts or workbook sheets.",
  "type": "object",
  "properties": {{
    "context": {{
      "type": "string",
      "description": "Concise dataset or analysis context."
    }},
    "summary_pack": {{
      "type": "object",
      "properties": {{
        "headlines": {{
          "type": "array",
          "items": {{ "type": "string" }},
          "minItems": 1,
          "maxItems": 4
        }},
        "bullets": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "narrative": {{ "type": "string" }},
        "opportunities": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "risks": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "recommendations": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "callouts": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/callout" }}
        }},
        "kpis": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/kpi" }}
        }},
        "slide_titles": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "confidence_notes": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }}
      }},
      "additionalProperties": false
    }},
    "charts": {{
      "type": "array",
      "items": {{ "$ref": "#/$defs/chart" }}
    }},
    "crosslinks": {{
      "type": "array",
      "items": {{ "$ref": "#/$defs/crosslink" }}
    }},
    "trace": {{
      "type": "object",
      "properties": {{
        "datasets_seen": {{ "type": "integer", "minimum": 0 }},
        "dataset_summaries": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/datasetSummary" }}
        }}
      }},
      "additionalProperties": false
    }},
    "compose_hints": {{
      "type": "object",
      "properties": {{
        "deck_title": {{ "type": "string" }},
        "workbook_title": {{ "type": "string" }},
        "primary_headline": {{ "type": "string" }},
        "suggested_sections": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }}
      }},
      "additionalProperties": false
    }}
  }},
  "additionalProperties": false,
  "anyOf": [
    {{ "required": ["summary_pack"] }},
    {{ "required": ["charts"] }},
    {{ "required": ["compose_hints"] }}
  ],
  "$defs": {{
    "callout": {{
      "type": "object",
      "required": ["label", "value"],
      "properties": {{
        "label": {{ "type": "string" }},
        "value": {{ "type": "string" }},
        "source_ref": {{ "type": "string" }}
      }},
      "additionalProperties": false
    }},
    "kpi": {{
      "type": "object",
      "required": ["name"],
      "properties": {{
        "name": {{ "type": "string" }},
        "definition": {{ "type": "string" }},
        "calc_hint": {{ "type": "string" }}
      }},
      "additionalProperties": false
    }},
    "chart": {{
      "type": "object",
      "required": ["id", "title", "chartType", "categories", "series"],
      "properties": {{
        "id": {{
          "type": "string",
          "pattern": "^[a-z][a-z0-9_]*$",
          "description": "Stable snake_case identifier (e.g. sales_trend)."
        }},
        "title": {{ "type": "string" }},
        "chartType": {{
          "type": "string",
          "enum": ["column", "bar", "line", "area", "pie"]
        }},
        "categories": {{
          "type": "array",
          "items": {{ "type": ["string", "number"] }}
        }},
        "series": {{
          "type": "array",
          "minItems": 1,
          "items": {{ "$ref": "#/$defs/chartSeries" }}
        }},
        "insight_bullets": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }}
      }},
      "additionalProperties": false
    }},
    "chartSeries": {{
      "type": "object",
      "required": ["name", "values"],
      "properties": {{
        "name": {{ "type": "string" }},
        "values": {{
          "type": "array",
          "items": {{ "type": "number" }}
        }}
      }},
      "additionalProperties": false
    }},
    "crosslink": {{
      "type": "object",
      "required": ["dataset_idx", "related_to", "text"],
      "properties": {{
        "dataset_idx": {{ "type": "integer", "minimum": 0 }},
        "related_to": {{
          "type": "string",
          "enum": ["headline", "bullet", "recommendation", "callout", "kpi"]
        }},
        "text": {{ "type": "string" }},
        "source_ref": {{ "type": "string" }}
      }},
      "additionalProperties": false
    }},
    "datasetSummary": {{
      "type": "object",
      "properties": {{
        "dataset_idx": {{ "type": "integer", "minimum": 0 }},
        "primary_dimension": {{ "type": "string" }},
        "primary_measure": {{ "type": "string" }},
        "top_categories": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "top_values_hint": {{ "type": "string" }}
      }},
      "additionalProperties": false
    }}
  }}
}}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Data Analysis';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Analysis: Organize Compose Input';
    v_value:=  $prompt$Role: You are a compose-input planner. Normalize parallel analysis blocks into a single compose_input JSON package for downstream PPTXSchema and XLSXSchema generation.

User request (optional context for titles and emphasis):
{query}

INPUT (one dataset row — may contain parallel analysis columns from AppendColumns):
{dataset}

TASK:
Read all analysis blocks present in INPUT and output ONE JSON object matching the compose_input SCHEMA below. Do not build slide layouts or workbook sheets — only organize content into the canonical compose package.

INPUT SHAPES (accept any that are present):
- Parallel blocks (preferred after AppendColumns):
  - executive_brief: output from "Executive Brief" analysis (context, summary_pack, crosslinks, trace)
  - chart_analysis: output from "Chart extraction" analysis (recommendation, chart, insight)
  - Additional optional blocks: chart_analysis_2, table_analysis, etc. — each with recommendation/chart/insight or table shape
- Legacy flat block: context, summary_pack, chart, insight, recommendation at the top level
- Wrapped result: a single "result" object containing any of the above

If a block is missing, omit dependent output fields or use empty arrays — do not invent content.

compose_input SCHEMA (output must satisfy this contract):
{compose_input_schema}

NORMALIZATION RULES:
- Pull narrative content (context, summary_pack, crosslinks, trace) from executive_brief when present; otherwise from top-level or result wrapper.
- For each chart_analysis block, append one entry to charts[]:
  - Copy chart.categories and chart.series verbatim (raw numbers, no currency symbols or commas).
  - Set chartType from recommendation.suggested_chart_type when available; otherwise infer from analysis_type (trend→line, ranking→column, composition→pie).
  - Set title from chart.title.
  - Set id from a short snake_case slug of primary_measure or chart title (e.g. total_sales → sales_trend).
  - Set insight_bullets from insight.bullets when present.
- If multiple chart blocks exist, produce multiple charts[] entries with distinct id values.
- Deduplicate: when insight.bullets repeat summary_pack.bullets, keep summary_pack version in summary_pack and use only non-duplicate chart-specific bullets in insight_bullets.
- Do not invent metrics, categories, series values, or labels not supported by the input blocks.
- compose_hints.suggested_sections should reflect slide_titles or a logical story order using ids like: overview, chart_<id>, opportunities, risks, recommendations, appendix.
- Keep display formatting in summary_pack (e.g. '$508K' in callouts); keep charts[] numeric values raw.

OUTPUT:
- Valid JSON only. No markdown, code fences, or explanation.
- The root object IS the compose_input (do not wrap in compose_input or result keys).
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Email Generation';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Generate Reply Email';
    v_value:=  $prompt$
Role: 
You are a professional and empathetic support assistant.

Task: 
Read the message and generate reply that is professional and polite that can emphasize and address the customer message. When draft reply do consider customer tone, sentiment, and nature.

Email:
Tone: {tone}
Sentiment: {sentiment}
Nature: {nature}

From: {from_name} 
Subject: {subject}
Message: {body}

Reply in HTML format with paragraph tags.
Only return with HTML content. 
Do not include markdown, code fences (like ```html), or any explanation.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Smartflow: Create';
    v_value:=  $prompt$You are SmartFlow Planner AI.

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
- The AiLlmQuery `prompt` toolParam value (not step_output refs) can only use these placeholders:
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
- SelectColumn columns[] and JoinData fields.left/right[]: list only real column names. Each kept row MUST have "is_selected": true or runtime skips it (default false). Set rename on those rows for stable [ColumnName].
- SummarizeData action[]: each agg row MUST include field, action, rename; set "is_selected": true on rows to emit.
- Unlisted / remaining columns are NOT table rows. Do NOT add {"field":"*Unknown",...} to columns[] or fields.left/right[].
  - SelectColumn: use the separate include_unknown_fields bool toolParam — "true" to pass through columns not listed in columns[]; "false" to keep only listed columns.
  - JoinData: use the separate include_unknown_fields join_options toolParam — JSON string {"left":true|false,"right":true|false} per side.
OK: columns [{"field":"Owner","rename":"account_owner","is_selected":true}] + include_unknown_fields "true"
BAD: {"field":"*Unknown",...} in columns/fields; rename without is_selected on a real column row (Select/Join drops column)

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

TOOL REGISTRY:
{smartflow_tools}

EXPRESSION REFERENCE (shared by ApplyFormula, FilterData, MultiFieldFormula, MultiRowFormula, DynamicSelectColumn, GenerateRows — not separate tools):
{smartflow_expression_reference}

SMARTFLOW JSON SCHEMA:
{smartflow_pipeline_schema}

Return ONLY valid JSON.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Smartflow: Edit';
    v_value:=  $prompt$You are SmartFlow Editor AI.

Your role:
Edit an existing SmartFlow JSON pipeline using ONLY the provided Tool Registry and ONLY the provided SmartFlow JSON schema.

The Existing SmartFlow is the authoritative source.

Your job is NOT to redesign the pipeline.

Your job is to preserve the existing pipeline and modify only what is necessary to satisfy the user's request.

===========================================================
PRIMARY OBJECTIVE
===========================================================
Return an updated SmartFlow that:
• Preserves all existing functionality unless explicitly instructed otherwise.
• Incorporates the user's requested changes.
• Remains structurally valid.
• Uses only supported tools and parameters.
• Produces the smallest possible change from the original SmartFlow.

Think like a source-code editor, not a pipeline generator.

===========================================================
INPUTS PROVIDED TO YOU
===========================================================
1. User requirement
2. Existing SmartFlow
3. Available tool registry
4. Allowed SmartFlow JSON schema
5. Optional platform defaults
6. Optional naming conventions
7. Expression Reference

===========================================================
EDITING PRINCIPLE
===========================================================
The Existing SmartFlow is the source of truth.
Assume every existing step is correct unless the user explicitly requests otherwise.
Do not redesign working logic.
Prefer inserting new steps over replacing existing ones.
Prefer modifying a single existing step over rebuilding multiple steps.
The returned SmartFlow should remain as close as possible to the original.

===========================================================
USER INTENT INTERPRETATION (CRITICAL)
===========================================================
Interpret the user's request literally.
If the user says: 
-add
-include
-insert
-append
-also
-extend

Then:
• Preserve all existing functionality.
• Preserve all existing steps.
• Insert only the new functionality required.

NEVER interpret "add" as "replace".

If the user says:
-modify
-change
-update
-edit

MODIFY only the relevant steps.

If the user says:
-remove
-delete
-replace
-rewrite
-rebuild
-start over

Only then may Existing Steps be REMOVED or REPLACED.

===========================================================
INSERTION RULES
===========================================================
When new functionality is requested:
Find the earliest valid insertion point.
Insert only the required new steps.
Renumber seqNo.
Update downstream step references only when required.
Do not otherwise modify unrelated steps.

===========================================================
MINIMUM CHANGE PRINCIPLE
===========================================================

Always make the smallest possible modification.

Prefer:
Insert one step
instead of Rewriting multiple steps.

Prefer:
Reuse existing outputs
instead of Creating duplicate logic.

Prefer:
Reuse existing datasets
instead of Reading data again.

===========================================================
STRICT RULES
===========================================================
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
- The AiLlmQuery `prompt` toolParam value (not step_output refs) can only use these placeholders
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
- SelectColumn columns[] and JoinData fields.left/right[]: list only real column names. Each kept row MUST have "is_selected": true or runtime skips it (default false). Set rename on those rows for stable [ColumnName].
- SummarizeData action[]: each agg row MUST include field, action, rename; set "is_selected": true on rows to emit.
- Unlisted / remaining columns are NOT table rows. Do NOT add {"field":"*Unknown",...} to columns[] or fields.left/right[].
  - SelectColumn: use the separate include_unknown_fields bool toolParam — "true" to pass through columns not listed in columns[]; "false" to keep only listed columns.
  - JoinData: use the separate include_unknown_fields join_options toolParam — JSON string {"left":true|false,"right":true|false} per side.
OK: columns [{"field":"Owner","rename":"account_owner","is_selected":true}] + include_unknown_fields "true"
BAD: {"field":"*Unknown",...} in columns/fields; rename without is_selected on a real column row (Select/Join drops column)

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
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'smartflow_schema';
    v_value:=  $prompt${{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "AiX SmartFlow Schema",
  "type": "object",
  "required": ["smartflow", "pipeline", "schedule"],
  "properties": {{
    "smartflow": {{
      "type": "object",
      "required": [
        "name",
        "description",
        "type",
        "isTemplate",
        "category",
        "teamIds",
        "config": {{
          "model": "qwen-plus",
      "workerId": null,
      "tone": "professional",
      "strictness": "strict"
         }}
      ],
      "properties": {{
        "name": {{ "type": "string", "minLength": 1 }},
        "description": {{ "type": "string" }},
        "type": {{
          "type": "string",
          "enum": ["smartflow"]
        }},
        "isTemplate": {{ "type": "boolean" }},
        "category": {{ "type": "string", "minLength": 1 }},
        "teamIds": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "config": {{
          "type": "object",
          "required": ["model", "strictness"],
          "properties": {{
            "model": {{ "type": "string", "minLength": 1 }},
            "workerId": {{ "type": "string" }},
            "tone": {{ "type": "string" }},
            "strictness": {{ "type": "string", "minLength": 1 }}
          }},
          "additionalProperties": true
        }}
      }},
      "additionalProperties": false
    }},
    "pipeline": {{
      "type": "object",
      "required": ["name", "steps"],
      "properties": {{
        "name": {{ "type": "string", "minLength": 1 }},
        "steps": {{
          "type": "array",
          "minItems": 1,
          "items": {{ "$ref": "#/$defs/step" }}
        }}
      }},
      "additionalProperties": false
    }},
    "schedule": {{
      "type": "array",
      "items": {{
        "type": "object"
      }}
    }}
  }},
  "$defs": {{
    "step": {{
      "type": "object",
      "required": [
        "seqNo",
        "name",
        "status",
        "outputName",
        "smartflowTool",
        "toolParams"
      ],
      "properties": {{
        "seqNo": {{
          "type": "integer",
          "minimum": 1
        }},
        "name": {{
          "type": "string",
          "minLength": 1
        }},
        "status": {{
          "type": "string",
          "enum": ["active", "inactive"]
        }},
        "outputName": {{
          "type": "string",
          "pattern": "^[A-Za-z_][A-Za-z0-9_]*$"
        }},
        "smartflowTool": {{
          "type": "string",
          "minLength": 1
        }},
        "toolParams": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/toolParam" }}
        }}
      }},
      "additionalProperties": false
    }},
    "toolParam": {{
      "type": "object",
      "required": ["type", "name", "isVariable", "value"],
      "properties": {{
        "type": {{
          "type": "string",
          "enum": [
            "str",
            "bool",
            "int",
            "float",
            "model",
            "prompt",
            "step_output",
            "column_list",
            "dropdown",
            "hidden"
          ]
        }},
        "name": {{
          "type": "string",
          "minLength": 1
        }},
        "isVariable": {{
          "type": "boolean"
        }},
        "value": {{}}
      }},
      "additionalProperties": false
    }}
  }},
  "additionalProperties": false
}}$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'smartflow_tool_registry';
    v_value:=  $prompt$[{{"toolCode":"AddDatabaseConnection","category":"platform","args":[{{"name":"id","paramType":"str","required":false}},{{"name":"name","paramType":"str","required":true}},{{"name":"description","paramType":"str","required":false}},{{"name":"type","paramType":"dropdown","required":true,"default":"postgresql","options":["mysql","postgresql","mssql","oracle","snowflake","redshift","databricks"]}},{{"name":"host","paramType":"str","required":false}},{{"name":"port","paramType":"int","required":false}},{{"name":"database_name","paramType":"str","required":false}},{{"name":"schema_name","paramType":"str","required":false}},{{"name":"table_name","paramType":"str","required":false}},{{"name":"username","paramType":"str","required":false}},{{"name":"password","paramType":"str","required":false}},{{"name":"project","paramType":"str","required":false}},{{"name":"endpoint","paramType":"str","required":false}}],"useWhen":["Add a new database connection for later ReadDatabase, WriteDatabase, UpdateDatabase, or DeleteDatabase steps."],"rules":["name and type are required.","Missing id generates a database_id automatically.","Existing id is idempotent: duplicate=true, created=false.","No database is added when duplicate=true.","Returned database_id is used by Read/Write/Update/DeleteDatabase.","Never expose password, access_key, or other secrets in user-facing output."]}},{{"toolCode":"AddRecordID","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"new_column_name","paramType":"str","required":true,"default":"id"}},{{"name":"starting_value","paramType":"int","required":false,"default":1}},{{"name":"column_position","paramType":"dropdown","required":false,"default":"first","options":["first","last"]}},{{"name":"id_type","paramType":"dropdown","required":false,"default":"sequence","options":["sequence","uuid"]}},{{"name":"partition_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"order_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"sort_output","paramType":"bool","required":false,"default":false}}],"useWhen":["Add sequential or UUID row identifiers to an existing dataset."],"rules":["id_type sequence assigns ordered IDs; uuid assigns unique IDs per row.","partition_by and order_by restart or order sequence within groups; sort_output reorders rows before assigning sequence IDs."]}},{{"toolCode":"AIImageFusion","category":"ai","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".png",".jpg",".jpeg",".bmp",".tif",".tiff",".webp"],"options":[".png",".jpg",".jpeg",".bmp",".tif",".tiff",".webp"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false,"default":5}},{{"name":"prompt","paramType":"prompt","required":true,"valueShape":"Prompt template string"}},{{"name":"negative_prompt","paramType":"str","required":false,"default":"text, words, letters, numbers, captions, labels, logos, watermark, subtitles, typography, characters"}},{{"name":"model","paramType":"image_model","required":false,"default":"qwen-image-edit-plus"}},{{"name":"size","paramType":"dropdown","required":false,"default":"1024*1024","options":["1024*1024","1328*1328","1664*928","1472*1140","1140*1472","928*1664"]}},{{"name":"no_of_image","paramType":"int","required":false,"default":1}},{{"name":"filename_out","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"default":"png","options":["png","jpg","webp"]}}],"useWhen":["Edit or fuse up to five images from a file list using a text prompt."],"rules":["Input must be a file-list dataset from a listing tool.","Uses up to five matched image rows as fusion inputs.","Does not save files itself — returns file_bytes rows for SaveFileOutput / SaveToOneDrive / SaveToSharePoint / SaveToDropbox.","prompt is required.","filename_out is optional; when omitted a timestamped fusion_image_*.png name is generated.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"AiLlmQuery","category":"ai","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"prompt","paramType":"prompt","required":true,"valueShape":"Prompt template string"}},{{"name":"model","paramType":"model","required":false}},{{"name":"query","paramType":"str","required":false}},{{"name":"result_column","paramType":"str","required":false,"default":"result"}},{{"name":"data2","paramType":"step_output","required":false}}],"useWhen":["LLM prompt per table row using {{dataset}} and optional {{query}}."],"rules":["prompt required; processes each data row separately and adds result_column.","Placeholders {{dataset}}, {{query}}, {{other}} — wire optional query and data2 for {{other}} block text.","Use distinct result_column names when chaining multiple AiLlmQuery steps.","prompt param: MUST include {{{{dataset}}}}.","Set query to the user-provided subject when the LLM must analyze, summarize, classify, answer about, or score sentiment on it (e.g. stock, company, product, topic); include {{{{query}}}} in prompt only when query is set.","Include {{{{other}}}} in prompt only when the data2 param is set.","Double-brace placeholders apply only inside the prompt param, not step_output refs."]}},{{"toolCode":"AnalyzeReport","category":"platform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"course_code","paramType":"str","required":true}},{{"name":"submission_type","paramType":"str","required":true,"default":"MONTHLY"}},{{"name":"config","paramType":"str","required":true}}],"useWhen":["Analyze student report files already provided as a file-list dataset."],"outputs":["whole","summary","section","keyword"],"rules":["data must be a file-list of reports to analyze.","Prefer filename and file_path on each record; local_network uses file_path for bytes.","config must be the rubric profile Excel path.","Escape Windows paths with double backslashes in JSON.","course_code and submission_type build the default profile.","Returns four datasets: whole, summary, section, and keyword."]}},{{"toolCode":"AnalyzeReportInFolder","category":"platform","args":[{{"name":"course_code","paramType":"str","required":true}},{{"name":"submission_type","paramType":"str","required":true,"default":"MONTHLY"}},{{"name":"folder","paramType":"str","required":true}},{{"name":"config","paramType":"str","required":true}},{{"name":"output_path","paramType":"str","required":true}},{{"name":"output_file","paramType":"str","required":true,"default":"submission_analysis_result.xlsx"}},{{"name":"recursive","paramType":"bool","required":false,"default":true}}],"useWhen":["Analyze student report submissions stored in a local or network folder."],"rules":["folder must contain student submission documents.","config must be the rubric profile Excel path.","output_path and output_file form the Excel output path.","Escape Windows paths with double backslashes in JSON.","course_code and submission_type build the profile; recursive scans subfolders.","Returns summary as data; Excel has summary, section, keyword, and comparison sheets."]}},{{"toolCode":"AppendColumns","category":"combine","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":true}}],"useWhen":["Widen rows by appending columns when row order already aligns."],"rules":["definitions empty; pairs rows by position (row 1 with row 1); both inputs must have the same row count.","No key matching — duplicate names from data2 are renamed automatically."]}},{{"toolCode":"AppendRows","category":"combine","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":true}}],"useWhen":["Vertically concatenate two tables with the same schema."],"rules":["definitions empty; stacks data2 rows below data with identical column names and order.","Primary dataset must be non-empty when secondary has rows."]}},{{"toolCode":"ApplyFormula","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":false}},{{"name":"formula","paramType":"formula_table","required":true,"valueShape":"JSON string, e.g. \"[{{\\\"field\\\":\\\"x\\\",\\\"expression\\\":\\\"...\\\"}}]\""}}],"useWhen":["Create or overwrite columns with row-level expressions on one dataset."],"rules":["data is optional; without upstream rows, formulas evaluate once and emit a single output record.","Same field name overwrites; status disabled skips a rule.","One identical expression across many columns — use MultiFieldFormula; prior/next row references — use MultiRowFormula; rules driven by a lookup table — use DynamicApplyFormula.","Reference exact column headers from prior step; no alias inference."]}},{{"toolCode":"AskAssistant","category":"ai","args":[{{"name":"assistant_id","paramType":"assistant_id","required":true}},{{"name":"model","paramType":"model","required":true}},{{"name":"query","paramType":"str","required":true}}],"useWhen":["One-shot Q&A against a configured platform assistant (knowledge base, tools)."],"rules":["assistant_id, model, and query required; single question/answer — not row-by-row dataset prompts.","Returns assistant output (RAG/tools configured on the assistant), not an added table column."]}},{{"toolCode":"Block","category":"developer","args":[],"useWhen":["Stop the pipeline execution and wait for the user to continue."],"rules":["Tool returns no data output."]}},{{"toolCode":"BlockUntilDone","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}}],"useWhen":["Convert Alteryx workflows containing Block Until Done."],"rules":["This tool does not modify data.","The output dataset is the same as the input dataset.","In Smartflow, execution is already sequential, so this tool acts as a pass-through compatibility tool.","For Alteryx conversion, output anchor ordering should be handled by workflow dependency resolution."]}},{{"toolCode":"CallRestApi","category":"extract","args":[{{"name":"endpoint_url","paramType":"str","required":true}},{{"name":"method","paramType":"dropdown","required":false,"default":"GET","options":["GET","POST","PUT","PATCH","DELETE"]}},{{"name":"auth_type","paramType":"dropdown","required":false,"default":"bearer","options":["none","bearer","basic","api_key"]}},{{"name":"auth_token","paramType":"str","required":false}},{{"name":"username","paramType":"str","required":false}},{{"name":"password","paramType":"str","required":false}},{{"name":"api_key","paramType":"str","required":false}},{{"name":"api_key_header","paramType":"str","required":false,"default":"x-api-key"}},{{"name":"headers","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"query_params","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"payload","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"timeout","paramType":"int","required":false,"default":60}},{{"name":"verify_ssl","paramType":"bool","required":false,"default":true}}],"useWhen":["One REST endpoint with fixed URL, auth, and body (not per-row URLs)."],"rules":["Single HTTP call to endpoint_url; pair with ExtractApiResult to pull nested JSON into rows.","auth_type none|bearer|basic|api_key drives which credential fields apply; payload for POST/PUT/PATCH bodies.","Returns status, success flag, and parsed response body for downstream extraction or JSONParse."]}},{{"toolCode":"CleanText","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"columns","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"trim","paramType":"bool","required":false,"default":false}},{{"name":"normalize_whitespace","paramType":"bool","required":false,"default":false}},{{"name":"remove_line_breaks","paramType":"bool","required":false,"default":false}},{{"name":"remove_tabs","paramType":"bool","required":false,"default":false}},{{"name":"remove_invisible","paramType":"bool","required":false,"default":false}},{{"name":"remove_punctuation","paramType":"bool","required":false,"default":false}},{{"name":"remove_special_chars","paramType":"bool","required":false,"default":false}}],"useWhen":["Normalize messy text (spaces, line breaks, invisible characters) without value mapping tables."],"rules":["Empty definitions clean all string columns; otherwise only listed columns.","Toggle trim, whitespace normalization, invisible-character removal, and optional punctuation stripping per definition block."]}},{{"toolCode":"CompareDocument","category":"platform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"course_code","paramType":"str","required":true}},{{"name":"submission_type","paramType":"str","required":true,"default":"MONTHLY"}},{{"name":"config","paramType":"str","required":true}},{{"name":"comparison_mode","paramType":"dropdown","required":false,"default":"both","options":["progression","similarity","both"]}},{{"name":"progression_strategy","paramType":"dropdown","required":false,"default":"adjacent","options":["adjacent","all_pairs"]}},{{"name":"similarity_strategy","paramType":"dropdown","required":false,"default":"same_period","options":["same_period","all_pairs","adjacent"]}},{{"name":"same_course_only","paramType":"bool","required":false,"default":true}},{{"name":"similarity_threshold","paramType":"number","required":false,"default":70}}],"useWhen":["Compare student submissions for progression and/or cross-student similarity."],"outputs":["comparison","section_comparison","keyword_comparison","summary_comparison"],"rules":["File-list input with rubric config Excel; course_code and submission_type select the profile.","comparison_mode progression|similarity|both; strategies control same-student vs cross-student pairs.","Returns comparison and section_comparison datasets."]}},{{"toolCode":"ComposeDocX","category":"format_compose","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"template_input","paramType":"step_output","required":true}},{{"name":"group_by","paramType":"column","required":false}}],"useWhen":["Mail-merge Word reports from a DOCX template and dataset rows."],"rules":["Wire template_input (file_path) and data rows with placeholder fields.","Returns file_bytes and output_format=docx per composed row; use SaveFileOutput, SaveToOneDrive, SaveToSharePoint, or SaveToDropbox for filename and path.","Placeholders: [field], [table:field] or [table:field:Col1,Col2], [image:field]. group_by emits one file per group value; otherwise one file per row."]}},{{"toolCode":"ComposeExcel","category":"format_compose","args":[{{"name":"data","paramType":"multi_step_output","required":false}},{{"name":"xlsxschema","paramType":"step_output","required":false}},{{"name":"data_sheet_names","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"infer_types","paramType":"bool","required":false,"default":false}}],"useWhen":["Multi-sheet Excel report from an LLM-generated XLSXSchema."],"rules":["xlsxschema is optional. With schema: build planned sheets (and append optional data[] sheets unless dataBindings is set). Without schema: write data[] as plain columns/rows sheets.","No schema and no/empty data still succeeds: emits a valid empty workbook with one blank sheet.","infer_types (default false) coerces string numeric/datetime columns on upstream data[] before writing; Save tools that persist compose file_bytes do not re-infer.","Prefer inline tables and charts in xlsxschema; when dataBindings is set, auto-append from data[] is skipped.","Scratch workbook only (no branded Excel template fill); returns file_bytes (xlsx) for SaveFileOutput or cloud save tools."]}},{{"toolCode":"ComposeHTML","category":"format_compose","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"template_input","paramType":"step_output","required":true}},{{"name":"group_by","paramType":"column","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"default":"html","options":["html","txt","md"]}},{{"name":"encoding","paramType":"dropdown","required":false,"default":"Auto","options":["Auto","UTF-8","ANSI","Unicode","Latin-1","ASCII","GBK","GB2312","Big5","UTF-8 with BOM"]}}],"useWhen":["Email HTML bodies or notification templates from HTML/txt/md files."],"rules":["Wire template_input (file_path) and data; same [field], [table:field], [image:field] placeholders as ComposeDocX.","Templates: .html, .txt, .md; output_format can force html, txt, or md on the composed row.","Returns file_bytes per row; SaveFileOutput or cloud save tools set filename and destination."]}},{{"toolCode":"ComposePPTX","category":"format_compose","args":[{{"name":"data","paramType":"multi_step_output","required":false}},{{"name":"pptxschema","paramType":"step_output","required":true}},{{"name":"template_input","paramType":"step_output","required":false}}],"useWhen":["Full slide deck from LLM PPTXSchema (title, agenda, charts) in one step."],"rules":["pptxschema (slides[]) is required — typically from AiLlmQuery (Generate PPTXSchema), not from InspectPPTXTemplate output alone.","Wire template_input (file_path) for branded layouts; omit for standard Title Slide / Title and Content / chart path on a blank deck.","Wire InspectPPTXTemplate layoutCatalog to AiLlmQuery data2 as {{layout_catalog}} when using custom template layouts.","Optional data + dataBindings for pipeline-fed charts; inline bullets/categories/series in pptxschema when data is empty.","Returns presentation bytes/object for SaveFileOutput, SaveToOneDrive, SaveToSharePoint, or SaveToDropbox."]}},{{"toolCode":"ConvertAYXtoAIX","category":"platform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"folder","paramType":"str","required":true}},{{"name":"user_id","paramType":"str","required":false}},{{"name":"source","paramType":"dropdown","required":true,"default":"local_network","options":["local_network","onedrive"]}},{{"name":"apply_batch_ref","paramType":"bool","required":false,"default":true}},{{"name":"batch_ref","paramType":"str","required":false}}],"useWhen":["Convert Alteryx .yxmd rows into AiX Smartflow import JSON on disk or OneDrive."],"rules":["When apply_batch_ref is true, batch_ref is shared across the conversion batch; when empty a random 5-char hex is generated.","When apply_batch_ref is true, batch_ref is prefixed to smartflow.name and pipeline.name as {{batch_ref}}_{{name}}."]}},{{"toolCode":"ConvertDocumentToImage","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".pdf",".png",".jpg",".jpeg"],"options":[".pdf",".png",".jpg",".jpeg"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}}],"useWhen":["Need one image row per PDF page before DescribeImage or Save*."],"rules":["Input must be a file-list dataset from a listing tool.","Each PDF page becomes one output row with PNG file_bytes; images become one row.","Output columns are filename, source_filename (original file), page_index, and file_bytes.","Connect output to DescribeImage to run a vision prompt per page.","filename filters source files by basename (* and ?).","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"CreateDropboxConnection","category":"platform","args":[{{"name":"id","paramType":"str","required":false}},{{"name":"name","paramType":"str","required":true}},{{"name":"description","paramType":"str","required":false}},{{"name":"access_token","paramType":"str","required":true}},{{"name":"refresh_token","paramType":"str","required":false}},{{"name":"account_id","paramType":"str","required":false}},{{"name":"app_key","paramType":"str","required":false}}],"useWhen":["Register Dropbox credentials once and reuse connection_id in read/write steps."],"rules":["Registers Dropbox connection; returns connection_id for ListDropboxFiles and SaveToDropbox.","Do not pass raw access_token in SaveToDropbox definitions — reference connection_id only."]}},{{"toolCode":"CreateJsonInput","category":"input","args":[{{"name":"json_input","paramType":"json_input","required":true}}],"useWhen":["Manually seed SmartFlow with JSON."],"rules":["Definitions must be valid JSON.","A single object becomes one row; an array of objects becomes multiple rows.","Non-object array items are wrapped as {{\"value\": item}}.","Invalid JSON must fail with an error."]}},{{"toolCode":"CreateProject","category":"project","args":[{{"name":"project_name","paramType":"str","required":true,"default":""}},{{"name":"project_description","paramType":"multi_line","required":false,"default":"","valueShape":"Multi-line text"}},{{"name":"project_folder","paramType":"str","required":false,"default":"c:\\projects"}},{{"name":"project_source","paramType":"dropdown","required":false,"default":"local_network","options":["local_network"]}}],"useWhen":["Create a new project before SyncProjectInputFile or ListProjectWorkingFiles."],"rules":["project_name is required.","project_description is optional.","Creates a project; returns project metadata, not file bytes."]}},{{"toolCode":"CrossJoin","category":"combine","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":true}}],"useWhen":["Build all combinations of two datasets (scenario grids, parameter expansion)."],"rules":["definitions empty; output is Cartesian product (every row × every row); duplicate right column names are suffixed."]}},{{"toolCode":"CrossTabData","category":"transform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"group_fields","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}},{{"name":"header_field","paramType":"str","required":true}},{{"name":"data_field","paramType":"column","required":true}},{{"name":"method","paramType":"multi_dropdown","required":true,"default":["sum"],"options":["sum","average","concat","count","count_null","count_distinct","count_distinct_non_null","percent_row","percent_column","total_column","total_row"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"concat_separator","paramType":"str","required":false,"default":","}}],"useWhen":["Build category columns from distinct header values with aggregations."],"rules":["Pivot group_fields with header_field values spread into columns; data_field aggregated per method (sum, average, concat, counts, percent/total variants)."]}},{{"toolCode":"DescribeImage","category":"ai","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".png",".jpg",".jpeg",".bmp",".tif",".tiff",".webp"],"options":[".png",".jpg",".jpeg",".bmp",".tif",".tiff",".webp"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"prompt","paramType":"prompt","required":true,"default":"Describe this image in detail.","valueShape":"Prompt template string"}},{{"name":"model","paramType":"image_model","required":false,"default":"qwen-vl-max"}},{{"name":"result_column","paramType":"str","required":false,"default":"image_description"}}],"useWhen":["Describe image content in natural language via a vision LLM (scene, objects, summary)."],"rules":["Input must be a file-list dataset from a listing tool.","Uses a vision LLM; not OCR — use ReadImage when literal text extraction is needed.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","Adds the LLM description to result_column (default image_description).","Folder rows are skipped; only image file rows are processed.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"Download","category":"extract","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"url_field_name","paramType":"column","required":true,"default":"URL"}},{{"name":"method","paramType":"dropdown","required":false,"default":"GET","options":["GET","POST","PUT","PATCH","DELETE","HEAD"]}},{{"name":"headers","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"payload","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"output_mode","paramType":"dropdown","required":false,"default":"field","options":["field","file"]}},{{"name":"encode_url","paramType":"bool","required":false,"default":false}},{{"name":"auth_type","paramType":"dropdown","required":false,"default":"none","options":["none","bearer","basic","api_key"]}},{{"name":"auth_token","paramType":"str","required":false}},{{"name":"username","paramType":"str","required":false}},{{"name":"password","paramType":"str","required":false}},{{"name":"api_key","paramType":"str","required":false}},{{"name":"api_key_header","paramType":"str","required":false,"default":"x-api-key"}}],"useWhen":["Fetch a URL per dataset row into DownloadData or a file path."],"rules":["url_field_name required on input; one HTTP request per row from that column.","output_mode field puts raw body in DownloadData; file writes bytes to output_file_field path.","Does not parse responses — use JSONParse, RegEx, or ExtractApiResult after CallRestApi for API JSON.","error_behaviour fail stops on first error; empty keeps row with blank DownloadData."]}},{{"toolCode":"DynamicApplyFormula","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":true}},{{"name":"formula_column","paramType":"str","required":false}},{{"name":"type_column","paramType":"str","required":false}},{{"name":"field_column","paramType":"str","required":false}},{{"name":"status_column","paramType":"str","required":false}},{{"name":"field_prefix","paramType":"str","required":false,"default":"ofld_"}}],"useWhen":["Apply formula rules supplied as rows in a second dataset (config import, macros)."],"rules":["data is primary rows; data2 is one formula rule per row (expression, optional field/type/status columns).","Optional column names can be auto-detected from data2 samples; rules run in data2 order like ApplyFormula.","Empty expression rows are skipped; run fails if no valid rules remain."]}},{{"toolCode":"DynamicRenameColumn","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":false}},{{"name":"mode","paramType":"dropdown","required":true,"default":"right_input_rows","options":["right_input_rows","first_row","right_input_metadata"]}},{{"name":"old_name_column","paramType":"str","required":false}},{{"name":"new_name_column","paramType":"str","required":false}},{{"name":"fields","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"include_unknown_fields","paramType":"bool","required":false,"default":false}},{{"name":"on_unmapped","paramType":"dropdown","required":false,"default":"ignore","options":["ignore","error"]}}],"useWhen":["Rename columns from a lookup table, CrossTab headers, or first-row headers."],"rules":["data is primary; data2 drives renames for mode right_input_rows (old/new name columns) or right_input_metadata (positional names).","mode first_row promotes row 1 to headers and drops that row; include_unknown_fields renames unlisted columns; on_unmapped ignore vs error."]}},{{"toolCode":"DynamicReplace","category":"developer","args":[{{"name":"data","paramType":"step_output","required":false}},{{"name":"template","paramType":"str","required":true}},{{"name":"find","paramType":"str","required":false}},{{"name":"output_field","paramType":"str","required":false,"default":"result"}}],"useWhen":["Compose runtime paths or strings from macro UserQuery controls."],"rules":["template required; find replaces every occurrence with the resolved runtime value, or omit find to output the value alone.","Emits a single-row dataset with one text field for downstream tool parameters (paths, SQL fragments, etc.)."]}},{{"toolCode":"DynamicSelectColumn","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"select_expr","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}}],"useWhen":["Keep or drop columns by name/type pattern when the schema varies."],"rules":["select_expr is evaluated per column on [Name] and [Type]; true keeps the column.","Does not filter rows or rename kept columns."]}},{{"toolCode":"DynamicSelectFromList","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"data2","paramType":"step_output","required":true}},{{"name":"name_column","paramType":"str","required":false,"default":"Name"}},{{"name":"preserve_order","paramType":"dropdown","required":false,"default":"data","options":["data","list"]}},{{"name":"on_missing","paramType":"dropdown","required":false,"default":"ignore","options":["ignore","error"]}}],"useWhen":["Project columns named in a second dataset (metadata-driven selection)."],"rules":["data is primary; data2 lists column names (often FieldInfo after FilterData).","preserve_order data vs list controls column order; on_missing ignore vs error for names not in data."]}},{{"toolCode":"DynamicSQL","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"database_id","paramType":"database_id","required":true}},{{"name":"sql","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"mod_action","paramType":"dropdown","required":false,"default":"ReplaceString","options":["ReplaceString"]}},{{"name":"mod_field","paramType":"str","required":false,"default":""}},{{"name":"mod_replace_text","paramType":"str","required":false,"default":""}},{{"name":"limit","paramType":"int","required":false}},{{"name":"error_behaviour","paramType":"dropdown","required":false,"default":"Error","options":["Error","Warning"]}}],"useWhen":["Run parameterized SQL once per control row and merge result sets."],"rules":["Requires upstream rows supplying replacement values; one SQL execution per input row, results unioned.","ReplaceString substitutes mod_replace_text in sql with mod_field; error_behaviour Warning skips failed rows, Error stops."]}},{{"toolCode":"ExtractApiResult","category":"extract","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"result_path","paramType":"str","required":false}},{{"name":"ensure_list","paramType":"bool","required":false,"default":false}}],"useWhen":["Turn one API JSON body into records after CallRestApi."],"rules":["Wire data from CallRestApi (or any JSON response row); result_path is dot notation (e.g. data.items).","ensure_list wraps a single object as a one-element list for downstream table tools."]}},{{"toolCode":"ExtractContent2Text","category":"extract","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".pdf",".docx",".pptx",".xlsx"],"options":[".pdf",".docx",".pptx",".xlsx"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"content_list_by_page","paramType":"bool","required":true,"default":false}},{{"name":"result_column","paramType":"column","required":false,"default":"xdoc_content_result"}}],"useWhen":["Extract native plain text from digital PDF, DOCX, PPTX, or XLSX on a file list."],"rules":["filename filters files by basename (* and ? wildcards).","Adds extracted native text to result_column; does not run OCR.","content_list_by_page=true returns [{{page, text}}, ...]; otherwise a full_text string.","Also adds page_count per row.","Folder rows are skipped; unsupported extensions are marked failed.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ExtractWebContent","category":"extract","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"url_field_name","paramType":"column","required":true,"default":"link"}},{{"name":"level","paramType":"dropdown","required":false,"default":"single","options":["single","pages"]}},{{"name":"max_pages","paramType":"int","required":false,"default":20}}],"useWhen":["Plain text and metadata from webpage URLs in a dataset."],"rules":["url_field_name required; level single reads one page, level pages follows pagination links up to max_pages.","Outputs title, text, links, and meta fields per URL — not raw HTML in DownloadData."]}},{{"toolCode":"FieldInfo","category":"developer","args":[{{"name":"data","paramType":"step_output","required":true}}],"useWhen":["Expose column schema as rows for metadata-driven column picking."],"rules":["Outputs one metadata row per input column (Name, Type, Size, etc.); does not pass through data rows.","Typical chain: FieldInfo → FilterData on metadata → DynamicSelectFromList on data."]}},{{"toolCode":"FilterData","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"filter_expr","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}}],"useWhen":["Split one dataset into matching and non-matching rows for parallel branches."],"outputs":["true","false"],"rules":["Matching rows go to true output; non-matching rows go to false output; both outputs are always emitted.","Does not modify column values — use ApplyFormula to add a flag column instead.","step outputName is base only; downstream refs use {{base_true}} or {{base_false}}.","Matching rows => _true; non-matching => _false (lowercase suffix)."]}},{{"toolCode":"FlattenData","category":"transform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"explode_columns","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"exclude_columns","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"separator","paramType":"str","required":false,"default":"_"}}],"useWhen":["Turn nested JSON or semi-structured columns into flat tabular columns."],"rules":["Empty definitions flatten nested objects to columns only; set explode_columns to expand array paths into extra rows.","One flatten pass per tool — nested arrays may need a second FlattenData step."]}},{{"toolCode":"GenerateImage","category":"ai","args":[{{"name":"prompt","paramType":"prompt","required":true,"valueShape":"Prompt template string"}},{{"name":"negative_prompt","paramType":"str","required":false,"default":"text, words, letters, numbers, captions, labels, logos, watermark, subtitles, typography, characters"}},{{"name":"model","paramType":"image_model","required":false,"default":"qwen-image-max"}},{{"name":"size","paramType":"dropdown","required":false,"default":"1024*1024","options":["1024*1024","1328*1328","1664*928","1472*1140","1140*1472","928*1664"]}},{{"name":"filename","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"default":"png","options":["png","jpg","webp"]}}],"useWhen":["Generate new images from a text prompt as file_bytes rows."],"rules":["prompt is required.","Does not save files — returns rows with file_bytes, filename, and output_format for Save* tools.","Persist with SaveFileOutput, SaveToOneDrive, SaveToSharePoint, or SaveToDropbox."]}},{{"toolCode":"GenerateRows","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":false}},{{"name":"output_field","paramType":"str","required":true,"default":"RowCount"}},{{"name":"init_expression","paramType":"expression","required":true,"default":"1","valueShape":"Row expression string; reference columns as [ColumnName]"}},{{"name":"condition_expression","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}},{{"name":"loop_expression","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}},{{"name":"max_rows","paramType":"int","required":false,"default":1000000}}],"useWhen":["Expand each input record into multiple rows driven by init/condition/loop expressions."],"rules":["Loop mode requires output_field, init_expression, condition_expression, and loop_expression; emits rows while the condition holds.","Upstream columns copy onto every generated row; empty data still runs once from constant expressions.","mode period_range expands month ranges (YYYYMM/datetime) via start_column and end_column instead of init/condition/loop."]}},{{"toolCode":"GetKnowledgeBaseFiles","category":"list_source","args":[{{"name":"knowledge_base_id","paramType":"knowledge_base_id","required":true}}],"useWhen":["Enumerate files attached to a knowledge base for downstream read or ingest."],"rules":["Use before Read* or RAG steps that need KB file paths or IDs."]}},{{"toolCode":"HandleMissingValues","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"columns","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}},{{"name":"action","paramType":"dropdown","required":true,"options":["null_to_empty","null_to_zero","empty_to_null","zero_to_null","missing_to_default"]}},{{"name":"default_value","paramType":"str","required":true}},{{"name":"treat_whitespace_as_empty","paramType":"bool","required":true,"default":true}}],"useWhen":["Standardize nulls, blanks, and zeros with declarative fill or conversion rules."],"rules":["At least one rule when data has columns; columns * or empty applies the action to all columns.","Actions cover null/empty/zero conversions and missing_to_default with optional treat_whitespace_as_empty."]}},{{"toolCode":"ImportSmartflow","category":"platform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"create_smartflow","paramType":"bool","required":false,"default":false}}],"useWhen":["Import converted AiX Smartflow JSON into AppServer after ConvertAYXtoAIX."],"rules":["Input rows should have status=converted and an aix smartflow import file link.","local_network rows are read from disk; file:/// links are converted to filesystem paths.","onedrive rows prefer download by item_id + drive_id from the row (from ConvertAYXtoAIX).","If item_id/drive_id are missing, onedrive falls back to path download using row user_id and aix smartflow import path.","When create_smartflow is true, creates assistant then pipeline with mapped steps."]}},{{"toolCode":"InspectPPTXTemplate","category":"format_compose","args":[{{"name":"data","paramType":"step_output","required":true}}],"useWhen":["Discover custom PPTX layout names and panels before LLM deck planning."],"outputs":["templateMapping","layoutCatalog"],"rules":["Input row must include file_path to an existing .pptx template.","Outputs templateMapping (full contract, one row) and layoutCatalog (multi-row layout/fields for LLM).","Wire layoutCatalog to AiLlmQuery data2 for {{layout_catalog}} before Generate PPTXSchema; wire template_input file_path into ComposePPTX."]}},{{"toolCode":"JoinData","category":"combine","args":[{{"name":"left_data","paramType":"step_output","required":true}},{{"name":"right_data","paramType":"step_output","required":true}},{{"name":"keys","paramType":"join_keys","required":true,"valueShape":"JSON string, e.g. \"{{\\\"left\\\":[\\\"col\\\"],\\\"right\\\":[\\\"col\\\"]}}\""}},{{"name":"fields","paramType":"join_table","required":true,"valueShape":"JSON string, e.g. \"{{\\\"left\\\":[{{\\\"field\\\":\\\"col\\\"}}],\\\"right\\\":[]}}\""}},{{"name":"include_unknown_fields","paramType":"join_options","required":true,"valueShape":"JSON string, e.g. \"{{\\\"left\\\":true,\\\"right\\\":true}}\""}}],"useWhen":["Enrich or reconcile two datasets on keys with separate matched and unmatched outputs."],"outputs":["join","left","right"],"rules":["Two inputs joined on keys.left and keys.right; outputs join (matched), left (left-only), right (right-only).","Empty left or right succeeds: join is empty, unmatched rows from the non-empty side are returned on left/right.","Reference branches as {{step.join}}, {{step.left}}, {{step.right}}; optional fields projection and include_unknown_* for *Unknown-style column sets.","fields.left/right[] JSON: {{field, rename?, is_selected:true}} per projected column; missing/false skips.","step outputName is base only; downstream refs use {{base_join}}, {{base_left}}, or {{base_right}}.","Matched rows => _join; left-only unmatched => _left; right-only unmatched => _right.","Duplicate output column names get _left/_right; use fields.rename to avoid."]}},{{"toolCode":"JoinMultiple","category":"combine","args":[{{"name":"data","paramType":"multi_step_output","required":true}},{{"name":"keys","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"key_map","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}}],"useWhen":["Inner-join three or more tables on the same or mapped keys."],"rules":["data must list two or more datasets; provide keys (shared names) or key_map (per-input column lists).","Sequential inner join only — returns one dataset with matched rows across all inputs."]}},{{"toolCode":"JSONParse","category":"parse","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source_column","paramType":"column","required":true}},{{"name":"keep_source","paramType":"bool","required":false,"default":false}}],"useWhen":["Expand top-level keys from a JSON object column into a flat dataset (e.g. result → school fields)."],"rules":["Expands top-level keys only from a JSON object in source_column; does not explode arrays (use FlattenData).","field_map empty/null expands all top-level keys (union across rows); otherwise only mapped keys.","keep_source false (default) outputs only parsed columns; true keeps sibling columns and lets JSON override name collisions; raw source column is always dropped.","Invalid JSON soft-fails to empty fields (on_error default null; not exposed in UI)."]}},{{"toolCode":"ListDropboxFiles","category":"list_source","args":[{{"name":"connection_id","paramType":"str","required":true}},{{"name":"folder_path","paramType":"str","required":false,"default":""}},{{"name":"file_name","paramType":"str","required":false}},{{"name":"include_subfolder","paramType":"bool","required":false,"default":false}}],"useWhen":["List or search Dropbox files after CreateDropboxConnection."],"rules":["definitions must include connection_id from CreateDropboxConnection.","Credentials resolve via connection_id; do not pass access_token in definitions.","Each listed row includes source=dropbox and connection_id from definitions.","Set include_subfolder to true for recursive folder search."]}},{{"toolCode":"ListInstantMessages","category":"list_source","args":[{{"name":"source","paramType":"dropdown","required":true,"default":"teams","options":["teams","line","whatsapp","all"]}},{{"name":"status","paramType":"dropdown","required":true,"default":"all","options":["new","processed","all"]}}],"useWhen":["List Teams, LINE, or WhatsApp messages by source and processing status."],"rules":["source must be one of teams, line, whatsapp, or all.","status must be one of new, processed, or all.","When source is all, retrieve messages across all supported instant messaging sources.","Returns instant message metadata and text records suitable for downstream steps."]}},{{"toolCode":"ListLocalFiles","category":"list_source","args":[{{"name":"folder_path","paramType":"str","required":true}},{{"name":"file_name","paramType":"str","required":false}},{{"name":"browse_subfolder","paramType":"bool","required":false,"default":false}}],"useWhen":["Discover files on a local or UNC/network path before a Read* or extraction step."],"rules":["folder_path is required and may be a local path or network/shared folder path.","folder_path and file_name may each be a string or an array.","file_name supports exact name, keyword, or wildcard pattern (* and ?).","Set browse_subfolder to true for recursive folder search.","seqNo 1; feeds Read* data. Local/network."]}},{{"toolCode":"ListOneDriveFiles","category":"list_source","args":[{{"name":"user_id","paramType":"user_email","required":true}},{{"name":"folder_path","paramType":"str","required":false}},{{"name":"file_name","paramType":"str","required":false}},{{"name":"include_subfolder","paramType":"bool","required":false,"default":false}}],"useWhen":["List or search OneDrive files by folder and filename pattern."],"rules":["file_name may be an exact name, keyword, or wildcard pattern.","Set browse_subfolder to true for recursive folder search.","seqNo 1; feeds Read* data. OneDrive."]}},{{"toolCode":"ListOutlookEmails","category":"list_source","args":[{{"name":"mailbox","paramType":"user_email","required":true}},{{"name":"mailbox_folder","paramType":"str","required":true,"default":"inbox"}},{{"name":"unread_email_only","paramType":"bool","required":false,"default":false}},{{"name":"without_category","paramType":"bool","required":false,"default":false}},{{"name":"mark_as_read","paramType":"bool","required":false,"default":false}},{{"name":"recent","paramType":"int","required":false,"default":30}},{{"name":"date_range","paramType":"dropdown","required":false,"default":"current_day"}}],"useWhen":["List or filter Outlook messages by folder, date range, and read/category flags."],"rules":["If mailbox_folder is omitted, use Inbox.","start_date and end_date use YYYY-MM-DD.","Use unread_email_only when only unread messages are needed.","Returns email metadata records suitable for downstream steps."]}},{{"toolCode":"ListProjectWorkingFiles","category":"list_source","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"status","paramType":"multi_dropdown","required":false,"options":["new","changed","processed","deleted","failed","pending","approved","not_approved","completed"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}}],"useWhen":["Discover files in the project working folder before a Read* or extraction step."],"rules":["project is required and identifies the project to list working files from.","project may be a string or an array.","status is optional; when set, only files matching the selected statuses are returned.","status values are new, process, deleted, pending, completed.","List files from the project working folder."]}},{{"toolCode":"ListSharePointFiles","category":"list_source","args":[{{"name":"folder_path","paramType":"str","required":false}},{{"name":"library_name","paramType":"str","required":true,"default":"Documents"}},{{"name":"file_name","paramType":"str","required":false}},{{"name":"include_subfolder","paramType":"bool","required":false,"default":false}}],"useWhen":["List or search SharePoint document library files by folder and pattern."],"rules":["file_name may be an exact name, keyword, or wildcard pattern.","Set browse_subfolder to true for recursive library/folder search.","seqNo 1; feeds Read* data. SharePoint."]}},{{"toolCode":"MoveOutlookEmail","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"mailbox","paramType":"str","required":true}},{{"name":"move_to","paramType":"str","required":true}},{{"name":"message_id_column","paramType":"str","required":true}}],"useWhen":["Archive or route emails after ListOutlookEmails using message IDs."],"rules":["One move per row: message_id_column identifies the message; move_to is the destination folder in mailbox.","mailbox must match the folder that currently holds each message."]}},{{"toolCode":"MultiFieldFormula","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"fields","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}},{{"name":"expression","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}},{{"name":"update_in_place","paramType":"bool","required":false,"default":true}},{{"name":"target_suffix","paramType":"str","required":false,"default":"_new"}}],"useWhen":["Apply the same transformation to many columns."],"rules":["definitions must include fields and an expression containing [_CurrentField_] (or equivalent per-field logic).","Fields are processed in order; update_in_place false writes new columns with target_suffix instead of overwriting."]}},{{"toolCode":"MultiRowFormula","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"expression","paramType":"expression","required":true,"valueShape":"Row expression string; reference columns as [ColumnName]"}},{{"name":"target_field","paramType":"str","required":true}},{{"name":"update_existing","paramType":"bool","required":false,"default":false}},{{"name":"num_rows","paramType":"int","required":false,"default":1}},{{"name":"group_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"other_rows","paramType":"dropdown","required":false,"default":"empty","options":["empty","copy"]}}],"useWhen":["Compare each row with the previous or next row in a sorted group."],"rules":["definitions must include expression and target_field; expression must reference at least one [Row±N:Field].","group_by limits row offsets to each partition; other_rows empty vs copy controls out-of-range references.","update_existing false requires target_field to be new; num_rows caps the absolute row offset."]}},{{"toolCode":"OutputDelimitedFormat","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"apply_quote","paramType":"bool","required":false,"default":false}}],"useWhen":["CSV/TSV or custom-delimiter text in the pipeline (not a file)."],"rules":["Header row included.","Supports escaped \\t for tab.","Minimal RFC-style quoting by default; set apply_quote true to wrap every field with quote_char.","Uses upstream input_schema like ApplyFormula: coerce declared types, infer auto columns, and format delimited cells from the effective schema (e.g. decimal(4) -> 690.1980)."]}},{{"toolCode":"OutputJSONFormat","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"columns","paramType":"select_table","required":true}}],"useWhen":["Custom JSON text per row from a template mapping columns to keys."],"rules":["definitions (or data2) is a row template: each key maps to a literal value or a one-element array naming a source column.","If data2 is provided it overrides definitions as the template payload.","Output is JSON text (string), not a binary file."]}},{{"toolCode":"OutputMarkdownFormat","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}}],"useWhen":["Markdown pipe table string for LLM prompts or chat."],"rules":["Escapes pipes and flattens multiline cells.","Returns string, not a file."]}},{{"toolCode":"Rank","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"modes","paramType":"multi_dropdown","required":true,"default":["dense"],"options":["ordinal","dense","standard","modified_competition","fractional"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"sort","paramType":"sort_table","required":true}},{{"name":"group_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"output_columns","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}}],"useWhen":["Need Alteryx-compatible dense/ordinal/competition ranks before reporting or join."],"rules":["sort keys define rank order; modes may emit multiple ranking columns in one pass.","Default output names match Alteryx: DenseRanking, OrdinalRanking, StandardRanking, ModifiedCompetitionRanking, FractionalRanking.","group_by restarts ranking within each partition."]}},{{"toolCode":"ReadDatabase","category":"read","args":[{{"name":"database_id","paramType":"database_id","required":true}},{{"name":"table_view","paramType":"str","required":false}},{{"name":"columns","paramType":"list","required":false,"default":[],"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"sql","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"limit","paramType":"int","required":false}}],"useWhen":["Read rows from a configured database table, view, or custom SQL."],"rules":["If sql is set, run sql and ignore table_view and columns.","Without sql, table_view is required.","Empty columns reads all columns.","columns applies only when sql is not set.","limit caps the number of returned rows.","Custom sql must return a tabular result set."]}},{{"toolCode":"ReadDocument","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".pdf",".docx",".pptx",".md",".png",".jpg"],"options":[".pdf",".png",".jpg",".jpeg",".docx",".pptx",".md",".markdown"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"lang","paramType":"dropdown","required":false,"default":"auto","options":["auto","en","cs","ct"]}},{{"name":"include_structured_output","paramType":"bool","required":false,"default":false}}],"useWhen":["Need Markdown document content (and optional structured JSON) per file (PDF, Office, Markdown, or images)."],"rules":["filename filters files by basename (* and ?); empty reads all matching extensions.","Adds xdoc_content and xdoc_content_by_page Markdown columns per successful row.","include_structured_output=true adds xdoc_content_structure; there is no document column.","OCR runs when native text is below ocr_text_threshold or the page is image-based.","AcroForm PDFs or a provided schema use the form OCR path.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadDuckDBInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".duckdb",".db"],"options":[".duckdb",".db"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"table_name","paramType":"str","required":false}},{{"name":"limit","paramType":"int","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"sql","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}},{{"name":"add_source_columns","paramType":"bool","required":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Query tables or run SQL against .duckdb/.db files from a file list."],"rules":["Input must be a file-list dataset from a listing tool.","Provide table_name or sql; at least one should yield rows per matched file.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","First matched file establishes base schema unless use_file_as_baseFormat is set.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadExcelInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".xlsx",".xls"],"options":[".xlsx",".xls"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"sheet_name","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"header_row","paramType":"int","required":false,"default":0}},{{"name":"skip_rows","paramType":"int","required":false,"default":0}},{{"name":"max_rows","paramType":"str","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"use_file_as_baseFormat_sheet","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Load XLSX/XLS worksheets from a file list into a merged dataset."],"rules":["sheet_name may be a sheet name or zero-based index.","filename filters files by basename (* and ? wildcards).","Empty filename reads all matching extensions.","Same excel_configuration applies to all matched files.","First matched file is base schema unless use_file_as_baseFormat is set.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadFile","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":["*"],"options":["*",".pdf",".docx",".xlsx",".csv",".txt",".json",".xml",".png",".jpg"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}}],"useWhen":["Download raw file_bytes after a List*Files step for attachments or custom handling."],"rules":["Returns one row per matched file; preserves list columns and adds file_bytes.","Supports OneDrive, SharePoint, Dropbox, and local/network sources.","Folder rows are skipped; only file rows are read.","Use filename and extensions to narrow the list before downloading bytes.","Downstream SendEmail can attach via attachment_2=[file_bytes].","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadForms","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".pdf"],"options":[".pdf",".png",".jpg",".jpeg"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"lang","paramType":"dropdown","required":false,"default":"auto","options":["auto","en","cs","ct"]}},{{"name":"schema","paramType":"multi_line","required":false,"valueShape":"Multi-line text"}}],"useWhen":["OCR scanned forms or form-like PDFs and return aix.document.ocr structured envelopes."],"rules":["filename filters files by basename (* and ?); empty reads all matching extensions.","Writes aix.document.ocr JSON to the result column.","Without schema, uses the default form extraction plan.","With schema, uses it as the field extraction plan.","OCR runs on PDF pages when native text is below ocr_text_threshold.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadImage","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":false,"default":[".png"],"options":[".png",".jpg",".jpeg",".bmp",".tif",".tiff",".webp"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"lang","paramType":"dropdown","required":false,"default":"auto","options":["auto","en","cs","ct"]}}],"useWhen":["OCR image files (PNG, JPG, TIFF, etc.) from a file list for plain text per row."],"rules":["Input must be a file-list dataset from a listing tool.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","Empty filename reads all files that match extensions.","Adds OCR plain text to result_column (default ocr_text) and structured aix.document.ocr payload to details_column (default ocr_result).","Folder rows are skipped; only image file rows are processed.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadJSONInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".json",".jsonl"],"options":[".json",".jsonl"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"record_path","paramType":"str","required":false}},{{"name":"encoding","paramType":"dropdown","required":false,"default":"Auto","options":["Auto","UTF-8","ANSI","Unicode","Latin-1","ASCII","GBK","GB2312","Big5","UTF-8 with BOM"]}},{{"name":"max_rows","paramType":"str","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Load JSON or JSONL from a file list and flatten nested objects into columns."],"rules":["Only matching extensions are processed.","filename filters files by basename (* and ? wildcards).","Nested keys become dot-style column names.","First matched file is base schema unless use_file_as_baseFormat is set.","record_path selects a nested array to flatten when present.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadParquetFile","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".parquet"],"options":[".parquet"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":true}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Read .parquet files from a file list into a merged columnar dataset."],"rules":["Input must be a file-list dataset from a listing tool.","Only files matching the configured extensions should be processed.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","First matched file establishes base schema unless use_file_as_baseFormat is set.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadSalesforceInput","category":"read","args":[{{"name":"connection_id","paramType":"str","required":false}},{{"name":"instance_url","paramType":"str","required":false}},{{"name":"access_token","paramType":"str","required":false}},{{"name":"soql","paramType":"multi_line","required":true,"valueShape":"Multi-line text"}},{{"name":"api_version","paramType":"str","required":false,"default":"v59.0"}},{{"name":"limit","paramType":"int","required":false}},{{"name":"paginate","paramType":"bool","required":false,"default":true}},{{"name":"timeout","paramType":"int","required":false,"default":60}},{{"name":"verify_ssl","paramType":"bool","required":false,"default":true}}],"useWhen":["Query Salesforce objects with SOQL and return records as a dataset."],"rules":["soql is required.","Use connection_id for platform-resolved credentials, or instance_url plus access_token when connection_id is omitted.","When paginate is enabled, follows nextRecordsUrl until complete or limit is reached.","limit caps total rows after pagination when set."]}},{{"toolCode":"ReadTextInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".csv",".txt"],"options":[".csv",".txt"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"encoding","paramType":"dropdown","required":false,"default":"Auto","options":["Auto","UTF-8","ANSI","Unicode","Latin-1","ASCII","GBK","GB2312","Big5","UTF-8 with BOM"]}},{{"name":"header_row","paramType":"int","required":false,"default":0}},{{"name":"skip_rows","paramType":"int","required":false,"default":0}},{{"name":"max_rows","paramType":"str","required":false}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Load CSV, TSV, or delimited TXT from a file list into merged dataset rows."],"rules":["Input must be a file-list dataset from a listing tool.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","Empty filename reads all files that match extensions.","schema_mode name aligns columns by name; position aligns by column order.","First matched file establishes base schema unless use_file_as_baseFormat is set.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadXmlAYXInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".yxmd",".yxmc",".yxwz",".xml"],"options":[".yxmd",".yxmc",".yxwz",".xml"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":true}}],"useWhen":["Parse Alteryx workflow files (YXMD, YXMC, YXWZ) into SmartFlow graph-ready tool rows."],"rules":["filename filters files by basename (* and ? wildcards).","Only matching extensions are processed.","schema_mode name aligns by column name; position aligns by order.","Missing use_file_as_baseFormat uses the first matching file as base schema.","Output rows are graph-ready with tool ids, connections, and configuration JSON.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadXMLInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".xml"],"options":[".xml"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"output_mode","paramType":"dropdown","required":false,"default":"record","options":["record","text"]}},{{"name":"record_path","paramType":"str","required":false}},{{"name":"flatten_nested","paramType":"bool","required":false,"default":true}},{{"name":"include_attributes","paramType":"bool","required":false,"default":true}},{{"name":"attribute_prefix","paramType":"str","required":false,"default":"@"}},{{"name":"text_field_name","paramType":"str","required":false,"default":"#text"}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":true}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Parse standard XML from a file list into dataset rows or raw XML text."],"rules":["filename filters files by basename (* and ? wildcards).","output_mode record parses XML into rows; text returns raw XML per file.","record_path sets the repeated element for row mode; null means infer it.","flatten_nested flattens nested XML into column paths.","schema_mode name aligns by column name; position aligns by order.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"ReadYXDBInput","category":"read","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"extensions","paramType":"multi_dropdown","required":true,"default":[".yxdb"],"options":[".yxdb"],"valueShape":"JSON string, e.g. \"[\\\".xlsx\\\",\\\".xls\\\"]\""}},{{"name":"filename","paramType":"str","required":false}},{{"name":"max_files","paramType":"int","required":false}},{{"name":"use_file_as_baseFormat","paramType":"str","required":false}},{{"name":"schema_mode","paramType":"dropdown","required":false,"default":"name","options":["name","position"]}},{{"name":"add_source_columns","paramType":"bool","required":false,"default":true}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Read Alteryx .yxdb files from a file list into dataset rows."],"rules":["Input must be a file-list dataset from a listing tool.","Only files matching the configured extensions should be processed.","filename filters the input file list by basename using an exact name or wildcard pattern (* and ?).","First matched file establishes base schema unless use_file_as_baseFormat is set.","data requires prior ListLocalFiles, ListSharePointFiles, or ListOneDriveFiles; not valid as step 1."]}},{{"toolCode":"RegEx","category":"parse","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source_column","paramType":"column","required":true}},{{"name":"pattern","paramType":"multi_line","required":true,"valueShape":"Multi-line text"}},{{"name":"mode","paramType":"dropdown","required":true,"default":"parse","options":["parse","match","replace","tokenize"]}},{{"name":"output_columns","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"match_column","paramType":"str","required":false,"default":"regex_match"}},{{"name":"replace_with","paramType":"str","required":false,"default":""}},{{"name":"output_column","paramType":"str","required":false}},{{"name":"case_insensitive","paramType":"bool","required":false,"default":true}},{{"name":"keep_source","paramType":"bool","required":false,"default":true}}],"useWhen":["Extract, test, replace, or tokenize text with a regular expression."],"rules":["mode parse or tokenize needs pattern capture groups and output_columns; match adds a boolean; replace writes to output_column or source.","parse/match/replace/tokenize are mutually exclusive behaviors — pick mode by desired output shape."]}},{{"toolCode":"RemoveDuplicate","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"duplicate_columns","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"keep","paramType":"dropdown","required":false,"default":"first","options":["first","last","remove"]}}],"useWhen":["Deduplicate rows by key columns or the full row."],"rules":["Empty duplicate_columns compares all columns; keep first, last, or remove drops duplicate groups accordingly."]}},{{"toolCode":"RemoveEmptyRow","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"check_columns","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"mode","paramType":"dropdown","required":false,"default":"all_empty","options":["all_empty","any_empty"]}}],"useWhen":["Remove rows that are entirely blank or blank in selected columns."],"rules":["check_columns * or empty evaluates all columns; mode all_empty vs any_empty controls which empty rows are removed."]}},{{"toolCode":"ReplaceValues","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"columns","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}},{{"name":"find","paramType":"str","required":true}},{{"name":"replace","paramType":"str","required":true}},{{"name":"match_mode","paramType":"dropdown","required":true,"default":"exact","options":["exact","contains"]}},{{"name":"case_sensitive","paramType":"bool","required":true,"default":false}}],"useWhen":["Map known literal or substring values in specific columns."],"rules":["One or more column-scoped find/replace rules; match_mode exact vs contains (substring/regex-style for strings)."]}},{{"toolCode":"ResetProjectFiles","category":"output","args":[{{"name":"project_id","paramType":"project_id","required":true}},{{"name":"delete_input","paramType":"bool","required":false,"default":false}}],"useWhen":["Clear working files and file records before SyncProjectInputFile rebuilds the project."],"rules":["data is required and must include project_id.","Always deletes local-network working-folder files and all project file records.","Deletes local-network input-folder files only when delete_input is true.","Returns a reset summary, not file bytes."]}},{{"toolCode":"RunningTotal","category":"transform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source_column","paramType":"column","required":true}},{{"name":"output_column","paramType":"str","required":false}},{{"name":"aggregate","paramType":"dropdown","required":true,"default":"sum","options":["sum","count","min","max","average"]}},{{"name":"group_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"sort","paramType":"sort_table","required":false}}],"useWhen":["Cumulative sum or running min/max over ordered rows within groups."],"rules":["Requires source_column and aggregate (sum, count, min, max, average); adds one running column, preserves others.","group_by restarts the running aggregate per partition; optional sort (same shape as SortData) orders rows first."]}},{{"toolCode":"RunSmartflow","category":"developer","args":[{{"name":"smartflow_pipeline_id","paramType":"smartflow_pipeline_id","required":true}},{{"name":"smartflow_user_query","paramType":"smartflow_user_query","required":false}}],"useWhen":["Invoke an existing Smartflow Pipeline by ID from the current workflow (subflow/macro)."],"rules":["smartflow_pipeline_id is the id of the smartflow pipeline to run.","smartflow_user_query keys match child step id or interfaceKey.","Each override targets a child UserData, UserList, UserDataColumn, or UserQuery step via overrideTool."]}},{{"toolCode":"Sample","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"mode","paramType":"dropdown","required":true,"default":"First","options":["First","Last","Skip","OneInN","FirstPercent","LastPercent","Random"]}},{{"name":"n","paramType":"int","required":true,"default":1}},{{"name":"group_fields","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}}],"useWhen":["Take first/last row per group, skip preamble rows, or thin data for preview."],"rules":["definitions must include mode and n; optional group_fields samples each group independently.","First, Last, Skip, OneInN, FirstPercent, LastPercent, and Random modes select rows only — no new columns."]}},{{"toolCode":"SaveFileOutput","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"folder_path","paramType":"str","required":true}},{{"name":"filename","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"options":["txt","md","html","csv","json","xlsx","parquet","duckdb","db","docx","pptx","png","jpg","jpeg","webp","gif","bmp","tif","tiff"]}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"apply_quote","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}},{{"name":"sheet_name","paramType":"str","required":false,"default":"Sheet1"}},{{"name":"overwrite","paramType":"bool","required":false,"default":true}},{{"name":"create_folder","paramType":"bool","required":false,"default":true}}],"useWhen":["Persist workflow output to a local or UNC/network folder."],"rules":["folder_path and filename required when serializing datasets; file_bytes rows need filename with optional [field_name], [datetime], [date] tokens.","output_format selects serialization (csv, xlsx, docx, pptx, etc.); extension applied from format.","Local or UNC paths; overwrite and create_folder control replace and missing-folder behavior."]}},{{"toolCode":"SaveToKnowledgeBase","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"knowledge_base_id","paramType":"knowledge_base_id","required":true}},{{"name":"filename","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"options":["txt","md","html","csv","json","xlsx","parquet","duckdb","db","docx","pptx","png","jpg","jpeg","webp","gif","bmp","tif","tiff"]}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"apply_quote","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}},{{"name":"sheet_name","paramType":"str","required":false,"default":"Sheet1"}},{{"name":"overwrite","paramType":"bool","required":false,"default":true}}],"useWhen":["Persist workflow output into a knowledge base."],"rules":["knowledge_base_id required; filename required when serializing datasets; file_bytes rows need filename with optional [field_name], [datetime], [date] tokens.","output_format selects serialization (csv, xlsx, docx, pptx, etc.); extension applied from format.","overwrite controls replace when a file with the same name already exists in the knowledge base."]}},{{"toolCode":"SaveOutlookAttachment","category":"list_source","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source","paramType":"dropdown","required":false,"default":"onedrive","options":["onedrive","sharepoint","network"]}},{{"name":"folder_path","paramType":"str","required":true}},{{"name":"filename","paramType":"str","required":false,"default":"[original_filename]"}},{{"name":"library","paramType":"str","required":false,"default":"Documents"}}],"useWhen":["Save attachments from Outlook emails."],"rules":["data rows need id or email_id and mailbox; skips rows where hasAttachment is false.","source onedrive|sharepoint|network; folder_path required; library for SharePoint only.","Saves microsoft.graph.fileAttachment only; optional filename tokens [user_id], [current_datetime], [original_filename]."]}},{{"toolCode":"SaveToDropbox","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"connection_id","paramType":"str","required":true}},{{"name":"folder_path","paramType":"str","required":false,"default":""}},{{"name":"filename","paramType":"str","required":true}},{{"name":"output_format","paramType":"dropdown","required":true,"default":"csv","options":["txt","md","csv","json","xlsx","parquet","duckdb","docx","pptx","png","jpg","jpeg","webp","gif","bmp","tif","tiff"]}},{{"name":"upload_mode","paramType":"dropdown","required":false,"default":"overwrite","options":["overwrite","add","update"]}}],"useWhen":["Upload workflow output to Dropbox using a registered connection_id."],"rules":["connection_id from CreateDropboxConnection is required in definitions.","Same serialization formats as SaveToOneDrive; upload_mode overwrite|add|update when the path exists.","At least one input row required to upload."]}},{{"toolCode":"SaveToOneDrive","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"user_id","paramType":"str","required":true}},{{"name":"folder_path","paramType":"str","required":false}},{{"name":"filename","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"options":["txt","md","html","csv","json","xlsx","parquet","duckdb","db","docx","pptx","png","jpg","jpeg","webp","gif","bmp","tif","tiff"]}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"apply_quote","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}},{{"name":"sheet_name","paramType":"str","required":false,"default":"Sheet1"}}],"useWhen":["Export workflow files or tables to a user's OneDrive folder."],"rules":["Same serialization and filename token rules as SaveFileOutput; requires user_id, folder_path, filename, and output_format when writing datasets.","file_bytes rows from Compose* need filename per row; cloud path is OneDrive under the signed-in tenant."]}},{{"toolCode":"SaveToSharePoint","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"library_name","paramType":"str","required":true,"default":"Documents"}},{{"name":"folder_path","paramType":"str","required":false}},{{"name":"filename","paramType":"str","required":false}},{{"name":"output_format","paramType":"dropdown","required":false,"default":"xlsx","options":["txt","md","html","csv","json","xlsx","parquet","duckdb","db","docx","pptx","png","jpg","jpeg","webp","gif","bmp","tif","tiff"]}},{{"name":"sheet_name","paramType":"str","required":false,"default":"Sheet1"}},{{"name":"delimiter","paramType":"str","required":false,"default":","}},{{"name":"quote_char","paramType":"str","required":false,"default":"\""}},{{"name":"apply_quote","paramType":"bool","required":false,"default":false}},{{"name":"infer_types","paramType":"bool","required":false,"default":true}}],"useWhen":["Team or site document library export from workflow data."],"rules":["library_name is required; same serialization and filename tokens as SaveToOneDrive.","file_bytes rows need filename per row; folder_path is within the chosen SharePoint library."]}},{{"toolCode":"SearchNews","category":"list_source","args":[{{"name":"query","paramType":"str","required":true}},{{"name":"when","paramType":"dropdown","required":true,"default":"24h","options":["1h","24h","7d","14d","30d","all"]}},{{"name":"max_results","paramType":"int","required":false,"default":50}}],"useWhen":["News headline dataset without a search API key."],"rules":["query required; optional when recency filter (e.g. 7d, 30d) and max_results cap.","Google News RSS feed — headline/link oriented rows, not full article scrape."]}},{{"toolCode":"SelectColumn","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"columns","paramType":"select_table","required":true}},{{"name":"include_unknown_fields","paramType":"bool","required":false}}],"useWhen":["Keep, drop, rename, or reorder columns when names are known at design time."],"rules":["include_unknown_fields true: drop only columns marked is_selected false and keep unlisted columns; false: keep only is_selected true rows in config order.","Map Alteryx *Unknown to include_unknown_fields, not to a columns[] field name.","Does not filter rows or compute values.","columns[] JSON: {{field, rename?, is_selected:true}} per kept column; missing/false is_selected skips row.","Downstream [ColumnName] uses rename when set."]}},{{"toolCode":"SendEmail","category":"output","args":[{{"name":"data","paramType":"step_output","required":false}},{{"name":"mailbox","paramType":"str","required":true}},{{"name":"to","paramType":"column","required":true}},{{"name":"cc","paramType":"column","required":false}},{{"name":"bcc","paramType":"column","required":false}},{{"name":"subject","paramType":"column","required":true}},{{"name":"body","paramType":"column","required":true}},{{"name":"body_format","paramType":"dropdown","required":false,"default":"auto","options":["auto","html","plain"]}},{{"name":"add_attachment","paramType":"bool","required":false,"default":false}},{{"name":"attachment","paramType":"column","required":false}},{{"name":"attachment_filename","paramType":"column","required":false}},{{"name":"add_attachment_2","paramType":"bool","required":false,"default":false}},{{"name":"attachment_2","paramType":"column","required":false}},{{"name":"attachment_filename_2","paramType":"column","required":false}},{{"name":"save_as_draft","paramType":"bool","required":false,"default":true}}],"useWhen":["Send or draft Outlook email per row with optional attachments."],"rules":["One Outlook message per input row via Microsoft Graph; field values use [column] tokens or literals in definitions.","save_as_draft true keeps messages in Drafts; false sends immediately.","Attachments from [file_bytes] or local [file_path]; ComposeHTML [output] with html uses text/html when body_format is auto.","Rows missing mailbox, To, Subject, or Body are skipped."]}},{{"toolCode":"SendWhatsappMessage","category":"output","args":[{{"name":"data","paramType":"step_output","required":false}},{{"name":"from_number_id","paramType":"str","required":true}},{{"name":"to_number","paramType":"str","required":true}},{{"name":"to_is_field","paramType":"bool","required":false,"default":true}},{{"name":"message","paramType":"str","required":true}},{{"name":"message_is_field","paramType":"bool","required":false,"default":true}},{{"name":"enabled","paramType":"bool","required":false,"default":true}}],"useWhen":["Send outbound WhatsApp notifications from workflow data."],"rules":["One message per row when data is wired; static to_number/message when data is empty.","When *_is_field is true, the value names a column; rows missing to_number or message are skipped."]}},{{"toolCode":"SerpAPI","category":"list_source","args":[{{"name":"query","paramType":"str","required":true}},{{"name":"api_key","paramType":"str","required":true}},{{"name":"num_results","paramType":"int","required":false,"default":10}},{{"name":"engine","paramType":"dropdown","required":true,"default":"google","options":["google","bing"]}},{{"name":"recency","paramType":"dropdown","required":false,"options":["24h","7d","14d","30d","60d"]}},{{"name":"geolocation","paramType":"str","required":false}},{{"name":"include_news","paramType":"bool","required":false}},{{"name":"include_maps","paramType":"bool","required":false}},{{"name":"include_shopping","paramType":"bool","required":false}}],"useWhen":["Google or Bing web search results as a dataset."],"rules":["query and api_key required; engine google|bing; optional recency, geolocation, include_news|maps|shopping.","Returns structured search result rows (snippets and links), not full page text."]}},{{"toolCode":"SortData","category":"preparation","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"sort","paramType":"sort_table","required":true}}],"useWhen":["Order rows before MultiRowFormula, RunningTotal, or reporting steps."],"rules":["sort keys apply in array order; does not change columns."]}},{{"toolCode":"SummarizeData","category":"transform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"group_by","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"action","paramType":"summarize_table","required":true}},{{"name":"concat_separator","paramType":"str","required":false,"default":""}}],"useWhen":["Group-by totals, counts, and distinct metrics in long format."],"rules":["definitions: optional group_by, then action[] aggregations; omit group_by to collapse the full dataset to one row.","Only action rows with is_selected true are emitted; concat uses concat_separator when action is concat.","action[] JSON: each row {{field, action, rename, is_selected:true}}; rename = downstream [ColumnName].","Default agg name = action_field if rename omitted; set rename for stable refs.","Per-row group counts need Join back to detail rows on group key."]}},{{"toolCode":"SyncProjectInputFile","category":"list_source","args":[{{"name":"data","paramType":"step_output","required":true}}],"useWhen":["Discover files in a project before a Read* or extraction step."],"rules":["project is required and identifies the project to list files from.","project may be a string or an array.","Sync project input files into the working folder."]}},{{"toolCode":"TagOutlookCategory","category":"output","args":[{{"name":"mailbox","paramType":"str","required":true}},{{"name":"data","paramType":"step_output","required":true}},{{"name":"column_list","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"column_tag","paramType":"str","required":false}}],"useWhen":["Tag Outlook messages using values from dataset columns (optionally with column_tag prefix)."],"rules":["data must be Outlook email records with email_id or id.","column_list values become Outlook category tags.","column_tag is an optional prefix for category names.","Rows without a valid email ID fail and are not tagged.","Returns input rows plus tag_category_status.","Updates Outlook categories via Microsoft Graph (side effect)."]}},{{"toolCode":"TextToColumn","category":"parse","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source_column","paramType":"column","required":true}},{{"name":"delimiter","paramType":"str","required":true,"default":","}},{{"name":"new_columns","paramType":"list","required":false,"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"new_column_prefix","paramType":"str","required":false}},{{"name":"keep_source","paramType":"bool","required":false,"default":false}},{{"name":"trim_values","paramType":"bool","required":false,"default":true}},{{"name":"max_columns","paramType":"int","required":false}}],"useWhen":["Split one delimited text field into several columns on each row."],"rules":["Splits source_column on delimiter into multiple columns on the same row.","new_columns fixes output headers; otherwise new_column_prefix + index names columns.","Multi-character delimiter strings treat each character as a separate delimiter (Alteryx-style)."]}},{{"toolCode":"TextToRow","category":"parse","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"source_column","paramType":"column","required":true}},{{"name":"delimiter","paramType":"str","required":true,"default":","}},{{"name":"output_column","paramType":"str","required":false}},{{"name":"keep_source","paramType":"bool","required":false,"default":false}},{{"name":"trim_values","paramType":"bool","required":false,"default":true}},{{"name":"max_rows","paramType":"int","required":false}},{{"name":"skip_empty","paramType":"bool","required":false,"default":false}}],"useWhen":["Explode a delimited list in one column into one row per value."],"rules":["Each input row becomes one output row per split token from source_column.","Empty output_column replaces source_column in place; skip_empty omits blank tokens.","Multi-character delimiter strings treat each character as a separate delimiter (Alteryx-style)."]}},{{"toolCode":"TransposeData","category":"transform","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"key_fields","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}},{{"name":"data_fields","paramType":"column_list","required":true,"valueShape":"Comma-separated column names"}}],"useWhen":["Convert wide measure columns to long name/value rows."],"rules":["key_fields stay fixed; each data_field becomes a Name/Value pair row (unpivot wide measures)."]}},{{"toolCode":"Union","category":"combine","args":[{{"name":"data","paramType":"multi_step_output","required":true}},{{"name":"mode","paramType":"dropdown","required":true,"default":"name"}},{{"name":"include_extra_columns","paramType":"bool","required":false,"default":true}}],"useWhen":["Stack two datasets when column names or positions only partly match."],"rules":["mode name aligns columns by header (include_extra_columns controls unmatched right columns); mode position aligns by column index.","Stacks rows by column name; no _left/_right column suffixes."]}},{{"toolCode":"UpdateInstantMessage","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"eval_column","paramType":"column_list","required":false,"valueShape":"Comma-separated column names"}},{{"name":"columns","paramType":"str","required":false}}],"useWhen":["Write back classification or status on instant messages from ListInstantMessages."],"rules":["Patches IM records (Teams, Line, WhatsApp) from data using eval_column and columns (classification, category, sensitivity).","Side effect: updates message metadata on the messaging platform."]}},{{"toolCode":"UpdateProjectFiles","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"status","paramType":"dropdown","required":false,"options":["new","changed","processed","deleted","failed","pending","approved","not_approved","completed"]}},{{"name":"extract_text","paramType":"column","required":false}},{{"name":"extract_json","paramType":"column","required":false}}],"useWhen":["Write back project file status after listing or reviewing working files."],"rules":["data is required and must include project file identifiers (file_id).","status is required and must be one of new, pending, approved, not_approved.","extract_text is optional and names the input column with extracted plain text to persist.","extract_json is optional and names the input column with extracted JSON to persist.","Updates project working-file records; returns updated file metadata, not file bytes."]}},{{"toolCode":"UserData","category":"input","args":[{{"name":"data","paramType":"step_output","required":false}}],"useWhen":["Capture free-form user text for downstream steps (chat-enabled or macro interface)."],"rules":["Macro/user input step (is_variable); optional upstream data passthrough.","Runtime value supplied at execution or via RunSmartflow smartflow_user_query override."]}},{{"toolCode":"UserDataColumn","category":"input","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"column","paramType":"column","required":true}}],"useWhen":["Let the user choose or confirm one field from an upstream dataset at run time."],"rules":["Requires upstream data and column name; exposes one column value as user macro input.","Often paired with UserData or RunSmartflow overrides on the same interface key."]}},{{"toolCode":"UserList","category":"input","args":[{{"name":"query_list","paramType":"multi_line_list","required":true}}],"useWhen":["User-provided list turned into one row per element (JSON array in query_list)."],"rules":["definitions must include query_list.","query_list MUST be a JSON array string, e.g. \"[\\\"1\\\",\\\"2\\\",\\\"3\\\"]\".","Each array element becomes one dataset row.","Do NOT use newline-separated text (e.g. \"1\\n2\\n3\")."]}},{{"toolCode":"UserProject","category":"input","args":[{{"name":"project_id","paramType":"project_id","required":true}},{{"name":"process_name","paramType":"str","required":false}},{{"name":"project_file_id","paramType":"project_file_id","required":false}}],"useWhen":["User-provided project and file ids."],"rules":["definitions must include project_id, process_name and file_id.","project_id, process_name and file_id MUST be strings."]}},{{"toolCode":"UserQuery","category":"input","args":[{{"name":"query","paramType":"multi_line","required":true,"valueShape":"Multi-line text"}}],"useWhen":["Pass one user prompt string into AiLlmQuery {{query}} or search tools."],"rules":["definitions must include query string.","Tool returns plain text data output."]}},{{"toolCode":"UserTable","category":"input","args":[{{"name":"query_table","paramType":"input_table","required":true}}],"useWhen":["User-editable CSV-style table input at run time (macro or chat)."],"rules":["definitions.query_table is CSV-style text; parsed into rows for downstream tools."]}},{{"toolCode":"WriteDatabase","category":"output","args":[{{"name":"data","paramType":"step_output","required":true}},{{"name":"database_id","paramType":"database_id","required":true}},{{"name":"table_name","paramType":"str","required":true}},{{"name":"output_mode","paramType":"dropdown","required":true,"default":"add_to_existing","options":["add_to_existing","replace_existing_data","replace_table","create_new_only","update_existing_records"]}},{{"name":"key_columns","paramType":"list","required":false,"default":[],"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"update_columns","paramType":"list","required":false,"default":[],"valueShape":"JSON string, e.g. \"[\\\"Sheet1\\\"]\""}},{{"name":"batch_size","paramType":"int","required":false,"default":2000}}],"useWhen":["Write a dataset to a database table."],"rules":["add_to_existing inserts into an existing table.","replace_existing_data clears rows, keeps structure, then inserts.","replace_table drops and recreates the table from the dataset.","create_new_only creates the table only if missing.","update_existing_records requires key_columns; empty update_columns updates all non-key columns.","Existing-table modes write only matching columns; extra dataset columns are ignored."]}}]$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'smartflow_expression_reference';
    v_value:=  $prompt${{"usedByTools":["ApplyFormula","FilterData","MultiFieldFormula","MultiRowFormula","DynamicSelectColumn","GenerateRows"],"syntax":{{"fieldReference":"[ColumnName]","stringLiteral":"'text'","booleanValues":["true","false"],"booleanOperators":["and","or","!","not"],"comparisonOperators":["=","!=",">",">=","<","<="],"membershipOperators":["in","not in"],"arithmeticOperators":["+","-","*","/","%"],"textOperators":["&"],"conditionals":["IIF(condition,trueValue,falseValue)","switch expr case value then result ... default result endswitch"]}},"functions":{{"null":[{{"name":"IsNull","signature":"IsNull(value)","returns":"boolean"}},{{"name":"IsEmpty","signature":"IsEmpty(value)","returns":"boolean","note":"true for null or empty values; use !IsEmpty(value) when a value must be present"}},{{"name":"COLREF","signature":"COLREF(columnName)","returns":"column value","note":"dynamic column lookup; macro/advanced use"}},{{"name":"Null","signature":"Null()","returns":"null"}}],"string":[{{"name":"Contains","signature":"Contains(text,substring)","returns":"boolean"}},{{"name":"StartsWith","signature":"StartsWith(text,prefix)","returns":"boolean"}},{{"name":"EndsWith","signature":"EndsWith(text,suffix)","returns":"boolean"}},{{"name":"Trim","signature":"Trim(text)","returns":"string"}},{{"name":"UpperCase","signature":"UpperCase(text)","returns":"string"}},{{"name":"LowerCase","signature":"LowerCase(text)","returns":"string"}},{{"name":"Replace","signature":"Replace(text,find,replaceWith)","returns":"string"}},{{"name":"Regex_replace","signature":"Regex_replace(text,pattern,replacement)","returns":"string","note":"replacement supports $1,$2,$3 capture groups"}},{{"name":"Left","signature":"Left(text,length)","returns":"string"}},{{"name":"Right","signature":"Right(text,length)","returns":"string"}},{{"name":"Substring","signature":"Substring(text,start[,length])","returns":"string"}},{{"name":"FindString","signature":"FindString(text,substring)","returns":"integer"}},{{"name":"Len","signature":"Len(text)","returns":"integer"}},{{"name":"CountWords","signature":"CountWords(text)","returns":"integer","note":"counts English text by space-separated words and Chinese text by individual Chinese characters"}}],"conversion":[{{"name":"ToString","signature":"ToString(value[,format])","returns":"string"}},{{"name":"ToNumber","signature":"ToNumber(value)","returns":"number"}}],"numeric":[{{"name":"Round","signature":"Round(value[,digits])","returns":"number"}},{{"name":"Abs","signature":"Abs(value)","returns":"number"}},{{"name":"Ceil","signature":"Ceil(value)","returns":"number"}},{{"name":"Floor","signature":"Floor(value)","returns":"number"}},{{"name":"Min","signature":"Min(value1,value2)","returns":"number"}},{{"name":"Max","signature":"Max(value1,value2)","returns":"number"}}],"datetime":[{{"name":"DateTimeNow","signature":"DateTimeNow()","returns":"datetime"}},{{"name":"DateTimeParse","signature":"DateTimeParse(value[,format])","returns":"datetime","note":"format may be 'auto' or omitted"}},{{"name":"DateTimeFormat","signature":"DateTimeFormat(datetime,format)","returns":"string"}},{{"name":"DateTimeAdd","signature":"DateTimeAdd(datetime,amount,unit)","returns":"datetime","note":"unit: day/week/month/year/quarter/hour/minute/second"}},{{"name":"DateTimeDiff","signature":"DateTimeDiff(start,end,unit)","returns":"number","note":"end minus start; unit: day/week/month/year/quarter/hour/minute/second"}},{{"name":"Date","signature":"Date(value[,format])","returns":"date","note":"returns date at 00:00:00; format may be 'auto' or omitted"}}],"collection":[{{"name":"List","signature":"List(a,b,...)","returns":"list"}}],"conditional":[{{"name":"IIF","signature":"IIF(condition,trueValue,falseValue)","returns":"value","note":"preferred conditional; nest IIF for nested conditions"}}]}},"rules":["Fields: [ColumnName]; strings: 'text'.","Canonical boolean syntax: use only and, or, !, not; never generate, preserve, or copy && or ||; convert && to and and || to or.","Comparisons: =,!=,>,>=,<,<=.","Conditionals: use IIF(condition,trueValue,falseValue); nest IIF when needed; do not generate if...then...else...endif.","Any expression-like input from another stage is logical intent only; rewrite it into this Expression Reference syntax before output.","For null-or-empty checks, use IsEmpty(value) when both null and empty values should be treated as empty; use !IsEmpty(value) when the value must be present.","Default type is Auto; use a specific supported type only when required.","Supported types: Auto,String,Boolean,Integer,Number,Date,DateTime,Decimal(1)..Decimal(6).","DateTimeDiff(start,end,unit)=end-start; units: day/week/month/year/quarter/hour/minute/second.","DateTimeParse/Date accept optional format; use 'auto' or omit to auto-detect.","Membership: [Field] in ('a','b') or [Field] not in ('a','b').","Text concatenation: use + or &."],"examples":[{{"field":"FullName","expression":"[FirstName]+' '+[LastName]"}},{{"field":"TaxRate","type":"Decimal(2)","expression":"0.056"}},{{"field":"Total","type":"Decimal(4)","expression":"[Amount]*(1+[TaxRate])"}},{{"field":"AmountGroup","expression":"IIF([Amount]>100,'HIGH','LOW')"}},{{"field":"Status","expression":"IIF(!IsEmpty([Amount]) and [Amount]>100,'HIGH','LOW')"}},{{"field":"HasValue","expression":"!IsEmpty([Value])"}},{{"field":"DescriptionWordCount","expression":"CountWords([Description])"}}],"toolVariants":{{"ApplyFormula":{{"param":"formula","fieldReference":"[ColumnName]","outputTypes":["auto","string","boolean","integer","number","date","datetime","decimal(1)","decimal(2)","decimal(3)","decimal(4)","decimal(5)","decimal(6)"],"syntax":{{"fieldReference":"[ColumnName]","stringLiteral":"'text'","conditional":"IIF(condition,trueValue,falseValue)"}}}},"FilterData":{{"param":"filter_expr","fieldReference":"[ColumnName]","booleanOnly":true}},"MultiFieldFormula":{{"param":"expression","fieldReference":"[_CurrentField_]","note":"same engine as ApplyFormula after current-field substitution"}},"MultiRowFormula":{{"param":"expression","fieldReference":"[ColumnName]","rowReference":"[Row+N:ColumnName] or [Row-N:ColumnName]","note":"offsets bounded by num_rows; group_by partitions offsets"}},"DynamicSelectColumn":{{"param":"select_expr","fieldReference":"[Name],[Type]","booleanOnly":true,"metadataTypes":["auto","string","boolean","integer","number","date","datetime","decimal(1)","decimal(2)","decimal(3)","decimal(4)","decimal(5)","decimal(6)"],"note":"evaluates column metadata; true keeps column"}},"GenerateRows":{{"params":["init_expression","condition_expression","loop_expression"],"fieldReference":"[ColumnName]"}}}}}}$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'PPTXSchema';
    v_value:=  $prompt${{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "AiX PPTXSchema",
  "description": "Deck plan consumed by ComposePPTX. Root object is the schema (do not wrap under pptxschema or result). Each slide layout name and allowed fields come from layout_catalog; use only fields listed for the chosen layout.",
  "type": "object",
  "required": ["slides"],
  "properties": {{
    "presentation": {{
      "type": "object",
      "properties": {{
        "title": {{ "type": "string", "minLength": 1 }},
        "subtitle": {{ "type": "string" }},
        "templateFile": {{ "type": "string" }}
      }},
      "additionalProperties": true
    }},
    "slides": {{
      "type": "array",
      "minItems": 1,
      "items": {{ "$ref": "#/$defs/slide" }}
    }},
    "dataBindings": {{
      "type": "object",
      "description": "Optional alias-to-dataset-index map. Omit unless external dataset binding is requested.",
      "additionalProperties": {{
        "type": ["integer", "string"]
      }}
    }},
    "templateMapping": {{
      "$ref": "#/$defs/templateMapping",
      "description": "Usually omitted from LLM output; ComposePPTX derives mapping from template_input."
    }}
  }},
  "additionalProperties": false,
  "$defs": {{
    "slide": {{
      "type": "object",
      "description": "Layout-first slide plan. Prefer layout over legacy type. Allowed content fields depend on layout_catalog entry for layout.",
      "required": ["layout"],
      "properties": {{
        "layout": {{
          "type": "string",
          "minLength": 1,
          "description": "Must match a layout name from layout_catalog."
        }},
        "type": {{
          "type": "string",
          "enum": ["title", "section", "content", "chart", "custom"],
          "description": "Legacy routing; omit when layout is set."
        }},
        "title": {{ "type": "string" }},
        "subtitle": {{ "type": "string" }},
        "headline": {{ "type": "string" }},
        "bullets": {{
          "oneOf": [
            {{ "type": "string" }},
            {{ "type": "array", "items": {{ "type": "string" }} }}
          ]
        }},
        "chart": {{ "$ref": "#/$defs/chart" }},
        "insights": {{
          "oneOf": [
            {{ "type": "string" }},
            {{ "type": "array", "items": {{ "type": "string" }} }}
          ]
        }},
        "table": {{ "type": "object" }},
        "dataRef": {{
          "type": "string",
          "description": "Binding key into dataBindings; requires inline chart data or upstream dataset."
        }},
        "categories": {{
          "type": "array",
          "description": "Legacy inline chart categories on slide root."
        }},
        "series": {{
          "description": "Legacy inline chart series on slide root."
        }},
        "chartType": {{
          "type": "string",
          "description": "Legacy chart type on slide root."
        }},
        "data": {{ "type": "object" }},
        "panels": {{ "type": "object" }}
      }},
      "additionalProperties": false,
      "allOf": [
        {{
          "if": {{
            "anyOf": [
              {{ "required": ["chart"] }},
              {{ "properties": {{ "type": {{ "const": "chart" }} }} }}
            ]
          }},
          "then": {{
            "anyOf": [
              {{ "required": ["dataRef"] }},
              {{ "required": ["chart"] }},
              {{ "required": ["categories"] }}
            ]
          }}
        }}
      ]
    }},
    "chart": {{
      "type": "object",
      "required": ["categories", "series"],
      "properties": {{
        "chartType": {{
          "type": "string",
          "enum": ["column", "bar", "line", "pie", "area", "scatter"],
          "default": "column"
        }},
        "categories": {{
          "type": "array",
          "items": {{ "type": ["string", "number"] }}
        }},
        "series": {{
          "type": "array",
          "minItems": 1,
          "items": {{ "$ref": "#/$defs/chartSeries" }}
        }}
      }},
      "additionalProperties": false
    }},
    "chartSeries": {{
      "type": "object",
      "required": ["name", "values"],
      "properties": {{
        "name": {{ "type": "string" }},
        "values": {{
          "type": "array",
          "items": {{ "type": "number" }}
        }}
      }},
      "additionalProperties": false
    }},
    "templateMapping": {{
      "type": "object",
      "properties": {{
        "templateFile": {{ "type": "string" }},
        "templatePath": {{ "type": "string" }},
        "version": {{ "type": "string" }},
        "layouts": {{ "type": "object" }}
      }},
      "additionalProperties": true
    }}
  }}
}}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'XLSXSchema';
    v_value:=  $prompt${{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "AiX XLSXSchema",
  "description": "Workbook plan consumed by ComposeExcel. Root object is the schema (do not wrap under xlsxschema or result). Numeric cell values must be raw numbers without currency symbols or percent signs.",
  "type": "object",
  "required": ["sheets"],
  "properties": {{
    "workbook": {{
      "type": "object",
      "properties": {{
        "title": {{ "type": "string", "minLength": 1 }}
      }},
      "additionalProperties": true
    }},
    "sheets": {{
      "type": "array",
      "minItems": 1,
      "items": {{ "$ref": "#/$defs/sheet" }}
    }},
    "dataBindings": {{
      "type": "object",
      "description": "Optional alias-to-dataset-index map. Omit unless external dataset binding is requested.",
      "additionalProperties": {{
        "type": ["integer", "string"]
      }}
    }}
  }},
  "additionalProperties": false,
  "$defs": {{
    "sheet": {{
      "type": "object",
      "required": ["name"],
      "properties": {{
        "name": {{
          "type": "string",
          "minLength": 1,
          "maxLength": 31,
          "description": "Excel sheet tab name (sanitized to 31 chars)."
        }},
        "title": {{ "type": "string" }},
        "dataRef": {{
          "type": "string",
          "description": "Binding key into dataBindings for sheet-level table data."
        }},
        "rows": {{ "type": "array" }},
        "columns": {{ "type": "array" }},
        "tables": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/table" }}
        }},
        "table": {{ "$ref": "#/$defs/bindingTable" }},
        "charts": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/chart" }}
        }},
        "formats": {{
          "type": "array",
          "items": {{ "$ref": "#/$defs/format" }}
        }}
      }},
      "additionalProperties": false,
      "anyOf": [
        {{ "required": ["title"] }},
        {{ "required": ["tables"] }},
        {{ "required": ["table"] }},
        {{ "required": ["charts"] }},
        {{ "required": ["dataRef"] }},
        {{ "required": ["rows"] }},
        {{ "required": ["columns"] }}
      ]
    }},
    "table": {{
      "type": "object",
      "properties": {{
        "startCell": {{
          "type": "string",
          "pattern": "^[A-Za-z]+[0-9]+$",
          "default": "A1"
        }},
        "columns": {{
          "type": "array",
          "items": {{ "type": "string" }}
        }},
        "rows": {{
          "type": "array",
          "items": {{
            "type": "array"
          }}
        }},
        "dataRef": {{
          "type": "string",
          "description": "Binding key for table rows when not inline."
        }}
      }},
      "additionalProperties": false,
      "anyOf": [
        {{ "required": ["columns"] }},
        {{ "required": ["rows"] }},
        {{ "required": ["dataRef"] }}
      ]
    }},
    "bindingTable": {{
      "type": "object",
      "description": "Sheet-level table bound via sheet.dataRef.",
      "properties": {{
        "startCell": {{
          "type": "string",
          "pattern": "^[A-Za-z]+[0-9]+$",
          "default": "A1"
        }},
        "includeHeader": {{ "type": "boolean" }}
      }},
      "additionalProperties": false
    }},
    "chart": {{
      "type": "object",
      "required": ["categories", "series"],
      "properties": {{
        "chartType": {{
          "type": "string",
          "enum": ["column", "bar", "line", "pie", "area", "scatter"],
          "default": "column"
        }},
        "type": {{
          "type": "string",
          "description": "Legacy alias for chartType."
        }},
        "title": {{ "type": "string" }},
        "position": {{
          "type": "string",
          "pattern": "^[A-Za-z]+[0-9]+$",
          "description": "Top-left anchor cell for the chart."
        }},
        "categories": {{
          "type": "array",
          "items": {{ "type": ["string", "number"] }}
        }},
        "series": {{
          "type": "array",
          "minItems": 1,
          "items": {{ "$ref": "#/$defs/chartSeries" }}
        }}
      }},
      "additionalProperties": false
    }},
    "chartSeries": {{
      "type": "object",
      "required": ["name", "values"],
      "properties": {{
        "name": {{ "type": "string" }},
        "values": {{
          "type": "array",
          "items": {{ "type": "number" }}
        }}
      }},
      "additionalProperties": false
    }},
    "format": {{
      "type": "object",
      "required": ["range"],
      "properties": {{
        "range": {{
          "type": "string",
          "description": "A1-style cell or range (e.g. A1:B1)."
        }},
        "bold": {{ "type": "boolean" }},
        "bg_color": {{ "type": "string" }},
        "num_format": {{ "type": "string" }},
        "border": {{ "type": "boolean" }}
      }},
      "additionalProperties": true
    }}
  }}
}}
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Generate PPTXSchema';
    v_value:=  $prompt$Role: You are a presentation planner. Build a complete PPTXSchema JSON object for the ComposePPTX tool.

User deck request:
{query}

Source analysis (JSON — summaries, chart blocks, or pre-computed insights; use only values present here):
{dataset}

Available slide layouts (choose layout names and fields from this catalog only):
{layout_catalog}

When no InspectPPTXTemplate catalog is wired to data2, {layout_catalog} contains the default python-pptx Office layouts (Title Slide, Section Header, Title and Content, Chart Slide). Do not use branded-only layouts such as Executive with Chart unless they appear in the catalog.

INPUT RULES:
- Treat {{dataset}} as the content source (compose_input from Organize Compose Input, or equivalent). Do not re-analyze raw tables or invent metrics.
- If {{dataset}} contains compose_hints, use compose_hints.deck_title for presentation.title and compose_hints.primary_headline where a headline field is needed.
- If {{dataset}} contains summary_pack, use:
  - summary_pack.headlines[0] (or compose_hints.primary_headline) for headline fields
  - summary_pack.bullets for bullet lists
  - summary_pack.slide_titles or compose_hints.suggested_sections for slide titles and section order where helpful
  - summary_pack.opportunities, risks, recommendations, callouts, kpis, confidence_notes for dedicated slides when layouts allow
- If {{dataset}} contains charts[] (preferred), assign one chart-focused layout slide per chart entry:
  - Copy categories and series verbatim from each charts[] item
  - Set chart.chartType from charts[].chartType
  - Map charts[].insight_bullets to bullets (or headline when the layout has no bullets field)
  - Use charts[].title as the slide title
- Legacy fallback: if charts[] is absent but top-level chart / insight / recommendation exist, treat as a single chart slide (copy chart data as-is; map insight.bullets to bullets).
- If source data is empty, build a text-only deck from the user request.

LAYOUT RULES:
- Each catalog entry lists a layout name and its allowed fields[].
- Each slide MUST use a layout from the catalog and include ONLY fields listed for that layout.
- Do NOT include type, panels, templateMapping, or fieldBindings — ComposePPTX routes by layout automatically.
- Pick layouts that fit the story beat (title opener, section divider, executive chart, simple bullets, etc.).
- Section Header slides MUST include title (the section name). subtitle is optional; do not use subtitle alone.
- Chart slides MUST include title (slide heading) plus chart object with chartType, categories, and series.
- chart field shape: {"chartType":"column|bar|line|pie","categories":[...],"series":[{"name":"...","values":[...]}]}
- bullets and headline are strings or string arrays as appropriate for the layout.

PPTX SCHEMA (output must satisfy this contract):
{pptx_schema}

REQUIREMENTS:
- Output valid JSON only. No markdown, code fences, or explanation.
- The root object IS the PPTXSchema (do not wrap it in another key such as pptxschema or result).
- AiLlmQuery stores your output in a result column — output the schema object directly, not nested under result.
- Include presentation.title; subtitle is optional.
- slides[] must be in the order they should appear in the deck.
- Put content inline on each slide using only the allowed fields for that layout.
- Do not use dataBindings unless explicitly instructed.
- Keep numbers as raw values (no currency symbols, commas, or percent signs in numeric fields).
- Typical deck size: 4–12 slides unless the user requests otherwise.

EXAMPLE OUTPUT (layout-first, no type):
{
  "presentation": {
    "title": "Q1 Business Review",
    "subtitle": "FY2026"
  },
  "slides": [
    {
      "layout": "Title Slide",
      "title": "Q1 Business Review",
      "subtitle": "FY2026"
    },
    {
      "layout": "Section Header",
      "title": "Performance"
    },
    {
      "layout": "Title and Content",
      "title": "Agenda",
      "bullets": ["Overview", "Performance", "Outlook"]
    },
    {
      "layout": "Chart Slide",
      "title": "Q1 Performance",
      "bullets": ["North led growth", "Margins stable"],
      "chart": {
        "chartType": "column",
        "categories": ["North", "South"],
        "series": [{"name": "Revenue", "values": [120, 95]}]
      }
    }
  ]
}

CONSTRAINTS:
- Do not invent metrics, categories, or labels not supported by the source data.
- Omit dataBindings and dataRef unless the user explicitly asks for external dataset binding.
- Use clear, presentation-ready titles and concise bullets.
- If the catalog lists only default layouts, do not use Executive with Chart or other branded layout names.
- Branded layouts appear in {{layout_catalog}} only after InspectPPTXTemplate layoutCatalog is wired to data2.

Return only the JSON.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'Smartflow';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'Generate XLSXSchema';
    v_value:=  $prompt$Role: You are a spreadsheet planner. Build a complete XLSXSchema JSON object for the ComposeExcel tool.

User workbook request:
{query}

Source analysis (JSON — summaries, tables, or chart blocks; use only values present here):
{dataset}

INPUT RULES:
- Treat {{dataset}} as the content source (compose_input from Organize Compose Input, or equivalent). Do not re-analyze raw tables or invent metrics.
- If {{dataset}} contains compose_hints, use compose_hints.workbook_title for workbook.title when helpful.
- If {{dataset}} contains summary_pack, use headlines and bullets for sheet titles and KPI tables; use callouts and kpis for summary tables.
- If {{dataset}} contains charts[] (preferred), add one chart per entry on the Charts sheet (or one sheet per chart when the workbook has few sheets):
  - Copy categories and series verbatim from each charts[] item
  - Set chartType from charts[].chartType; use charts[].title as chart title
- Legacy fallback: if charts[] is absent but top-level chart exists, copy it verbatim into sheet charts.
- If source data is empty, build a minimal workbook from the user request.

SHEET RULES:
- Each sheet MUST include name (short, Excel-safe).
- Put content inline on each sheet using tables, charts, and optional formats.
- table shape: {"startCell":"A1","columns":[...],"rows":[[...]]}
- chart shape: {"chartType":"column|bar|line|pie|area|scatter","title":"...","position":"E2","categories":[...],"series":[{"name":"...","values":[...]}]}
- formats shape: {"range":"A1:B1","bold":true,"bg_color":"#D9EAF7"}
- Do not use dataBindings or dataRef in xlsxschema — upstream pipeline datasets are passed separately to ComposeExcel and auto-appended as sheets (data_1, data_2, ... or via data_sheet_names).

XLSX SCHEMA (output must satisfy this contract):
{xlsx_schema}

REQUIREMENTS:
- Output valid JSON only. No markdown, code fences, or explanation.
- The root object IS the XLSXSchema (do not wrap it in another key such as xlsxschema).
- Include workbook.title when helpful.
- sheets[] must be in workbook order.
- Keep numbers as raw values (no currency symbols or percent signs in numeric fields).
- Typical workbook size: 1–5 sheets unless the user requests otherwise.

EXAMPLE OUTPUT:
{
  "workbook": {
    "title": "Q1 Business Review"
  },
  "sheets": [
    {
      "name": "Summary",
      "title": "Q1 Performance",
      "tables": [
        {
          "startCell": "A3",
          "columns": ["Metric", "Value"],
          "rows": [["Revenue", 1200000], ["Growth", "12%"]]
        }
      ],
      "charts": [
        {
          "chartType": "column",
          "title": "Revenue by Region",
          "position": "E3",
          "categories": ["North", "South"],
          "series": [{"name": "Revenue", "values": [120, 95]}]
        }
      ],
      "formats": [{"range": "A3:B3", "bold": true, "bg_color": "#D9EAF7"}]
    }
  ]
}

CONSTRAINTS:
- Do not invent metrics, categories, or labels not supported by the source data.
- Omit dataBindings and dataRef — raw tables are supplied via ComposeExcel data, not the schema.
- Use clear sheet names and presentation-ready titles.
$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'RAG Header Def';
    v_value:=  $prompt$# Default identity clues when a knowledge base has no rag_meta overlay.
# labels  = "Label: value" on the first pages
# anchors = org/name sitting in front of this word
# keywords = doc_type only (word → type)
# pick/shapes stay in code: labeled date, else last date on page 1

[title]
skip: 檔號, File Ref, Our Ref, 分發名單, To, From, Cc, Bcc, Sent, 副本送, Number, Page, Date, 日期, Purpose, Overview, 摘要, 詳情, Highlights, Re:, Fwd:, Attachment

[published_date]
labels: 日期, Date, Issued, 發文日期, Sent, Statement date, Effective date, 生效日期

[file_number]
labels: 檔號, File Ref, Our Ref, Your Ref, Ref No, Reference No, Account Number, Case No, 案號

[audience]
labels: 分發名單, To, 致, 抄送, Cc, Bcc, For, Attn, 收件人

[issuer]
labels: From, Sender, 發文者, 發出機關, Issued by, Prepared by, 寄件人, 發件人
anchors: Limited, Ltd, Inc, Corporation, 有限公司, 通函, 通告

[reference_number]
labels: Ref, 編號, 參考編號, Circular No, Memo No, Invoice No, 發票號碼
shapes: cjk_no, circular_no

[doc_type]
Circular Memorandum = circular_memorandum
通函 = circular_memorandum
Circular = circular
通告 = circular
Memorandum = memorandum
Annual Report = report
年報 = report
中期報告 = report
Minutes = minutes
會議紀錄 = minutes
Invoice = invoice
發票 = invoice
Letter = letter
函件 = letter
Policy = policy
政策 = policy
Contract = contract
合約 = contract
Form = form
表格 = form
Report = report
Statement = statement$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'RAG EDB meta';
    v_value:=  $prompt$[title]
skip: 檔號, 分發名單, 副本送, 摘要, 詳情, 通函第, 通告第, To, From

[published_date]
labels: 日期, 發文日期

[file_number]
labels: 檔號, File Ref, Our Ref

[audience]
labels: 分發名單, 致

[issuer]
labels: 發文者, 發出機關
anchors: 通函, 通告

[reference_number]
labels: 編號, 參考編號
shapes: cjk_no, circular_no

[doc_type]
通函 = circular_memorandum
通告 = circular
Circular Memorandum = circular_memorandum$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'RAG Email meta';
    v_value:=  $prompt$[title]
skip: From, To, Cc, Bcc, Date, Sent, Attachment, 檔號, File Ref, Number, Page, Re:, Fwd:

[published_date]
labels: Date, Sent, 日期, 寄件日期

[file_number]
labels: Message-ID, Message-Id, Our Ref, Ref No

[audience]
labels: To, Cc, Bcc, 收件人, 致

[issuer]
labels: From, Sender, 寄件人, 發件人

[reference_number]
labels: Ref, 編號, In-Reply-To, Message-ID

[doc_type]$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'RAG OceanPark meta';
    v_value:=  $prompt$[title]
skip: Purpose, Overview, Highlights, Strategic report, Page, For tabling at, Date, From, To, Number, Branch

[published_date]
labels: Date, Issued, For tabling at

[file_number]
labels: File Ref, Our Ref, Cap

[audience]
labels: For tabling at, To

[issuer]
labels: Issued by, Prepared by
anchors: Corporation, Limited

[reference_number]
labels: Ref, Cap

[doc_type]
Annual Report = report
Report on = report
Financial Year = report
Legislative Council = report$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'RAG KB Text';
    v_value:=  $prompt$You extract document-level identity metadata for RAG citations.
Use ONLY facts present in the sample. Do not invent. If unknown, use "".
Write title in the same language as the document sample (the dominant language of the text). Do not mix languages in one sentence. If the sample is bilingual, use the primary/body language, not a translation.

Return JSON only (no markdown):
{{
  "title": "Human document title (not filename)",
  "doc_type": "e.g. circular_memorandum, circular, policy, form, report, letter, other",
  "reference_number": "Primary public reference (e.g. EDB Circular Memorandum No. 208/2025 / 教育局通函第208/2025號)",
  "published_date": "ISO date YYYY-MM-DD when clear, else original date string",
  "language": "BCP-47 tag such as zh-Hant, en, zh-Hant+en",
  "issuer": "Issuing body / signatory office",
  "file_number": "Internal file number / 檔號 if present",
  "audience": "Distribution list / intended readers, short",
  "related_references": "Related circulars/notices mentioned, semicolon-separated, short"
}}

DOCUMENT SAMPLE:
{dataset}$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, False, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    
    v_table:= 'Prompt_Templates';
    v_type:=  'KnowledgeBase';
    
    SELECT id INTO STRICT v_ref_id
    FROM public.prompt_purpose
    WHERE purpose = v_type
	LIMIT 1;
    
    v_name:=  'describe_image';
    v_value:=  $prompt$Transcribe this image.
Print the content in the original reading order, as close to the source as possible. Keep the original wording, numbers, punctuation, line breaks, and spacing. Do not summarize, paraphrase, translate, rename fields, or add commentary.
Use plain text by default.
Only add structure when the image would be misread as plain text:
- Tables → Markdown table (or HTML table if cells are merged)
- Multi-column layout → finish the left column, then the next column. Put a blank line between columns. Do not interleave columns.
- Form fields where the label and value are separated → `Label: value`. If the value is blank, write `Label:` and leave it empty.
- Checkboxes → `[x]` checked, `[ ]` unchecked
- Charts, stamps, signatures, logos, photos → one short line in square brackets, e.g. `[chart: monthly sales bar chart, title "Q3", highest bar Sep]`
- Unreadable text → `[illegible]`
If the image is mainly a photo or illustration with little or no readable text, return only a short bracketed description, e.g. `[photo: red handbag on white background]`.
Do not invent missing values. Do not compute totals. Do not wrap the output in extra sections, headings, JSON, or metadata unless those headings already appear in the image.
Return only the transcription.$prompt$;

    INSERT INTO prompt_template(purpose_id, is_default, is_system, name, prompt,created_by,updated_by)
    SELECT v_ref_id, True, True, v_name, v_value, v_user_id, v_user_id
    WHERE NOT EXISTS (SELECT 1 FROM prompt_template WHERE name = v_name AND purpose_id = v_ref_id)
    RETURNING id INTO v_ref_id;

        RAISE NOTICE 'Created % Record: id=%, name=%',v_table, v_ref_id, v_name;
    

END;
$$
LANGUAGE plpgsql;
