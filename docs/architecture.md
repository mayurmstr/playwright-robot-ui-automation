# Architecture

The framework is keyword-driven: test cases read like business steps, keywords
hide how the page is driven, and locators hide what the page looks like. Each
layer only depends on the one below it.

```
TestCases/*.robot           what is tested (business-level steps, tags)
   │
Keywords/*.robot            how a feature is driven (module keywords)
   │
common_keywords.robot       wait-first wrappers, login/logout, header helpers
   │
Locators/*.py  Variables/*.py   where elements are / test data
   │
Browser library (Playwright)
```

## The loader chain

Every suite imports `tests/Helper/loader.robot` first. It provides:

| Import | Purpose |
|---|---|
| `Browser    auto_closing_level=SUITE` | Playwright-based Browser library; contexts close at suite end |
| `String`, `DateTime`, `OperatingSystem`, `Collections` | Standard libraries |
| `DependencyLibrary` | `Depends On Test` between test cases |
| `common_lib.py` | Python helpers, exposed as keywords |
| `config_prop.py` then `config_${env_name}.py` | Defaults, then environment overrides |
| `logger.robot`, `browser.robot`, `common_keywords.robot` | Shared keywords |

Because the environment file is imported second, any variable it defines
overrides the default from `config_prop.py`.

## Modules

Each feature lives in `tests/UI/<Module>/` with the same four folders:

| Folder | Contains | Imported as |
|---|---|---|
| `TestCases/` | Executable suites | run by `robot` |
| `Keywords/` | Module keywords built on the common wrappers | `Resource` |
| `Locators/` | XPath strings and functions that build XPath | `Library` **and** `Variables` |
| `Variables/` | Test data | `Variables` |

### Why locator files are imported twice

A locator file holds module-level strings (static locators) and functions
(dynamic locators):

```python
sort_dropdown = "//select[@data-test='product-sort-container']"

def get_add_to_cart_button_xpath(product_name):
    return get_product_card_xpath(product_name) + "//button[starts-with(@data-test,'add-to-cart')]"
```

Importing it as `Variables` exposes `${sort_dropdown}`. Importing it as
`Library` exposes `Get Add To Cart Button Xpath` as a keyword. Both are needed.

## Wait-first interaction

`common_keywords.robot` wraps every interaction in explicit state waits before
acting:

| Keyword | Waits for | Then |
|---|---|---|
| `Wait And Click On Element` | visible, enabled | click, with a JavaScript-click fallback |
| `Wait And Input Text` | visible, editable | `Fill Text` |
| `Wait And Input Secret` | visible | `Fill Secret` (value hidden in logs) |
| `Wait And Get Text` | visible | returns trimmed text |
| `Wait And Select Option By Value` | visible | `Select Options By` |
| `Element Text Should Be` | visible | asserts exact text |

Tests and module keywords use these instead of raw `Click` or `Fill Text`, which
keeps timing behaviour consistent across the suite.

## Test dependencies

`Depends On Test    Test Case 01: ...` skips a test when the test it relies on
failed, instead of producing a second, misleading failure. The checkout suite
uses it: the form validation and order tests depend on the cart test.

## Parallel execution

- **pabot**: one process per suite on the local machine.
- **Docker**: `utils/generate_docker_compose.py` creates one service per `.robot`
  file under `tests/**/TestCases/`. `utils/run_in_parallel.sh` starts them in
  batches, collects the exit codes, and merges every `output.xml` with `rebot`.
  Each container writes its results to `results-merge/<suite>/` through a bind
  mount.
