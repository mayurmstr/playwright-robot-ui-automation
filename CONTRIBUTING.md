# Contributing

Thanks for helping improve this template. Bug reports, new sample tests and
documentation fixes are all welcome.

## Set up

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
rfbrowser init chromium
```

## Before opening a pull request

1. **Follow the conventions** in [docs/writing-tests.md](docs/writing-tests.md):
   suites import `tests/Helper/loader.robot` first, locator files are imported as
   both `Library` and `Variables`, interactions go through the wait-first wrappers,
   and every test is named `Test Case NN: <Verb> ...` with a module tag,
   `regression` and a ticket ID in `[Tags]`.
2. **Keep locators in `Locators/*.py`** and test data in `Variables/*.py` or
   `TestData/*.csv`. Never commit real credentials; read them with `os.getenv`.
3. **Lint**: `robocop check tests` must report no issues. If a rule conflicts with
   a documented convention, change `[tool.robocop]` in `pyproject.toml` and explain
   why in the pull request.
4. **Run the tests** you touched, and the regression set if you changed shared code:
   ```bash
   export PYTHONPATH=.
   python -m robot -d results -i regression tests
   ```

## Pull requests

- Keep each pull request to one topic.
- Describe what changed and how you tested it (the template asks for this).
- CI runs Robocop and the regression suite; both must pass before merge.

## Reporting bugs

Open an issue with the bug report template. Include the command you ran, the
failing test name and the relevant part of `log.html` or the console output.
