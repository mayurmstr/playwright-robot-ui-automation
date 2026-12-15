# Writing tests

## Add a test to an existing module

```robot
Test Case 06: Verify sorting resets after reload
    [Tags]    inventory    regression    p3    DEMO-206
    Sort Products By    ${sort_price_desc}
    Reload
    Verify Products Are Sorted By Name    descending=${False}
```

Rules:

- **Name:** `Test Case NN: <Verb> <description>`, zero-padded and unique in the suite.
- **Tags:** a module tag, `regression`, and a ticket id; add `smoke` for the
  critical path and `p1`/`p2`/`p3` for priority.
- **Assertions** go inside keywords (`Verify ...`) rather than as raw
  `Should Be ...` calls in the test, unless they are one-off.

## Add a module

1. Create `tests/UI/<Module>/{Keywords,Locators,Variables,TestCases}`.
2. Locators, in `Locators/<module>_locators.py`:
   ```python
   page_heading = "//h1[@data-test='heading']"

   def get_row_xpath(name):
       return "//tr[.//td[normalize-space()='{}']]".format(name)
   ```
3. Keywords, in `Keywords/<module>_keywords.robot`:
   ```robot
   *** Settings ***
   Resource     ../../../Helper/loader.robot
   Library      ../Locators/<module>_locators.py
   Variables    ../Locators/<module>_locators.py

   *** Keywords ***
   Open Row
       [Arguments]    ${name}
       ${row}=    Get Row Xpath    ${name}
       Wait And Click On Element    ${row}
   ```
4. The suite, in `TestCases/<module>.robot`, following the template in
   `tests/UI/Inventory/TestCases/inventory.robot`.

`generate_docker_compose.py` picks up new suites automatically.

## Add an API test

API tests live in `tests/API/` and use the request keywords in
`Keywords/api_keywords.robot`. Each request keyword asserts the status code and
returns the response:

```robot
Test Case 10: Verify a post can be fetched for user 2
    [Tags]    api    regression    DEMO-410
    ${response}=    Get All Posts    userId=2
    Response Should Match Schema    ${response}    ${post_list_schema}
    Response Time Should Be Below    ${response}
```

- Add new endpoints as keywords next to the existing ones, with
  `expected_status` as an argument when a negative test needs another code.
- Put JSON schemas in `Variables/api_variables.py` as Python dicts and validate
  with `Response Should Match Schema`. A failure lists every violation with its
  JSON path.
- Tag API tests with `api`, `regression` and a ticket ID.

## Add a data-driven test

**Small table, kept with the test:** use `[Template]`; each row is one call of
the template keyword.

```robot
Test Case 09: Verify each user owns the expected number of posts
    [Tags]    api    regression    data_driven    DEMO-409
    [Template]    Verify User Has Posts
    1     ${posts_per_user}
    11    0
```

**Data in a file, one test per row:** use DataDriver with a CSV in the module's
`TestData/` folder. See `tests/UI/Login/TestCases/login_data_driven.robot`:

```robot
*** Settings ***
Library           DataDriver    file=../TestData/login_matrix.csv    dialect=excel    encoding=utf_8
Resource          ../../../Helper/loader.robot
Test Template     Login Matrix Row
Test Tags         login    regression    data_driven

*** Test Cases ***
Test Case 00: Verify login outcome for ${username}    Default    UserData    error    message

*** Keywords ***
Login Matrix Row
    [Arguments]    ${username}    ${password}    ${expected_outcome}    ${expected_message}
    Login Should Result In    ${username}    ${password}    ${expected_outcome}    ${expected_message}
```

The CSV header names the columns: `*** Test Cases ***` (the generated test
name), one `${argument}` column per template argument, and optional `[Tags]`
and `[Documentation]` columns:

```csv
*** Test Cases ***,${username},${password},${expected_outcome},${expected_message},[Tags],[Documentation]
Test Case 01: Verify standard_user can log in,standard_user,${login_password},success,Products,DEMO-111,Regular account lands on the products page.
```

Rules for DataDriver suites:

- Put the module tag and `regression` in `Test Tags` (the Docker compose
  generator reads it to select the suite) and the ticket ID in each row's `[Tags]`.
- Name each row `Test Case NN: <Verb> ...`; the template test's own name is
  never run.
- The template keyword must be defined in the suite file; keep it a one-line
  delegate to a module keyword.
- Reference secrets as `${variables}` in the CSV, never as literal values.
- Use `dialect=excel` for comma-separated files (DataDriver's default is the
  semicolon-separated `Excel-EU`).

## Locator guidelines

- Prefer `data-test` / `data-testid` attributes, then ids, then
  accessible text. Avoid positional XPath such as `(//div)[3]`.
- Build locators for repeated items with functions that take the
  distinguishing value (product name, row label) instead of indexes.
- Keep every locator in a `Locators/*.py` file, never inline in tests or keywords.

## Keyword style

- `IF / ELSE`, `TRY / EXCEPT` and `RETURN`, not `Run Keyword If` or `[Return]`.
- Separate arguments with four spaces.
- Use `${configurable_wait_time}` for waits instead of hard-coded `Sleep`.
- Log meaningful steps with `steplog` so console output reads like the test.

## Test data and secrets

- Static data goes in `Variables/*.py`.
- Environment-specific values (URLs, users) go in
  `tests/Config/common/config_<env>.py`, which should read secrets from
  environment variables (`os.getenv("APP_PASSWORD")`).
- Generate unique data with `Create Random String` / `Create Random Number`
  from `common_lib.py`.
- Row-based data for DataDriver goes in `tests/UI/<Module>/TestData/*.csv`.

## Lint before you commit

```bash
robocop check tests
```

Robocop must report no issues; CI fails otherwise. The rules disabled in
`pyproject.toml` are the ones that contradict these conventions (lower-case
logger keywords, per-test tags, `.robot` resource files, intentional import
order). Fix other findings rather than disabling them; for a justified one-off,
add `# robocop: off=<rule-name>` to that line.
