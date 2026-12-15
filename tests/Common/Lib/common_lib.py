"""Shared Python helpers. Module-level functions become Robot keywords,
e.g. create_random_string -> `Create Random String`."""
import json
import random
import string
import time
import uuid

from robot.libraries.BuiltIn import BuiltIn


def _browser():
    return BuiltIn().get_library_instance("Browser")


def wait_until_count_of_element_visible(locator, count, timeout=30):
    """Waits until at least `count` elements match `locator`."""
    end_time = time.time() + float(str(timeout).rstrip("s"))
    found = 0
    while time.time() < end_time:
        found = _browser().get_element_count(locator)
        if int(found) >= int(count):
            return found
        time.sleep(0.5)
    raise AssertionError(
        f"Expected at least {count} elements for '{locator}', found {found} after {timeout}"
    )


def create_random_string(length=8, prefix="", suffix=""):
    body = "".join(random.choices(string.ascii_letters, k=int(length)))
    return f"{prefix}{body}{suffix}"


def create_random_number(start=1000, end=99999):
    return random.randint(int(start), int(end))


def generate_uuid():
    return str(uuid.uuid4())


def get_json_loads(data):
    return json.loads(data)


def get_json_dumps(data):
    return json.dumps(data)


def parse_price(text):
    """'$29.99' / 'Item total: $29.99' -> 29.99"""
    return round(float(str(text).split("$")[-1].replace(",", "").strip()), 2)


def is_sorted(values, descending=False, numeric=False):
    """True when `values` is sorted. Strings compare case-insensitively."""
    descending = str(descending).lower() in ("true", "1", "yes")
    numeric = str(numeric).lower() in ("true", "1", "yes")
    items = [parse_price(v) for v in values] if numeric else [str(v).lower() for v in values]
    return items == sorted(items, reverse=descending)
