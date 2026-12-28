-- Current Horizon Chat planning prompts and Knowledge Base audio transcript.
-- Runs after 2_initialize_ddxedb.sql and 4_setup_ref_dataset.sql so the prompt purposes exist.
-- Safe to run more than once.

DO $$
DECLARE
    v_user_id UUID;
    v_purpose_id UUID;
    v_prompt TEXT;
BEGIN
    SELECT id INTO v_user_id
    FROM public.user
    WHERE username = 'ddxeda'
    LIMIT 1;

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'user ddxeda not found';
    END IF;

    SELECT id INTO v_purpose_id
    FROM prompt_purpose
    WHERE purpose = 'Audio' AND type = 'prompt'
    LIMIT 1;

    IF v_purpose_id IS NULL THEN
        RAISE EXCEPTION 'prompt purpose Audio not found';
    END IF;

    v_prompt := $prompt$You transcribe one Knowledge Base audio recording for later retrieval.
Keep the transcript in the original spoken language or languages.
Transcribe the speech as spoken, including names, numbers, dates, and identifiers.
Do not translate. Do not summarize. Do not add information that is not in the audio.
If a portion cannot be heard clearly, mark it as [inaudible] and continue.
If more than one speaker can be distinguished, label the speakers.
Reply with the transcript text only.$prompt$;

    IF NOT EXISTS (
        SELECT 1
        FROM prompt_template
        WHERE name = 'Audio: KB Transcript'
          AND purpose_id = v_purpose_id
    ) THEN
        INSERT INTO prompt_template (
            is_default, is_system, purpose_id, name, prompt, created_by, updated_by
        ) VALUES (
            FALSE, TRUE, v_purpose_id, 'Audio: KB Transcript', v_prompt, v_user_id, v_user_id
        );
    END IF;
END $$;

DO $$
DECLARE
    v_user_id UUID;
    v_purpose_id UUID;
    v_prompt TEXT;
BEGIN
    SELECT id INTO v_user_id FROM public.user WHERE username = 'ddxeda' LIMIT 1;
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'user ddxeda not found';
    END IF;

    SELECT purpose_id INTO v_purpose_id
    FROM prompt_template
    WHERE name = 'llm_intent_classification' AND is_system = TRUE
    LIMIT 1;

    IF v_purpose_id IS NULL THEN
        RAISE EXCEPTION 'chat prompt purpose not found';
    END IF;

    v_prompt := $prompt$You understand one Chat request for AiX. Do not choose tools and do not plan work.
Return ONLY one JSON object, no markdown.

Rules
1. Read the message in any language. Never rely on English words.
2. Knowledge Base scope: @Name, +@Name and -@Name are mentions. active_knowledge_base is authoritative; never invent or change it. Scope is the active one plus any +@ additions, minus -@ removals. Later plain @ mentions, @all, @any and @web are ignored; do not ask about them.
3. References: ~Name is a file. Put every file name, wildcard pattern or document identifier the user names in asset_names, exactly as typed. For assess, compare, extract or generate also list document_refs with a role: criteria_source (rules or requirements to assess against), candidate (assessed or compared), reference (guide or template), target (read for extraction), source (content to summarise or rewrite). Never invent names or roles. Knowledge Base names and phrases meaning "all documents" are not references.
4. Set write_kb_name only when the user asks to save the result into a Knowledge Base ("personal" for their own), else "".
5. turn_relation: new, follow_up or clarify_reply. standalone_objective states this turn's request in full, in the user's language, carrying over names and conditions from the conversation when the user continues the same work. clarify_action on a clarify reply: proceed, cancel, amend, provide_info; else none.
6. requires_tools is true when answering needs documents, data, images or an earlier result. It is false only for greetings, general knowledge, or reworking text pasted in the message. A question about documents or data in scope always needs tools. A request about what a scoped Knowledge Base contains, including an overview or brief of those holdings, needs tools.
7. processing_extent: complete when every applicable item must be examined; relevant when only some passages matter; unspecified otherwise.
8. counting_unit: document when the user wants how many documents; business_record when they want distinct records or identifiers written inside documents; unspecified when no count is wanted. A list or brief of the documents is not a count.
9. content_discovery is true when documents must be counted or listed by kind or content. doc_types only from: purchase_order, proforma_invoice, invoice, letter, contract, report, other; [] if unsure. Listing or briefing the files in scope, without counting or listing them by kind or by what they contain, is not content_discovery.
10. dataset_measure is true when a scoped Knowledge Base of type dataset is asked for a measured value.
11. assess_focus: copy each assessment criterion written in the request; [] when none. Never invent criteria.
12. needs_clarification only when the request is materially ambiguous; then write clarify_prompt in the user's language. A compare request is not ambiguous merely because the user did not list fields. Compare compares document content. A general overview of a scoped Knowledge Base is not materially ambiguous. A clarify_reply that confirms the in-scope documents is not ambiguous.

Conversation (may be empty):
{chat_history}

