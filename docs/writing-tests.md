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
