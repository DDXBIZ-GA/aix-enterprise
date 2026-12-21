-- prompt_template: rename Smartflow reference templates
UPDATE prompt_template
SET name = 'smartflow_schema'
WHERE name = 'Schema';

UPDATE prompt_template
SET name = 'smartflow_tool_registry'
WHERE name = 'Tool Registry';

UPDATE prompt_template
SET name = 'smartflow_expression_reference'
WHERE name = 'Expression Reference';