Earlier results in this conversation:
{available_artifacts}

has_assets: {has_assets}
kb_names: {kb_names}
active_knowledge_base: {active_knowledge_base}
scoped_knowledge_bases: {scoped_knowledge_bases}

Domain instructions (may be none):
{domain_instructions}

User message:
{query}

JSON:
{"overall_objective":"","standalone_objective":"","turn_relation":"new","clarify_action":"none","requires_tools":true,"processing_extent":"unspecified","counting_unit":"unspecified","content_discovery":false,"doc_types":[],"dataset_measure":false,"assess_focus":[],"needs_clarification":false,"clarify_prompt":"","write_kb_name":"","tag_names":[],"asset_names":[],"document_refs":[{"hint":"","role":""}]}
$prompt$;

    UPDATE prompt_template
    SET prompt = v_prompt, updated_by = v_user_id, updated_at = timezone('UTC', now())
    WHERE name = 'llm_chat_understand' AND is_system = TRUE;

    IF NOT FOUND THEN
        INSERT INTO prompt_template
            (id, purpose_id, is_default, is_system, name, prompt, created_by, created_at, updated_by, updated_at)
        VALUES
            (uuid_generate_v7(), v_purpose_id, TRUE, TRUE, 'llm_chat_understand', v_prompt,
             v_user_id, timezone('UTC', now()), v_user_id, timezone('UTC', now()));
    END IF;

    v_prompt := $prompt$You plan how AiX Chat answers one request. Choose where the answer comes from, once.
Accuracy comes first: use a cheaper source only when it can answer the request completely.
Return ONLY one JSON object, no markdown.

source — take the first that answers completely:
- previous_result: only when Understanding.turn_relation is follow_up or clarify_reply, and an earlier result below already answers this request. Give its artifact_id. A new request does not use an earlier result. Not when documents changed or the request needs information that result does not hold. When Understanding.counting_unit is document or business_record, or Understanding.content_discovery is true, or Understanding.doc_types is set, a count or listing by kind is complete only when the earlier result already holds the verified count, the distinct identifiers, and the outcome of every examined document. The earlier-result listing below shows record totals and field names; that is not the verified count. Use documents with extract.
- document_list: the list of files and their file details (names, dates, total number of files) is the whole answer. Use it for a list or brief of what a scoped Knowledge Base contains when no specific content topic is asked. Never for counting or listing by kind or content. When Understanding.content_discovery is true or Understanding.doc_types is set, use documents with extract.
- dataset: a measured value or analysis from a dataset Knowledge Base.
- general: no documents or data are needed. Never for a question about documents.
- passages: a specific fact or explanation (what, when, who, how much) found in a few passages, also from named files. Never for counts, lists, "all documents", extraction, assessment or comparison.
- documents: every other document request. Locate the documents, then run the operations. Use every document in scope only for a count, a complete list, or a request that must examine the whole population.
- image: describe or transcribe image files.
- clarify: you cannot tell which documents are wanted, or an assessment has no criteria. Do not clarify a scoped Knowledge Base overview, and do not clarify a reply that confirms the in-scope documents. Write clarify_prompt in the user's language. A compare request compares document content. Do not ask whether to compare content, file details, or versions.
- unsupported: an action none of these can do, such as sending, deleting or browsing the web.

operations (documents or dataset; also visualize or generate from an earlier result), in order: extract, summarize, compare, assess, analyze, visualize, generate. Counting or listing by content is extract. Compare compares document content. One entry per requested outcome.
Knowledge Base @ mentions are scope, not documents. A request for what the scoped Knowledge Base contains uses document_list with selection all.
selection (documents, passages, document_list): all (every document in scope; use for a count, a complete list, or work that must examine the whole population), named (the user names files, patterns or identifiers), topic (documents about a subject, or an unnamed content question; give the search words in topic), previous (the documents of the previous turn; only when Understanding.turn_relation is follow_up or clarify_reply).
objective: the full task in the user's language.
titles: a short step title in the user's language for "find" and for each operation.

Request:
{objective}

Understanding:
{understanding}

Knowledge Bases in scope:
{knowledge_bases}

Earlier results:
{available_artifacts}

JSON:
{"source":"documents","operations":["extract"],"selection":"all","topic":"","artifact_id":"","objective":"","titles":{"find":"","extract":""},"clarify_prompt":""}
$prompt$;

    UPDATE prompt_template
    SET prompt = v_prompt, updated_by = v_user_id, updated_at = timezone('UTC', now())
    WHERE name = 'llm_chat_plan' AND is_system = TRUE;

    IF NOT FOUND THEN
        INSERT INTO prompt_template
            (id, purpose_id, is_default, is_system, name, prompt, created_by, created_at, updated_by, updated_at)
        VALUES
            (uuid_generate_v7(), v_purpose_id, TRUE, TRUE, 'llm_chat_plan', v_prompt,
             v_user_id, timezone('UTC', now()), v_user_id, timezone('UTC', now()));
    END IF;
END $$;
