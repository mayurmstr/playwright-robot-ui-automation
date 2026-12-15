"""Test data and JSON schemas for the JSONPlaceholder API samples."""

posts_endpoint = "/posts"
expected_post_count = 100
posts_per_user = 10
missing_post_id = 99999

# Upper bound for a single request, in seconds. Generous because the API is public.
max_response_time = 3.0

updated_title = "Updated by Robot Framework"
updated_body = "Replaced with PUT"
patched_title = "Patched by Robot Framework"

post_schema = {
    "$schema": "https://json-schema.org/draft/2020-12/schema",
    "type": "object",
    "required": ["userId", "id", "title", "body"],
    "properties": {
        "userId": {"type": "integer", "minimum": 1},
        "id": {"type": "integer", "minimum": 1},
        "title": {"type": "string", "minLength": 1},
        "body": {"type": "string"},
    },
    "additionalProperties": False,
}

post_list_schema = {
    "$schema": "https://json-schema.org/draft/2020-12/schema",
    "type": "array",
    "minItems": 1,
    "items": post_schema,
}
