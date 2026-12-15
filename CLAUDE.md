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

## Run
```bash
export PYTHONPATH=.
python -m robot -d results tests
```
