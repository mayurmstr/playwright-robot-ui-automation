# CLAUDE.md

Guidance for Claude Code when working in this repository.

## What this is
A Robot Framework + Browser library (Playwright) UI automation template. Sample
suites target https://www.saucedemo.com; an API sample targets
https://jsonplaceholder.typicode.com. See README.md for commands.

## Rules
- Use the **Browser library** only (not SeleniumLibrary).
- Every suite imports `tests/Helper/loader.robot` first.
- Locator files are imported twice: `Library` (functions) and `Variables` (strings).
- Prefer XPath built on `data-test` attributes; put locators in `Locators/*.py`, never inline in tests.
- Interact through the wait-first wrappers in `common_keywords.robot`.
- Use `IF/ELSE`, `TRY/EXCEPT` and `RETURN` (not `Run Keyword If` / `[Return]`) in new keywords.
- Every test: `Test Case NN: <Verb> ...` name, and `[Tags]` with a module tag, `regression` and a ticket ID.
- Credentials and URLs come from `tests/Config/common/config_<env>.py`, which reads environment variables.
- API tests (`tests/API/`): one request keyword per HTTP call returning the response; JSON schemas live in
  `Variables/api_variables.py` and are checked with `Response Should Match Schema`. Tag with `api`.
- Data-driven UI tests use DataDriver with CSVs in `tests/UI/<Module>/TestData/`; put module tag + `regression`
  in `Test Tags`, ticket IDs in the CSV `[Tags]` column, and secrets as `${variables}` in cells.
- `robocop check tests` must pass (config in `pyproject.toml`).

## Run
```bash
export PYTHONPATH=.
python -m robot -d results tests
python -m robot --listener allure_robotframework:results/allure -d results tests   # with Allure results
robocop check tests                                                                  # lint
```
