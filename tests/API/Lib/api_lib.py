"""Python helpers for the API module. Module-level functions become keywords,
e.g. validate_json_schema -> `Validate Json Schema`."""
from jsonschema import Draft202012Validator


def validate_json_schema(instance, schema):
    """Fails with every schema violation listed when `instance` does not match `schema`."""
    validator = Draft202012Validator(schema)
    errors = sorted(validator.iter_errors(instance), key=lambda e: list(e.absolute_path))
    if errors:
        details = "\n".join(
            "- {}: {}".format("/".join(str(p) for p in e.absolute_path) or "<root>", e.message)
            for e in errors[:20]
        )
        raise AssertionError(f"JSON schema validation failed with {len(errors)} error(s):\n{details}")


def get_response_time_in_seconds(response):
    """Seconds between sending the request and parsing the response headers."""
    return round(response.elapsed.total_seconds(), 3)
