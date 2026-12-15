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
```

## Results

Robot writes `output.xml`, `log.html` and `report.html` to the `-d` directory.
Failing tests also save a full-page screenshot (`Take Screenshot` in the test
teardown) next to them, and the Browser library embeds a failure screenshot in
`log.html`.
