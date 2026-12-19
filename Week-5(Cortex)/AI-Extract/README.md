- https://www.snowflake.com/en/blog/engineering/arctic-extract-vision-language-document-ai/
- https://www.snowflake.com/en/blog/engineering/arctic-extract-document-understanding/

## AI_EXTRACT
Runs on `QWEN2.5-VL` model with `128K token context window`


```sql
-- Read from Text
SELECT AI_EXTRACT(
    text => 'John Smith lives in San Francisco and works for Snowflake',
    responseFormat => {
        'name': 'What is the first name of the employee?',
        'city': 'Where does the employee live?'
    }
);

SELECT AI_EXTRACT(
    text => 'John Smith lives in San Francisco and works for Snowflake',
    responseFormat => PARSE_JSON('{
        "name": "What is the first name of the employee?",
        "city": "Where does the employee live?"
    }')
);

-- Read from file
-- File is at  ServerSide Encryption and not client side
SELECT AI_EXTRACT(
    file => TO_FILE('@db.schema.files', 'document.pdf'),
    responseFormat => [
        ['name', 'What is the first name of the employee?'],
        ['city', 'Where does the employee live?']
    ]
);


```

### Downside
- COntext window 128K
- Max 125 pages read
- Always reads all the pages and creates a math model --> costly  VLM ( Visual Language Model)