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

### API module

`tests/API/` follows the same layering without locators:

| Folder | Contains |
|---|---|
| `Keywords/api_keywords.robot` | One keyword per HTTP call (`Get All Posts`, `Create Post`, `Replace Post`, `Patch Post`, `Delete Post`), each asserting the expected status and returning the response, plus `Response Should Match Schema` and `Response Time Should Be Below` |
| `Lib/api_lib.py` | `Validate Json Schema` (Draft 2020-12, via `jsonschema`) and `Get Response Time In Seconds` |
| `Variables/api_variables.py` | Endpoints, limits and JSON schemas as Python dicts |
| `TestCases/posts_api.robot` | CRUD, 404 negative, response-time and table-driven tests |

Keywords return the whole `requests` response, not just the JSON body, so a
test can check status, headers, timing and body from one call.

## Data-driven tests

Two styles are used, chosen by where the data lives:

- **Native `[Template]`** for a short table that belongs with the test
  (`posts_api.robot` Test Case 09, `login.robot` Test Case 04). All rows run
  inside one test case.
- **DataDriver** for data kept in a file
  (`tests/UI/Login/TestCases/login_data_driven.robot` reading
  `tests/UI/Login/TestData/login_matrix.csv`). DataDriver is imported as a
  library; at suite start it replaces the single template test with one test
  per CSV row, so each row passes, fails and is reported on its own.

```
login_matrix.csv row  ──>  Test Case NN (name, [Tags], [Documentation] from the row)
                             └─ Login Matrix Row (suite-local template keyword)
                                  └─ Login Should Result In (login_keywords.robot)
```

DataDriver only looks for the template keyword in the suite file itself, so
the suite defines a thin `Login Matrix Row` that delegates to the reusable
module keyword. Cells can hold `${variables}` (for example
`${login_password}`), which Robot resolves at run time from the config and
Variables files, so the CSV holds no credentials.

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
  mount. Suites are selected by tag from per-test `[Tags]` lines or a suite-level
  `Test Tags` setting (used by DataDriver suites, whose per-row tags live in the CSV).

## Reporting and linting

- **Robot reports**: `output.xml`, `log.html`, `report.html` in the `-d` directory.
- **Allure**: the `allure_robotframework` listener writes raw results while the
  tests run (`--listener allure_robotframework:results/allure`); the Allure CLI
  turns them into an HTML report. CI publishes it to GitHub Pages.
- **Robocop**: static checks for `.robot` files, configured in `pyproject.toml`.
