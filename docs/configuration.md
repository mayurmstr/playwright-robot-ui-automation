# Configuration

## Variables

Override any variable on the command line with `-v name:value`.

| Variable | Default (`config_prop.py`) | Description |
|---|---|---|
| `env_name` | `demo` | Selects `tests/Config/common/config_<env_name>.py` |
| `browser` | `headlessChrome` | `Chrome`, `headlessChrome`, `Firefox`, `headlessFirefox` |
| `configurable_wait_time` | `30s` | Browser timeout and default wait for the wrappers |
| `slow_mo` | `100ms` | Delay between actions in headed browsers |

Examples:

```bash
python -m robot -v browser:Chrome -v slow_mo:500ms -d results tests/UI/Checkout
python -m robot -v env_name:staging -d results tests
```

## Environments

An environment file defines at least:

| Name | Used for |
|---|---|
| `base_url` | Application under test |
| `api_base_url` | API samples |
| `login_username` / `login_password` | Default user |
| `locked_out_username` | Negative login test |

API limits, endpoints and schemas are in `tests/API/Variables/api_variables.py`;
override them like any other variable, for example
`-v max_response_time:5` on a slow network.

`config_staging.py` shows the recommended pattern of reading values from
environment variables so no credentials are committed:

```bash
export BASE_URL=https://staging.example.com APP_USERNAME=qa APP_PASSWORD=...
python -m robot -v env_name:staging -d results tests
```

## Selecting tests

```bash
python -m robot -i smoke -d results tests             # by tag
python -m robot -i regression -e p3 -d results tests  # include / exclude
python -m robot -t "Test Case 03*" -d results tests/UI/Checkout
python -m robot -i api -d results tests               # API tests only
python -m robot -i data_driven -d results tests       # [Template] and DataDriver tests
```

`--include` / `--exclude` also filter DataDriver rows by the tags in the CSV.

## Results

Robot writes `output.xml`, `log.html` and `report.html` to the `-d` directory.
Failing tests also save a full-page screenshot (`Take Screenshot` in the test
teardown) next to them, and the Browser library embeds a failure screenshot in
`log.html`.

### Allure

Add the listener to write Allure results during the run, then generate the report:

```bash
python -m robot --listener allure_robotframework:results/allure -d results tests
npx allure-commandline generate results/allure --clean -o results/allure-report
npx allure-commandline open results/allure-report
```

The Allure CLI needs Java 8+ on the `PATH`. Tags, documentation and failure
messages from Robot appear in the report; the per-row tests of a DataDriver
suite show up as separate tests.

## Linting

`robocop check tests` reads `[tool.robocop]` from `pyproject.toml`:

| Setting | Why |
|---|---|
| `ignore` list | Rules that contradict the documented conventions, each with a comment |
| `too-many-calls-in-keyword.max_calls=15` | Browser bootstrap keyword needs 12 calls |
| `too-many-calls-in-test-case.max_calls=15` | End-to-end checkout test needs 11 calls |

`robocop check` exits non-zero when it finds anything, so the CI `lint` job
fails on any new finding.
