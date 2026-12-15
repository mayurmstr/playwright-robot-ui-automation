# Playwright + Robot Framework UI Automation

[![Robot Framework tests](https://github.com/mayurmstr/playwright-robot-ui-automation/actions/workflows/robot-tests.yml/badge.svg)](https://github.com/mayurmstr/playwright-robot-ui-automation/actions/workflows/robot-tests.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Robot Framework](https://img.shields.io/badge/Robot%20Framework-7.3%2B-00c0b5?logo=robotframework&logoColor=white)](https://robotframework.org)
[![Allure report](https://img.shields.io/badge/Allure-report-orange)](https://mayurmstr.github.io/playwright-robot-ui-automation/)

A ready-to-use template for browser UI automation with **Robot Framework** and the
**Browser library** (Playwright). It follows a keyword-driven, page-module layout
and supports local runs, parallel runs in Docker, and CI on GitHub Actions.

The sample tests run against [Sauce Demo](https://www.saucedemo.com), a public demo
store built for automation practice, plus a small REST API sample against
[JSONPlaceholder](https://jsonplaceholder.typicode.com).

The latest Allure report from `main` is published at
**https://mayurmstr.github.io/playwright-robot-ui-automation/**.

## Features

- **UI tests with Playwright** through the Robot Framework Browser library, with
  wait-first wrapper keywords and a keyword / locator / data layering.
- **API tests** with RequestsLibrary: full CRUD on JSONPlaceholder posts, a 404
  negative case, response-time limits and JSON Schema validation (`jsonschema`).
- **Data-driven tests**: a CSV login matrix expanded into one test per row with
  [DataDriver](https://github.com/Snooz82/robotframework-datadriver), and
  Robot's native `[Template]` for table-style API checks.
- **Allure reporting** via the `allure-robotframework` listener, built and
  deployed to GitHub Pages by CI.
- **Robocop linting** tuned to the project's conventions and enforced in CI.
- **Parallel execution** locally with pabot or one Docker container per suite.
- **Environment configs** selected with `-v env_name:<name>`; secrets come from
  environment variables.

## Documentation

- [Architecture](docs/architecture.md): layers, the loader chain, locator imports, wait-first keywords
- [Writing tests](docs/writing-tests.md): adding tests and modules, locator and keyword guidelines
- [Configuration](docs/configuration.md): variables, environments, tag selection, results
- [Docker and CI](docs/docker-and-ci.md): image, parallel runs, GitHub Actions, Jenkins

## Quick start

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
rfbrowser init chromium          # downloads the Playwright browser

export PYTHONPATH=.
python -m robot -d results tests                     # everything
python -m robot -d results -i smoke tests            # only smoke-tagged tests
python -m robot -d results tests/UI/Login/TestCases/login.robot
```

Open `results/report.html` or `results/log.html` to see the results.

Run only the API or data-driven tests:

```bash
python -m robot -d results -i api tests
python -m robot -d results -i data_driven tests
```

## Allure report

Add the Allure listener to any run, then build the HTML report with the Allure
CLI (needs Java; `npx allure-commandline` downloads the CLI on the fly):

```bash
python -m robot --listener allure_robotframework:results/allure -d results tests
npx allure-commandline generate results/allure --clean -o results/allure-report
npx allure-commandline open results/allure-report
```

On every push to `main`, CI builds the report and deploys it to
[GitHub Pages](https://mayurmstr.github.io/playwright-robot-ui-automation/).

## Linting

[Robocop](https://robocop.dev) checks every `.robot` file. Its settings are in
`[tool.robocop]` in `pyproject.toml`; rules that contradict the documented
conventions are disabled there with a reason.

```bash
robocop check tests        # exits non-zero on any finding; CI runs the same command
```

To watch the browser, override the browser variable:

```bash
python -m robot -v browser:Chrome -d results tests/UI/Checkout
```

## Project layout

```
tests/
  Helper/
    loader.robot        # central loader: every suite imports this first
    browser.robot       # Open Configured Browser / Open Application
    logger.robot        # info, debug, steplog, Take Screenshot
  Common/
    Keywords/common_keywords.robot   # wait-first wrappers, login/logout, header helpers
    Lib/common_lib.py                # Python helpers (become keywords automatically)
    Locators/common_locators.py      # shared XPath locators
  Config/common/
    config_prop.py      # global defaults (browser, timeouts, default env)
    config_demo.py      # per-environment settings (URLs, credentials)
    config_staging.py   # example second environment, reads env vars
  UI/<Module>/
    Keywords/*.robot    # business keywords for the module
    Locators/*.py       # static XPath strings + functions for dynamic locators
    Variables/*.py      # test data
    TestCases/*.robot   # executable suites
    TestData/*.csv      # data files for DataDriver suites (Login module)
  API/
    Keywords/api_keywords.robot   # one keyword per HTTP call + schema/timing checks
    Lib/api_lib.py                # JSON Schema validation, response time
    Variables/api_variables.py    # endpoints, limits, JSON schemas
    TestCases/posts_api.robot     # CRUD, 404, timing, data-driven checks
docker/                 # image, entrypoint and in-container runner
utils/                  # compose generator + parallel runner
pyproject.toml          # Robocop configuration
```

### How a suite is wired

```robot
*** Settings ***
Resource     ../../../Helper/loader.robot
Resource     ../Keywords/inventory_keywords.robot
Library      ../Locators/inventory_locators.py     # functions -> keywords (dynamic locators)
Variables    ../Locators/inventory_locators.py     # module-level strings -> ${variables}
Variables    ../Variables/inventory_variables.py
```

Locator files hold both static locators and functions that build locators:

```python
sort_dropdown = "//select[@data-test='product-sort-container']"

def get_add_to_cart_button_xpath(product_name):
    return get_product_card_xpath(product_name) + "//button[starts-with(@data-test,'add-to-cart')]"
```

## Conventions

- **Wait first.** Use `Wait And Click On Element`, `Wait And Input Text` and
  `Wait And Get Text` instead of raw `Click` or `Fill Text`.
- **Test names**: `Test Case NN: <Verb> <description>`.
- **Tags**: every test has a module tag, `regression`, and a ticket ID; add `smoke`,
  `p1` or `p2` as needed.
- **Screenshots**: `Test Teardown    Run Keyword If Test Failed    Take Screenshot`.
- **Dependencies**: `Depends On Test    Test Case 01: ...` (DependencyLibrary) skips a
  test when the test it depends on failed.
- **No hard-coded secrets**: environment configs read `os.getenv(...)`.

## Environments

`--variable env_name:<name>` loads `tests/Config/common/config_<name>.py` on top of
`config_prop.py`. To add an environment, copy `config_staging.py` and supply values
through environment variables:

```bash
BASE_URL=https://my-app.example.com APP_USERNAME=me APP_PASSWORD=secret \
  python -m robot -v env_name:staging -d results tests
```

## Parallel runs

**Locally with pabot** (one process per suite):

```bash
pabot --processes 4 --outputdir results tests
```

**In Docker** (one container per suite):

```bash
docker build -t rf_playwright:latest -f docker/Dockerfile .
python3 utils/generate_docker_compose.py --namespace local \
  --include_suites '[{"suite_name":"ALL","include_tags":["regression"],"exclude_tags":[]}]'
utils/run_in_parallel.sh 2 local          # 2 containers at a time
open results-merge/report.html
```

## CI

`.github/workflows/robot-tests.yml` has four jobs:

| Job | Runs on | Does |
|---|---|---|
| `lint` | every push and pull request | `robocop check tests` |
| `test` | every push and pull request | the `regression` tag (UI, API and data-driven suites) with the Allure listener; uploads `robot-results` and `allure-results` artifacts |
| `allure-report` | pushes to `main` and manual runs on `main` | builds the Allure HTML report, even when tests failed |
| `deploy-pages` | after `allure-report` | deploys the report to GitHub Pages |

Use **Run workflow** to pick a different tag. Pages must be enabled once in the
repository settings with **Source: GitHub Actions**.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). This project is licensed under the
[MIT License](LICENSE).

## Adapting to your own site

1. Point `base_url` in a config file at your application.
2. Replace the selectors in `tests/Common/Locators/common_locators.py` and the
   login keywords in `common_keywords.robot`.
3. Add a module under `tests/UI/<Module>/` that follows the same four-folder layout.
